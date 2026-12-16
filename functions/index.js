const crypto = require("crypto");
const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { onSchedule } = require("firebase-functions/v2/scheduler");
const { onDocumentWritten } = require("firebase-functions/v2/firestore");
const admin = require("firebase-admin");
const { getFirestore, FieldValue, Timestamp } = require("firebase-admin/firestore");
const { getAuth } = require("firebase-admin/auth");
const { getStorage } = require("firebase-admin/storage");

admin.initializeApp();

// ---------------------------------------------------------------------------
// Shared helpers (subscription state, reminders, authorization)
// ---------------------------------------------------------------------------

const MANUAL_NOTIFICATION_TYPES = new Set([
  "system",
  "subscription",
  "renewal",
  "suspension",
  "teacher",
  "general",
]);

const REMINDER_MILESTONES = new Set([-1, 0, 1, 3, 7]);
const SUPPORT_WHATSAPP = "201094132115";

function asDate(value) {
  if (!value) return null;
  if (value instanceof Date) return Number.isNaN(value.getTime()) ? null : value;
  if (typeof value.toDate === "function") return value.toDate();
  if (typeof value === "number") return new Date(value);
  if (typeof value === "string") {
    const parsed = new Date(value);
    return Number.isNaN(parsed.getTime()) ? null : parsed;
  }
  if (value && typeof value.seconds === "number") {
    return new Date(value.seconds * 1000);
  }
  return null;
}

function isManualSuspensionData(data) {
  if (!data) return false;
  return data.manualSuspension === true || data.status === "suspended";
}

function isSubscriptionExpiredData(data, now = new Date()) {
  if (!data) return false;
  if (data.subscriptionStatus === "expired" || data.subscriptionStatus === "cancelled") {
    return true;
  }
  const end = asDate(data.subscriptionEnd || data.end);
  return end != null && end.getTime() <= now.getTime();
}

function assertOperationalAcademyData(data) {
  if (isManualSuspensionData(data)) {
    throw new HttpsError(
      "failed-precondition",
      "الأكاديمية معلقة يدوياً ولا يمكن تنفيذ هذه العملية."
    );
  }
  if (isSubscriptionExpiredData(data)) {
    throw new HttpsError(
      "failed-precondition",
      "انتهى اشتراك الأكاديمية. يرجى التجديد للمتابعة."
    );
  }
}

async function assertOperationalAcademy(db, academyId) {
  const snap = await db.collection("academies").doc(academyId).get();
  if (!snap.exists) {
    throw new HttpsError("not-found", "الأكاديمية المحددة غير موجودة.");
  }
  assertOperationalAcademyData(snap.data() || {});
}

async function assertTeacherCapacity(db, academyId, academyData) {
  const counterSnap = await db
    .collection("academies")
    .doc(academyId)
    .collection("counters")
    .doc("teachers")
    .get();

  let current = counterSnap.exists
    ? Number(counterSnap.data()?.count)
    : Number.NaN;
  if (!Number.isFinite(current)) {
    const teacherSnap = await db
      .collection("academies")
      .doc(academyId)
      .collection("Teachers")
      .get();
    current = teacherSnap.size;
  }

  const planId = (academyData.planId || "").toString().trim();
  if (!planId) return;
  const planSnap = await db.collection("plans").doc(planId).get();
  if (!planSnap.exists) return;
  const plan = planSnap.data() || {};
  const rawLimit = plan.maxTeachers ?? plan.teachers ?? 0;
  const limit = Number(rawLimit);
  if (!Number.isFinite(limit) || limit <= 0 || current < limit) return;

  const planName = (plan.nameAr || plan.name || "").toString().trim();
  throw new HttpsError(
    "failed-precondition",
    `وصلت الأكاديمية إلى الحد الأقصى لعدد المدرسين (${limit})` +
      (planName ? ` في خطة ${planName}.` : ".")
  );
}

function requireSuperAdminCaller(callerData) {
  if (!callerData || callerData.role !== "superAdmin" || callerData.isActive !== true) {
    throw new HttpsError(
      "permission-denied",
      "لا تملك صلاحية إدارة إشعارات الأكاديميات."
    );
  }
}

function cleanNotificationText(value, maxLength) {
  const text = typeof value === "string" ? value.trim() : "";
  if (!text) return "";
  return text.slice(0, maxLength);
}

function cairoDateKey(date) {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: "Africa/Cairo",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(date);
  const year = parts.find((part) => part.type === "year")?.value;
  const month = parts.find((part) => part.type === "month")?.value;
  const day = parts.find((part) => part.type === "day")?.value;
  return `${year}-${month}-${day}`;
}

function cairoCalendarDaysUntil(target, now = new Date()) {
  const targetParts = cairoDateKey(target).split("-").map(Number);
  const nowParts = cairoDateKey(now).split("-").map(Number);
  const targetUtc = Date.UTC(targetParts[0], targetParts[1] - 1, targetParts[2]);
  const nowUtc = Date.UTC(nowParts[0], nowParts[1] - 1, nowParts[2]);
  return Math.round((targetUtc - nowUtc) / 86400000);
}

function formatArabicDate(date) {
  return new Intl.DateTimeFormat("ar-EG", {
    timeZone: "Africa/Cairo",
    year: "numeric",
    month: "long",
    day: "numeric",
  }).format(date);
}

function reminderCopy(academyName, end, days) {
  const displayName = academyName || "الأكاديمية";
  const dateText = formatArabicDate(end);
  if (days < 0) {
    return {
      title: "انتهى اشتراك الأكاديمية",
      message:
        `انتهى اشتراك أكاديمية "${displayName}" بتاريخ ${dateText}. ` +
        `يرجى التجديد لاستعادة الوصول، أو التواصل مع الدعم على واتساب ${SUPPORT_WHATSAPP}.`,
    };
  }
  if (days === 0) {
    return {
      title: "ينتهي اشتراك الأكاديمية اليوم",
      message:
        `ينتهي اشتراك أكاديمية "${displayName}" اليوم ${dateText}. ` +
        `يرجى التجديد اليوم لتجنب إيقاف الوصول، أو التواصل مع الدعم على واتساب ${SUPPORT_WHATSAPP}.`,
    };
  }
  return {
    title: `تنبيه: يتبقى ${days} أيام على انتهاء الاشتراك`,
    message:
      `ينتهي اشتراك أكاديمية "${displayName}" بتاريخ ${dateText} ` +
      `(متبقي ${days} أيام). يرجى التجديد قبل انتهاء المدة، أو التواصل مع الدعم على واتساب ${SUPPORT_WHATSAPP}.`,
  };
}

/**
 * Callable Cloud Function: createManagedUser
 * Securely creates a user account in Firebase Authentication and stores the
 * corresponding profile in Firestore under users/{uid}.
 * 
 * Authorization:
 * - superAdmin: can create admin or teacher for any valid academy.
 * - admin: can only create teacher for their own assigned academy.
 * - Client-supplied superAdmin role is strictly forbidden.
 */
exports.createManagedUser = onCall({ cors: true }, async (request) => {
  // 1. Require authenticated caller
  if (!request.auth || !request.auth.uid) {
    throw new HttpsError("unauthenticated", "يجب تسجيل الدخول لتنفيذ هذه العملية.");
  }

  const callerUid = request.auth.uid;

  // 2. Read authoritative caller profile from Firestore
  const callerDoc = await getFirestore().collection("users").doc(callerUid).get();
  if (!callerDoc.exists) {
    throw new HttpsError("permission-denied", "ملف المستخدم الخاص بك غير موجود.");
  }

  const callerData = callerDoc.data() || {};
  if (callerData.isActive !== true) {
    throw new HttpsError("permission-denied", "حسابك معطل ولا يملك صلاحية إدارة المستخدمين.");
  }

  const callerRole = callerData.role;
  if (callerRole !== "superAdmin" && callerRole !== "admin") {
    throw new HttpsError("permission-denied", "ليس لديك صلاحية لإنشاء مستخدمين.");
  }

  // 3. Extract and validate input data
  const data = request.data || {};
  const name = typeof data.name === "string" ? data.name.trim() : "";
  const rawEmail = typeof data.email === "string" ? data.email.trim() : "";
  const targetRole = typeof data.role === "string" ? data.role.trim() : "";
  const academyId = typeof data.academyId === "string" ? data.academyId.trim() : "";
  const teacherId = data.teacherId && typeof data.teacherId === "string" ? data.teacherId.trim() : null;

  if (!name) {
    throw new HttpsError("invalid-argument", "الاسم الكامل مطلوب.");
  }

  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  if (!rawEmail || !emailRegex.test(rawEmail)) {
    throw new HttpsError("invalid-argument", "يرجى إدخال بريد إلكتروني صالح.");
  }
  const email = rawEmail.toLowerCase();

  // Validate allowed roles: strictly admin or teacher (superAdmin forbidden)
  if (!["admin", "teacher"].includes(targetRole)) {
    throw new HttpsError(
      "invalid-argument",
      "الدور المحدد غير صالح. الأدوار المسموح بإنشائها هي مدير أكاديمية (admin) أو مدرس (teacher) فقط."
    );
  }

  // 4. Role & Academy permission enforcement
  if (callerRole === "admin") {
    if (targetRole !== "teacher") {
      throw new HttpsError(
        "permission-denied",
        "يمكن لمدير الأكاديمية إنشاء حسابات مدرسين فقط."
      );
    }
    if (callerData.academyId !== academyId) {
      throw new HttpsError(
        "permission-denied",
        "لا يمكنك إنشاء مستخدمين خارج نطاق أكاديميتك."
      );
    }
  }

  if (!academyId) {
    throw new HttpsError("invalid-argument", "معرف الأكاديمية مطلوب.");
  }

  // 5. Verify target academy existence and status
  const academyDoc = await getFirestore().collection("academies").doc(academyId).get();
  if (!academyDoc.exists) {
    throw new HttpsError("not-found", "الأكاديمية المحددة غير موجودة.");
  }
  const academyData = academyDoc.data() || {};

  // Super Admins may still provision users on suspended/expired academies so
  // they can resolve the subscription or support the academy. Academy admins
  // are blocked while their own academy is not operational.
  if (callerRole === "admin") {
    assertOperationalAcademyData(academyData);
    if (targetRole === "teacher") {
      await assertTeacherCapacity(getFirestore(), academyId, academyData);
    }
  }

  // 6. Check for existing Auth user with the same email
  let existingUser = null;
  try {
    existingUser = await getAuth().getUserByEmail(email);
  } catch (err) {
    if (err.code !== "auth/user-not-found") {
      console.error("Error checking existing email:", err);
      throw new HttpsError("internal", "فشل التحقق من البريد الإلكتروني.");
    }
  }

  if (existingUser) {
    throw new HttpsError("already-exists", "البريد الإلكتروني مستخدم بالفعل.");
  }

  // 7. Create Authentication User
  let newUser;
  try {
    newUser = await getAuth().createUser({
      email: email,
      displayName: name,
      disabled: false,
    });
  } catch (err) {
    console.error("Failed to create user in Firebase Auth:", err);
    if (err.code === "auth/email-already-exists") {
      throw new HttpsError("already-exists", "البريد الإلكتروني مستخدم بالفعل.");
    }
    throw new HttpsError("internal", "تعذر إنشاء حساب المصادقة للمستخدم.");
  }

  // 8. Set custom claims and create Firestore document with rollback
  let isProfileCreated = false;
  try {
    await getAuth().setCustomUserClaims(newUser.uid, {
      role: targetRole,
      academyId: academyId,
    });

    const userDocRef = getFirestore().collection("users").doc(newUser.uid);
    const profileData = {
      uid: newUser.uid,
      name: name,
      email: email,
      role: targetRole,
      academyId: academyId,
      isActive: true,
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
      createdBy: callerUid,
    };

    if (targetRole === "teacher") {
      profileData.teacherId = teacherId || newUser.uid;
    }

    await userDocRef.set(profileData);
    isProfileCreated = true;
  } catch (err) {
    console.error("Failed to write user profile to Firestore:", err);
    // Rollback the created Auth user to ensure consistency
    if (!isProfileCreated) {
      try {
        await getAuth().deleteUser(newUser.uid);
        console.log(`Successfully rolled back auth user ${newUser.uid}`);
      } catch (delErr) {
        console.error("Failed to delete orphaned auth user during rollback:", delErr);
      }
    }
    throw new HttpsError("internal", "تعذر حفظ بيانات المستخدم في قاعدة البيانات.");
  }

  // 9. Generate password setup/reset link
  let resetLink = null;
  try {
    resetLink = await getAuth().generatePasswordResetLink(email);
  } catch (linkErr) {
    console.warn("Could not generate password reset link:", linkErr);
  }

  return {
    success: true,
    uid: newUser.uid,
    name: name,
    email: email,
    role: targetRole,
    academyId: academyId,
    teacherId: targetRole === "teacher" ? (teacherId || newUser.uid) : null,
    resetLink: resetLink,
  };
});

/**
 * Callable Cloud Function: deleteManagedUser
 * Securely deletes a managed user's Firebase Authentication account and its
 * users/{uid} profile document.
 *
 * Authorization:
 * - superAdmin: can delete admin/teacher accounts in any academy.
 * - admin: can only delete teacher accounts that belong to their own academy.
 *
 * The function never trusts a client supplied role or academy: it re-reads the
 * target profile from Firestore and verifies the academy scope before deleting.
 */
exports.deleteManagedUser = onCall({ cors: true }, async (request) => {
  // 1. Require authenticated caller
  if (!request.auth || !request.auth.uid) {
    throw new HttpsError("unauthenticated", "يجب تسجيل الدخول لتنفيذ هذه العملية.");
  }

  const callerUid = request.auth.uid;

  // 2. Read authoritative caller profile
  const callerDoc = await getFirestore().collection("users").doc(callerUid).get();
  if (!callerDoc.exists) {
    throw new HttpsError("permission-denied", "ملف المستخدم الخاص بك غير موجود.");
  }

  const callerData = callerDoc.data() || {};
  if (callerData.isActive !== true) {
    throw new HttpsError("permission-denied", "حسابك معطل ولا يملك صلاحية إدارة المستخدمين.");
  }

  const callerRole = callerData.role;
  if (callerRole !== "superAdmin" && callerRole !== "admin") {
    throw new HttpsError("permission-denied", "ليس لديك صلاحية لحذف مستخدمين.");
  }

  // 3. Validate input
  const data = request.data || {};
  const uid = typeof data.uid === "string" ? data.uid.trim() : "";
  const academyId = typeof data.academyId === "string" ? data.academyId.trim() : "";

  if (!uid) {
    throw new HttpsError("invalid-argument", "معرف المستخدم مطلوب.");
  }
  if (!academyId) {
    throw new HttpsError("invalid-argument", "معرف الأكاديمية مطلوب.");
  }

  // 4. Never delete your own account through this endpoint.
  if (uid === callerUid) {
    throw new HttpsError("failed-precondition", "لا يمكنك حذف حسابك الحالي.");
  }

  // 5. Read the target profile and enforce the academy scope.
  const targetDoc = await getFirestore().collection("users").doc(uid).get();
  if (!targetDoc.exists) {
    throw new HttpsError("not-found", "حساب المستخدم غير موجود.");
  }
  const targetData = targetDoc.data() || {};

  if (targetData.role === "superAdmin") {
    throw new HttpsError("permission-denied", "لا يمكن حذف حساب مدير النظام.");
  }
  if (targetData.academyId !== academyId) {
    throw new HttpsError(
      "permission-denied",
      "الحساب المطلوب لا ينتمي إلى الأكاديمية المحددة."
    );
  }
  if (callerRole === "admin" && callerData.academyId !== academyId) {
    throw new HttpsError(
      "permission-denied",
      "لا يمكنك إدارة مستخدمين خارج نطاق أكاديميتك."
    );
  }
  if (callerRole === "admin") {
    await assertOperationalAcademy(getFirestore(), academyId);
  }

  // 6. Delete the Authentication account (ignore if it was already removed).
  try {
    await getAuth().deleteUser(uid);
  } catch (err) {
    if (err.code !== "auth/user-not-found") {
      console.error("Failed to delete auth user:", err);
      throw new HttpsError("internal", "تعذر حذف حساب المصادقة.");
    }
  }

  // 7. Remove the Firestore profile document.
  try {
    await getFirestore().collection("users").doc(uid).delete();
  } catch (err) {
    console.error("Failed to delete user profile:", err);
    throw new HttpsError("internal", "تعذر حذف بيانات المستخدم.");
  }

  return { success: true, uid: uid };
});

// ---------------------------------------------------------------------------
// Student account provisioning helpers
// ---------------------------------------------------------------------------

// Short student codes: "ST-" + 4 chars from an unambiguous alphabet
// (no 0/O/1/I). Generated on the client with nanoid and validated here; kept
// collision-free by a persistent studentCodes registry checked in a transaction.
const STUDENT_CODE_PREFIX = "ST-";
const STUDENT_CODE_LENGTH = 4;
const STUDENT_CODE_ALPHABET = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ";
const STUDENT_CODE_PATTERN = /^ST-[23456789ABCDEFGHJKLMNPQRSTUVWXYZ]{4}$/;

function normalizeStudentCode(value) {
  let code =
    typeof value === "string"
      ? value.trim().toUpperCase().replace(/\s+/g, "")
      : "";
  if (code.startsWith("ST") && !code.startsWith("ST-")) {
    code = `ST-${code.slice(2)}`;
  }
  return code;
}

function cleanStudentText(value, maxLength = 300) {
  const text = typeof value === "string" ? value.trim() : "";
  if (!text) return "";
  return text.slice(0, maxLength);
}

/**
 * Normalizes an Egyptian/international parent phone into a consistent digit
 * string used both as the stored parentPhone and as the student's Auth password.
 * Examples: "+20 101 234 5678" -> "01012345678", "00201012345678" -> "01012345678".
 */
function normalizeParentPhone(value) {
  let digits = typeof value === "string" ? value.replace(/\D+/g, "") : "";
  if (digits.startsWith("00")) digits = digits.slice(2);
  if (digits.startsWith("20") && digits.length >= 11) {
    digits = `0${digits.slice(2)}`;
  } else if (digits.length === 10 && digits.startsWith("1")) {
    digits = `0${digits}`;
  }
  return digits;
}

/** Produces a lowercase ASCII slug suitable for a domain label. */
function slugifyAscii(value, maxLength = 24) {
  return String(value || "")
    .trim()
    .toLowerCase()
    .normalize("NFKD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/[^a-z0-9]+/g, "")
    .slice(0, maxLength);
}

/**
 * Resolves the center slug used in `{studentCode}@{slug}.com`:
 * explicit academy.slug -> ASCII academy name -> academy code -> "daftar".
 */
function resolveCenterSlug(academyData) {
  const explicit = slugifyAscii(
    academyData.slug || academyData.subdomain || academyData.centerSlug
  );
  if (explicit.length >= 2) return explicit;

  const nameSlug = slugifyAscii(
    academyData.nameEn || academyData.englishName || academyData.name
  );
  if (nameSlug.length >= 2) return nameSlug;

  const codeSlug = slugifyAscii(academyData.code);
  if (codeSlug.length >= 2) return codeSlug;

  return "daftar";
}

function generateStudentCode() {
  const bytes = crypto.randomBytes(STUDENT_CODE_LENGTH);
  let suffix = "";
  for (let index = 0; index < STUDENT_CODE_LENGTH; index += 1) {
    suffix += STUDENT_CODE_ALPHABET[bytes[index] % STUDENT_CODE_ALPHABET.length];
  }
  return `${STUDENT_CODE_PREFIX}${suffix}`;
}

async function getStudentCount(db, academyId) {
  const counterSnap = await db
    .collection("academies")
    .doc(academyId)
    .collection("counters")
    .doc("students")
    .get();
  const rawCount = Number(counterSnap.data()?.count);
  if (counterSnap.exists && Number.isFinite(rawCount)) return rawCount;

  const studentsSnap = await db
    .collection("academies")
    .doc(academyId)
    .collection("students")
    .get();
  return studentsSnap.size;
}

async function assertStudentCapacity(db, academyId, academyData, currentCount) {
  const count = Number.isFinite(currentCount)
    ? currentCount
    : await getStudentCount(db, academyId);

  const planId = (academyData.planId || "").toString().trim();
  if (!planId) return;
  const planSnap = await db.collection("plans").doc(planId).get();
  if (!planSnap.exists) return;
  const plan = planSnap.data() || {};
  const limit = Number(plan.maxStudents ?? plan.students ?? 0);
  if (!Number.isFinite(limit) || limit <= 0 || count < limit) return;

  const planName = (plan.nameAr || plan.name || "").toString().trim();
  throw new HttpsError(
    "failed-precondition",
    `وصلت الأكاديمية إلى الحد الأقصى لعدد الطلاب (${limit})` +
      (planName ? ` في خطة ${planName}.` : ".")
  );
}

async function assertGroupsAvailable(db, academyId, groupIds) {
  const academyRef = db.collection("academies").doc(academyId);
  for (const groupId of groupIds) {
    const groupSnap = await academyRef.collection("Groups").doc(groupId).get();
    if (!groupSnap.exists) {
      throw new HttpsError("not-found", "المجموعة المحددة غير موجودة.");
    }
    const groupData = groupSnap.data() || {};
    const capacity = Number(groupData.capacity ?? 0);
    if (!Number.isFinite(capacity) || capacity <= 0) continue;

    const membersSnap = await academyRef
      .collection("groupMembers")
      .where("groupId", "==", groupId)
      .get();
    const activeCount = membersSnap.docs.filter(
      (doc) => (doc.data()?.status || "") === "active"
    ).length;
    if (activeCount >= capacity) {
      const groupName = (groupData.name || "").toString().trim();
      throw new HttpsError(
        "failed-precondition",
        `المجموعة ${groupName} مكتملة العدد (${capacity}/${capacity}).`
      );
    }
  }
}

/**
 * Callable Cloud Function: createStudentAccount
 * Creates a student end-to-end following the createManagedUser pattern:
 * 1. Validates the caller (active admin of the academy or superAdmin).
 * 2. Generates a unique, short, collision-free student code (registry-backed).
 * 3. Creates a Firebase Auth user with email `{code}@{centerSlug}.com` and
 *    password = normalized parent phone (never stored in plaintext).
 * 4. Sets custom claims `{ role: "student", academyId, studentId }`.
 * 5. Writes `users/{uid}`, the student document (with studentCode, normalized
 *    parentPhone, uid, authEmail), group memberships and counters atomically.
 */
exports.createStudentAccount = onCall({ cors: true }, async (request) => {
  // 1. Require authenticated caller and read the authoritative profile.
  if (!request.auth || !request.auth.uid) {
    throw new HttpsError("unauthenticated", "يجب تسجيل الدخول لتنفيذ هذه العملية.");
  }

  const callerUid = request.auth.uid;
  const db = getFirestore();
  const callerDoc = await db.collection("users").doc(callerUid).get();
  if (!callerDoc.exists) {
    throw new HttpsError("permission-denied", "ملف المستخدم الخاص بك غير موجود.");
  }

  const callerData = callerDoc.data() || {};
  if (callerData.isActive !== true) {
    throw new HttpsError("permission-denied", "حسابك معطل ولا يملك صلاحية إضافة طلاب.");
  }
  const callerRole = callerData.role;
  if (callerRole !== "superAdmin" && callerRole !== "admin") {
    throw new HttpsError("permission-denied", "ليس لديك صلاحية لإضافة طلاب.");
  }

  // 2. Validate input fields.
  const data = request.data || {};
  const name = cleanStudentText(data.name, 160);
  if (!name) {
    throw new HttpsError("invalid-argument", "اسم الطالب مطلوب.");
  }

  const rawParentPhoneInput =
    typeof data.parentPhone === "string" && data.parentPhone.trim()
      ? data.parentPhone.trim()
      : typeof data.guardianPhone === "string"
        ? data.guardianPhone.trim()
        : "";
  if (!rawParentPhoneInput) {
    throw new HttpsError(
      "invalid-argument",
      "رقم ولي الأمر مطلوب لإنشاء حساب الطالب."
    );
  }
  const parentPhone = normalizeParentPhone(rawParentPhoneInput);
  if (parentPhone.length < 6) {
    throw new HttpsError(
      "invalid-argument",
      "رقم ولي الأمر قصير جداً. يجب ألا يقل عن 6 أرقام ليكون صالحاً ككلمة مرور."
    );
  }
  if (parentPhone.length > 128) {
    throw new HttpsError("invalid-argument", "رقم ولي الأمر غير صالح.");
  }

  let academyId = typeof data.academyId === "string" ? data.academyId.trim() : "";
  if (callerRole === "admin") {
    const callerAcademyId =
      typeof callerData.academyId === "string" ? callerData.academyId.trim() : "";
    if (!callerAcademyId || (academyId && academyId !== callerAcademyId)) {
      throw new HttpsError(
        "permission-denied",
        "لا يمكنك إنشاء طلاب خارج نطاق أكاديميتك."
      );
    }
    academyId = callerAcademyId;
  }
  if (!academyId) {
    throw new HttpsError("invalid-argument", "معرف الأكاديمية مطلوب.");
  }

  // 3. Verify the academy, operational state, plan limit and group capacity.
  const academyRef = db.collection("academies").doc(academyId);
  const academyDoc = await academyRef.get();
  if (!academyDoc.exists) {
    throw new HttpsError("not-found", "الأكاديمية المحددة غير موجودة.");
  }
  const academyData = academyDoc.data() || {};
  if (callerRole === "admin") {
    assertOperationalAcademyData(academyData);
  }

  const initialStudentCount = await getStudentCount(db, academyId);
  await assertStudentCapacity(db, academyId, academyData, initialStudentCount);

  const rawGroupIds = Array.isArray(data.groupIds) ? data.groupIds : [];
  const groupIds = [
    ...new Set(
      rawGroupIds
        .map((id) => (typeof id === "string" ? id.trim() : ""))
        .filter(Boolean)
    ),
  ];
  await assertGroupsAvailable(db, academyId, groupIds);

  const centerSlug = resolveCenterSlug(academyData);
  const studentsCollection = academyRef.collection("students");
  const codesCollection = academyRef.collection("studentCodes");
  const studentRef = studentsCollection.doc();

  // 4. Allocate one unique short code (client-supplied via nanoid when present,
  //    server fallback otherwise) and create the Firebase Auth user.
  //    The studentCodes registry doc is never deleted with the student, so a
  //    code can never be reused after a student is removed.
  const requestedCodeRaw =
    typeof data.studentCode === "string" ? data.studentCode.trim() : "";
  const requestedCode = normalizeStudentCode(requestedCodeRaw);
  if (requestedCodeRaw && !STUDENT_CODE_PATTERN.test(requestedCode)) {
    throw new HttpsError(
      "invalid-argument",
      "كود الطالب غير صالح. الصيغة المطلوبة ST-XXXX (مثال: ST-4829)."
    );
  }

  const codeCollisionError = () =>
    new HttpsError(
      "already-exists",
      "كود الطالب مستخدم بالفعل. يرجى المحاولة مرة أخرى."
    );

  async function isCodeTaken(code, candidateRef, email) {
    const [codeSnap, legacySnap] = await Promise.all([
      candidateRef.get(),
      studentsCollection.where("studentCode", "==", code).limit(1).get(),
    ]);
    if (codeSnap.exists || !legacySnap.empty) return true;
    try {
      await getAuth().getUserByEmail(email);
      return true;
    } catch (err) {
      if (err.code === "auth/user-not-found") return false;
      console.error("Error checking existing student email:", err);
      throw new HttpsError("internal", "فشل التحقق من بريد الطالب.");
    }
  }

  async function reserveCode(code, candidateRef) {
    return db.runTransaction(async (transaction) => {
      const freshSnap = await transaction.get(candidateRef);
      if (freshSnap.exists) return false;
      transaction.set(candidateRef, {
        code,
        academyId,
        studentId: studentRef.id,
        status: "reserved",
        createdAt: FieldValue.serverTimestamp(),
        createdBy: callerUid,
      });
      return true;
    });
  }

  async function createAuthUserForCode(code, candidateRef) {
    const email = `${code.toLowerCase()}@${centerSlug}.com`;
    try {
      const user = await getAuth().createUser({
        email,
        password: parentPhone,
        displayName: name,
        disabled: false,
      });
      return { user, email };
    } catch (err) {
      await candidateRef.delete().catch(() => {});
      if (err.code === "auth/email-already-exists") {
        throw codeCollisionError();
      }
      if (
        err.code === "auth/invalid-password" ||
        err.code === "auth/weak-password"
      ) {
        throw new HttpsError(
          "invalid-argument",
          "رقم ولي الأمر غير صالح ككلمة مرور لحساب الطالب (الحد الأدنى 6 خانات)."
        );
      }
      if (err.code === "auth/invalid-email") {
        throw new HttpsError("invalid-argument", "بريد الطالب الإلكتروني غير صالح.");
      }
      if (err.code === "auth/operation-not-allowed") {
        throw new HttpsError(
          "failed-precondition",
          "تسجيل الدخول بالبريد وكلمة المرور غير مفعّل في Firebase Authentication."
        );
      }
      console.error("Failed to create student auth user:", err);
      throw new HttpsError("internal", "تعذر إنشاء حساب المصادقة للطالب.");
    }
  }

  let allocatedCode = "";
  let allocatedEmail = "";
  let codeRef = null;
  let newUser = null;

  if (requestedCode) {
    const candidateRef = codesCollection.doc(requestedCode);
    const candidateEmail = `${requestedCode.toLowerCase()}@${centerSlug}.com`;
    if (await isCodeTaken(requestedCode, candidateRef, candidateEmail)) {
      throw codeCollisionError();
    }
    const reserved = await reserveCode(requestedCode, candidateRef);
    if (!reserved) throw codeCollisionError();
    const created = await createAuthUserForCode(requestedCode, candidateRef);
    newUser = created.user;
    allocatedCode = requestedCode;
    allocatedEmail = created.email;
    codeRef = candidateRef;
  } else {
    // Backward-compatible server-side generation for callers that do not send
    // a nanoid-generated code.
    const maxAttempts = 25;
    for (let attempt = 0; attempt < maxAttempts; attempt += 1) {
      const code = generateStudentCode();
      const candidateRef = codesCollection.doc(code);
      const candidateEmail = `${code.toLowerCase()}@${centerSlug}.com`;
      if (await isCodeTaken(code, candidateRef, candidateEmail)) continue;
      const reserved = await reserveCode(code, candidateRef);
      if (!reserved) continue;
      try {
        const created = await createAuthUserForCode(code, candidateRef);
        newUser = created.user;
        allocatedCode = code;
        allocatedEmail = created.email;
        codeRef = candidateRef;
        break;
      } catch (err) {
        if (
          err instanceof HttpsError &&
          String(err.code || "").includes("already-exists")
        ) {
          continue;
        }
        throw err;
      }
    }
  }

  if (!newUser || !codeRef) {
    throw new HttpsError(
      "already-exists",
      "تعذر توليد كود طالب فريد بعد عدة محاولات. حاول مرة أخرى."
    );
  }

  // 5. Set custom claims and persist everything in one Firestore transaction,
  //    rolling back the Auth user and code reservation on any failure.
  try {
    await getAuth().setCustomUserClaims(newUser.uid, {
      role: "student",
      academyId,
      studentId: studentRef.id,
    });

    const rawAge = data.age;
    const ageValue =
      rawAge === null || rawAge === undefined || rawAge === ""
        ? Number.NaN
        : Number(rawAge);
    const age = Number.isFinite(ageValue) ? Math.trunc(ageValue) : null;
    const rawBalance = Number(data.balance ?? 0);
    const balance = Number.isFinite(rawBalance) ? rawBalance : 0;
    const guardianName = cleanStudentText(data.guardianName, 160);

    await db.runTransaction(async (transaction) => {
      const counterRef = academyRef.collection("counters").doc("students");
      const counterSnap = await transaction.get(counterRef);
      const counterCount = Number(counterSnap.data()?.count);
      const currentCount = Number.isFinite(counterCount)
        ? counterCount
        : initialStudentCount;

      const planId = (academyData.planId || "").toString().trim();
      let maxStudents = 0;
      let planName = "";
      if (planId) {
        const planSnap = await transaction.get(db.collection("plans").doc(planId));
        const plan = planSnap.data() || {};
        maxStudents = Number(plan.maxStudents ?? plan.students ?? 0);
        planName = (plan.nameAr || plan.name || "").toString().trim();
      }
      if (maxStudents > 0 && currentCount >= maxStudents) {
        throw new HttpsError(
          "failed-precondition",
          `وصلت الأكاديمية إلى الحد الأقصى لعدد الطلاب (${maxStudents})` +
            (planName ? ` في خطة ${planName}.` : ".")
        );
      }

      transaction.set(db.collection("users").doc(newUser.uid), {
        uid: newUser.uid,
        name,
        email: allocatedEmail,
        role: "student",
        academyId,
        studentId: studentRef.id,
        isActive: true,
        createdAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp(),
        createdBy: callerUid,
      });

      transaction.set(studentRef, {
        studentId: studentRef.id,
        uid: newUser.uid,
        studentCode: allocatedCode,
        studentNumber: allocatedCode,
        authEmail: allocatedEmail,
        fullName: name,
        name,
        phone: cleanStudentText(data.phone, 40),
        guardianName,
        guardian: guardianName,
        guardianPhone: parentPhone,
        parentPhone,
        birthDate: cleanStudentText(data.birthDate, 40),
        age,
        address: cleanStudentText(data.address, 400),
        gender: cleanStudentText(data.gender, 20),
        countryId: cleanStudentText(data.countryId, 120),
        countryName: cleanStudentText(data.countryName, 160),
        status: data.status === "inactive" ? "inactive" : "active",
        notes: cleanStudentText(data.notes, 1000),
        balance,
        createdAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp(),
        createdBy: callerUid,
      });

      transaction.set(
        codeRef,
        {
          status: "active",
          updatedAt: FieldValue.serverTimestamp(),
        },
        { merge: true }
      );

      for (const groupId of groupIds) {
        const membershipId = `${groupId}_${studentRef.id}`;
        transaction.set(
          academyRef.collection("groupMembers").doc(membershipId),
          {
            membershipId,
            studentId: studentRef.id,
            groupId,
            joinedAt: FieldValue.serverTimestamp(),
            status: "active",
            createdAt: FieldValue.serverTimestamp(),
            updatedAt: FieldValue.serverTimestamp(),
          }
        );
        transaction.update(academyRef.collection("Groups").doc(groupId), {
          students: FieldValue.increment(1),
          updatedAt: FieldValue.serverTimestamp(),
        });
      }

      transaction.set(
        counterRef,
        {
          count: currentCount + 1,
          updatedAt: FieldValue.serverTimestamp(),
        },
        { merge: true }
      );
    });
  } catch (err) {
    console.error("Failed to persist student:", err);
    try {
      await getAuth().deleteUser(newUser.uid);
    } catch (delErr) {
      console.error("Failed to rollback student auth user:", delErr);
    }
    await codeRef.delete().catch(() => {});
    if (err instanceof HttpsError) throw err;
    throw new HttpsError("internal", "تعذر حفظ بيانات الطالب في قاعدة البيانات.");
  }

  return {
    success: true,
    studentId: studentRef.id,
    uid: newUser.uid,
    studentCode: allocatedCode,
    email: allocatedEmail,
    parentPhone,
    academyId,
  };
});

/**
 * Callable Cloud Function: deleteAcademyPermanently
 * Permanently and irreversibly deletes an academy and cascades deletion to:
 * 1. Associated Firebase Auth accounts (strictly exclusive admin & teacher accounts).
 * 2. Associated Firestore profile documents (users/{uid} for those accounts).
 * 3. All files stored under academies/{academyId}/ in Firebase Storage.
 * 4. The academy document itself and all subcollections recursively
 *    (students, Teachers, Groups, groupMembers, Lessons, Attendance, Payments,
 *    monthlySubscriptions, etc.) via getFirestore().recursiveDelete().
 *
 * Security & Guardrails:
 * - Only callable by an active Super Admin (role === "superAdmin" and isActive === true).
 * - Requires explicit academyId and matching confirmationName.
 * - Under NO circumstance does it delete any superAdmin accounts or the caller's own account.
 * - Target academy must exist in Firestore.
 */
exports.deleteAcademyPermanently = onCall({ cors: true }, async (request) => {
  // 1. Require authenticated caller
  if (!request.auth || !request.auth.uid) {
    throw new HttpsError("unauthenticated", "يجب تسجيل الدخول لتنفيذ هذه العملية.");
  }

  const callerUid = request.auth.uid;

  // 2. Authoritative caller profile check
  const callerDoc = await getFirestore().collection("users").doc(callerUid).get();
  if (!callerDoc.exists) {
    throw new HttpsError("permission-denied", "ملف المستخدم الخاص بك غير موجود.");
  }

  const callerData = callerDoc.data() || {};
  if (callerData.isActive !== true || callerData.role !== "superAdmin") {
    throw new HttpsError(
      "permission-denied",
      "هذه العملية مقتصرة حصرياً على المشرف العام للمنصة."
    );
  }

  // 3. Input validation
  const data = request.data || {};
  const academyId = typeof data.academyId === "string" ? data.academyId.trim() : "";
  const confirmationName =
    typeof data.confirmationName === "string" ? data.confirmationName.trim() : "";

  if (!academyId) {
    throw new HttpsError("invalid-argument", "معرف الأكاديمية مطلوب.");
  }
  if (!confirmationName) {
    throw new HttpsError(
      "invalid-argument",
      "يرجى إدخال اسم الأكاديمية لتأكيد عملية الحذف."
    );
  }

  // 4. Verify target academy existence and matching confirmation name
  const academyRef = getFirestore().collection("academies").doc(academyId);
  const academyDoc = await academyRef.get();
  if (!academyDoc.exists) {
    throw new HttpsError("not-found", "الأكاديمية المحددة غير موجودة.");
  }

  const academyData = academyDoc.data() || {};
  const actualName = (academyData.name || "").trim();
  if (actualName.toLowerCase() !== confirmationName.toLowerCase()) {
    throw new HttpsError(
      "invalid-argument",
      "اسم الأكاديمية المدخل للتأكيد غير متطابق مع الاسم الفعلي للأكاديمية."
    );
  }

  console.log(
    `Starting permanent cascade deletion for academy ${academyId} (${actualName}) by superAdmin ${callerUid}`
  );

  // 5. Delete associated Firebase Authentication accounts and users/{uid} documents
  const usersSnapshot = await admin
    .firestore()
    .collection("users")
    .where("academyId", "==", academyId)
    .get();

  const deletedAuthUids = new Set();

  for (const userDoc of usersSnapshot.docs) {
    const userData = userDoc.data() || {};
    const uid = userDoc.id;

    // Safety checks: NEVER delete superAdmin or caller
    if (userData.role === "superAdmin" || uid === callerUid) {
      console.warn(`Skipping superAdmin / caller user ${uid} during academy deletion`);
      continue;
    }

    // Only delete admin or teacher roles
    if (userData.role === "admin" || userData.role === "teacher") {
      try {
        await getAuth().deleteUser(uid);
        deletedAuthUids.add(uid);
        console.log(`Deleted Auth user ${uid} (${userData.email}) for academy ${academyId}`);
      } catch (err) {
        if (err.code !== "auth/user-not-found") {
          console.error(`Error deleting Auth user ${uid}:`, err);
        }
      }

      try {
        await userDoc.ref.delete();
      } catch (err) {
        console.error(`Error deleting user doc ${uid}:`, err);
      }
    }
  }

  // Also check subcollection Teachers for any auth uid mappings not yet deleted
  try {
    const teachersSnapshot = await academyRef.collection("Teachers").get();
    for (const teacherDoc of teachersSnapshot.docs) {
      const teacherData = teacherDoc.data() || {};
      const candidateUid = teacherData.uid || teacherDoc.id;
      if (
        candidateUid &&
        candidateUid !== callerUid &&
        !deletedAuthUids.has(candidateUid)
      ) {
        try {
          const authUser = await getAuth().getUser(candidateUid);
          if (authUser && authUser.customClaims?.role !== "superAdmin") {
            await getAuth().deleteUser(candidateUid);
            deletedAuthUids.add(candidateUid);
            console.log(`Deleted additional teacher Auth user ${candidateUid}`);
          }
        } catch (err) {
          // Ignore if user not found or already deleted
        }
      }
    }
  } catch (err) {
    console.warn("Notice checking teachers subcollection for auth users:", err.message);
  }

  // 6. Delete all files in Firebase Storage under academies/{academyId}/
  try {
    const bucket = getStorage().bucket();
    const prefix = `academies/${academyId}/`;
    await bucket.deleteFiles({ prefix });
    console.log(`Deleted storage files with prefix ${prefix}`);
  } catch (err) {
    console.warn(`Storage deletion notice for academy ${academyId}:`, err.message);
  }

  // 7. Recursive cascade delete of the Firestore academy document and all its subcollections
  try {
    await getFirestore().recursiveDelete(academyRef);
    console.log(`Successfully recursive-deleted academy Firestore tree for ${academyId}`);
  } catch (err) {
    console.error(`Failed to recursiveDelete academy ${academyId}:`, err);
    throw new HttpsError(
      "internal",
      "حدث خطأ أثناء حذف بيانات الأكاديمية من قاعدة البيانات."
    );
  }

  return {
    success: true,
    academyId: academyId,
    deletedAuthAccounts: deletedAuthUids.size,
    message: "تم حذف الأكاديمية وكافة البيانات والحسابات والملفات المرتبطة بها بنجاح.",
  };
});

/**
 * Callable Cloud Function: cleanupTeacherGroupsField
 * Safely removes the legacy `groups` field from teacher documents. Group
 * assignments now live exclusively on group documents (`teacherIds`), so a
 * teacher document must never keep its own copy of the relationship.
 *
 * This is an explicit, on-demand migration: it is never run automatically on
 * startup and never rewrites any other field.
 *
 * Authorization:
 * - superAdmin: may target any single academy or every academy.
 * - admin: only their own academy.
 *
 * Input (all optional): { academyId?: string, dryRun?: boolean }
 * Returns: { success, dryRun, scanned, cleaned }
 */
exports.cleanupTeacherGroupsField = onCall({ cors: true }, async (request) => {
  // 1. Require authenticated caller
  if (!request.auth || !request.auth.uid) {
    throw new HttpsError("unauthenticated", "يجب تسجيل الدخول لتنفيذ هذه العملية.");
  }

  const callerUid = request.auth.uid;

  // 2. Read authoritative caller profile
  const callerDoc = await getFirestore().collection("users").doc(callerUid).get();
  if (!callerDoc.exists) {
    throw new HttpsError("permission-denied", "ملف المستخدم الخاص بك غير موجود.");
  }

  const callerData = callerDoc.data() || {};
  if (callerData.isActive !== true) {
    throw new HttpsError("permission-denied", "حسابك معطل ولا يملك صلاحية تنفيذ هذه العملية.");
  }

  const callerRole = callerData.role;
  if (callerRole !== "superAdmin" && callerRole !== "admin") {
    throw new HttpsError("permission-denied", "ليس لديك صلاحية تنفيذ هذه العملية.");
  }

  // 3. Validate input
  const data = request.data || {};
  const requestedAcademyId =
    typeof data.academyId === "string" ? data.academyId.trim() : "";
  const dryRun = data.dryRun === true;

  // 4. Resolve the academy scope (admin is always locked to its own academy).
  let academyIds;
  if (callerRole === "admin") {
    const ownAcademy = callerData.academyId;
    if (!ownAcademy) {
      throw new HttpsError("failed-precondition", "لا توجد أكاديمية مرتبطة بحسابك.");
    }
    if (requestedAcademyId && requestedAcademyId !== ownAcademy) {
      throw new HttpsError(
        "permission-denied",
        "لا يمكنك إدارة مستخدمين خارج نطاق أكاديميتك."
      );
    }
    academyIds = [ownAcademy];
  } else if (requestedAcademyId) {
    academyIds = [requestedAcademyId];
  } else {
    const academiesSnapshot = await getFirestore().collection("academies").get();
    academyIds = academiesSnapshot.docs.map((doc) => doc.id);
  }

  let scanned = 0;
  let cleaned = 0;
  const batches = [];

  for (const academyId of academyIds) {
    const teachersSnapshot = await getFirestore()
      .collection("academies")
      .doc(academyId)
      .collection("Teachers")
      .get();

    let batch = getFirestore().batch();
    let operationsInBatch = 0;

    for (const teacherDoc of teachersSnapshot.docs) {
      scanned += 1;
      const teacherData = teacherDoc.data() || {};
      if (!Object.prototype.hasOwnProperty.call(teacherData, "groups")) {
        continue;
      }

      cleaned += 1;
      if (dryRun) continue;

      batch.update(teacherDoc.ref, {
        groups: FieldValue.delete(),
      });
      operationsInBatch += 1;

      if (operationsInBatch >= 400) {
        batches.push(batch);
        batch = getFirestore().batch();
        operationsInBatch = 0;
      }
    }

    if (operationsInBatch > 0) {
      batches.push(batch);
    }
  }

  await Promise.all(batches.map((batch) => batch.commit()));

  return {
    success: true,
    dryRun: dryRun,
    scanned: scanned,
    cleaned: cleaned,
  };
});

// ============================================================================
// LESSON GENERATION & MANAGEMENT WORKFLOW
// ============================================================================

/**
 * Computes the date string (YYYY-MM-DD), weekday name ('saturday'..'friday'),
 * and a normalized midday Date object in the Africa/Cairo timezone.
 */
function getCairoDateInfo(date = new Date()) {
  const formatterDate = new Intl.DateTimeFormat("en-CA", {
    timeZone: "Africa/Cairo",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  });
  const dateString = formatterDate.format(date); // "YYYY-MM-DD"

  const formatterDay = new Intl.DateTimeFormat("en-US", {
    timeZone: "Africa/Cairo",
    weekday: "long",
  });
  const dayOfWeek = formatterDay.format(date).toLowerCase(); // "saturday", "sunday", etc.

  const parts = dateString.split("-").map(Number);
  // Noon UTC timestamp represents the local Cairo calendar date cleanly
  const dateObj = new Date(Date.UTC(parts[0], parts[1] - 1, parts[2], 12, 0, 0));

  return { dateString, dayOfWeek, dateObj };
}

/**
 * Core idempotent lesson generator for a single academy on a given date.
 */
async function generateLessonsForAcademyDate(academyId, targetDateString, targetDayOfWeek, targetDateObj) {
  const db = getFirestore();

  // 1. Check academy status
  const academyDoc = await db.collection("academies").doc(academyId).get();
  if (!academyDoc.exists) return { skipped: true, reason: "academy-not-found" };
  const academyData = academyDoc.data() || {};
  if (isManualSuspensionData(academyData)) {
    return { skipped: true, reason: "academy-suspended" };
  }
  if (isSubscriptionExpiredData(academyData)) {
    return { skipped: true, reason: "academy-subscription-expired" };
  }

  // 2. Fetch approved holidays / exceptions for this date
  const exceptionsSnap = await db
    .collection("academies")
    .doc(academyId)
    .collection("ScheduleExceptions")
    .where("dateString", "==", targetDateString)
    .get();

  const groupExceptions = {};
  let academyHoliday = null;

  for (const doc of exceptionsSnap.docs) {
    const exc = doc.data() || {};
    if (!exc.groupId || exc.groupId === "all") {
      academyHoliday = exc;
    } else {
      groupExceptions[exc.groupId] = exc;
    }
  }

  // 3. Fetch teachers map for authoritatively snapshotting teacher names
  const teachersSnap = await db
    .collection("academies")
    .doc(academyId)
    .collection("Teachers")
    .get();

  const teachersMap = {};
  for (const doc of teachersSnap.docs) {
    const tData = doc.data() || {};
    teachersMap[doc.id] = tData.name || "";
  }

  // 4. Fetch all groups
  const groupsSnap = await db
    .collection("academies")
    .doc(academyId)
    .collection("Groups")
    .get();

  let createdCount = 0;
  let preservedCount = 0;
  let skippedNotScheduledCount = 0;
  let invalidScheduleCount = 0;
  let skippedInactiveGroupCount = 0;
  const batches = [];
  let currentBatch = db.batch();
  let opsCount = 0;

  for (const groupDoc of groupsSnap.docs) {
    const groupData = groupDoc.data() || {};
    if (groupData.status === "suspended" || groupData.isActive === false) {
      skippedInactiveGroupCount += 1;
      continue;
    }

    const rawWorkingDays = groupData.workingDays;
    if (!Array.isArray(rawWorkingDays) || rawWorkingDays.length === 0) {
      skippedNotScheduledCount += 1;
      continue;
    }

    // Resolve assigned teacher details
    const teacherIds = Array.isArray(groupData.teacherIds) ? groupData.teacherIds : [];
    const primaryTeacherId = teacherIds.length > 0 ? teacherIds[0] : "";
    const teacherNames = teacherIds.map((id) => teachersMap[id]).filter(Boolean);
    const teacherName = teacherNames.join("، ");

    // Check sessions on target day
    const matchingDays = rawWorkingDays.filter((day) => {
      if (!day) return false;
      const dayName = String(day.day || "").toLowerCase().trim();
      return dayName === targetDayOfWeek;
    });

    if (matchingDays.length === 0) {
      skippedNotScheduledCount += 1;
      continue;
    }

    const activeMatchingDays = matchingDays.filter((day) => day.isAvailable === true);
    if (activeMatchingDays.length === 0) {
      skippedNotScheduledCount += 1;
      continue;
    }

    for (const day of activeMatchingDays) {
      const startTime = Number(day.startTime);
      const endTime = Number(day.endTime);
      if (isNaN(startTime) || isNaN(endTime) || endTime <= startTime) {
        invalidScheduleCount += 1;
        continue;
      }

      // Deterministic lesson ID guarantees idempotency
      const lessonId = `${groupDoc.id}_${targetDateString}_${startTime}`;
      const lessonRef = db
        .collection("academies")
        .doc(academyId)
        .collection("Lessons")
        .doc(lessonId);

      const existingSnap = await lessonRef.get();
      if (existingSnap.exists) {
        const existingData = existingSnap.data() || {};
        // If lesson has recorded attendance, is completed, cancelled, holiday, or manually overridden, preserve it strictly
        if (
          existingData.isManuallyOverridden === true ||
          existingData.isAttendanceRecorded === true ||
          existingData.status === "completed" ||
          existingData.status === "cancelled" ||
          existingData.status === "holiday"
        ) {
          preservedCount += 1;
          continue;
        }
      }

      // Check exception / holiday status
      const exc = groupExceptions[groupDoc.id] || academyHoliday;
      let status = "scheduled";
      let cancellationReason = null;
      let holidayId = null;

      if (exc) {
        if (exc.type === "holiday") {
          status = "holiday";
          cancellationReason = exc.reason || "عطلة رسمية معتمدة";
          holidayId = exc.exceptionId || null;
        } else if (exc.type === "cancellation") {
          status = "cancelled";
          cancellationReason = exc.reason || "إلغاء مسبق معتمد";
        }
      }

      const lessonPayload = {
        lessonId: lessonId,
        groupId: groupDoc.id,
        groupName: (groupData.name || "").trim(),
        subject: (groupData.subject || "").trim(),
        location: (groupData.location || groupData.room || "").trim(),
        teacherId: primaryTeacherId,
        teacherIds: teacherIds,
        teacherName: teacherName,
        lessonDate: Timestamp.fromDate(targetDateObj),
        dateString: targetDateString,
        startTime: startTime,
        endTime: endTime,
        status: status,
        isAttendanceRecorded: false,
        isGeneratedAutomatically: true,
        cancellationReason: cancellationReason,
        holidayId: holidayId,
        updatedAt: FieldValue.serverTimestamp(),
      };

      if (!existingSnap.exists) {
        lessonPayload.createdAt = FieldValue.serverTimestamp();
      }

      currentBatch.set(lessonRef, lessonPayload, { merge: true });
      opsCount += 1;
      createdCount += 1;

      if (opsCount >= 400) {
        batches.push(currentBatch);
        currentBatch = db.batch();
        opsCount = 0;
      }
    }
  }

  if (opsCount > 0) {
    batches.push(currentBatch);
  }

  await Promise.all(batches.map((b) => b.commit()));

  return {
    academyId: academyId,
    dateString: targetDateString,
    dayOfWeek: targetDayOfWeek,
    created: createdCount,
    skippedAlreadyExists: preservedCount,
    preserved: preservedCount,
    skippedNotScheduled: skippedNotScheduledCount,
    invalidSchedules: invalidScheduleCount,
    skippedInactive: skippedInactiveGroupCount,
    totalGroups: groupsSnap.size,
  };
}

/**
 * Scheduled Cloud Function: dailyLessonGeneration
 * Runs once every morning at 00:05 Cairo time (Africa/Cairo).
 * Generates scheduled lessons for all active academies based on group recurring workingDays.
 */
exports.dailyLessonGeneration = onSchedule(
  {
    schedule: "5 0 * * *",
    timeZone: "Africa/Cairo",
  },
  async (event) => {
    const cairoInfo = getCairoDateInfo();
    console.log(`[dailyLessonGeneration] Running for date: ${cairoInfo.dateString} (${cairoInfo.dayOfWeek})`);

    const db = getFirestore();
    const academiesSnap = await db.collection("academies").get();

    let totalCreated = 0;
    let totalPreserved = 0;

    for (const academyDoc of academiesSnap.docs) {
      try {
        const res = await generateLessonsForAcademyDate(
          academyDoc.id,
          cairoInfo.dateString,
          cairoInfo.dayOfWeek,
          cairoInfo.dateObj
        );
        if (res && res.created !== undefined) {
          totalCreated += res.created;
          totalPreserved += res.preserved;
        }
      } catch (err) {
        console.error(`[dailyLessonGeneration] Failed for academy ${academyDoc.id}:`, err);
      }
    }

    console.log(
      `[dailyLessonGeneration] Finished. Total created: ${totalCreated}, preserved: ${totalPreserved}`
    );
  }
);

/**
 * Firestore Trigger: syncLessonsOnGroupChange
 * Synchronizes future scheduled lessons whenever a group is created, updated, or deleted.
 */
exports.syncLessonsOnGroupChange = onDocumentWritten(
  "academies/{academyId}/Groups/{groupId}",
  async (event) => {
    const academyId = event.params.academyId;
    const groupId = event.params.groupId;
    const db = getFirestore();

    const cairoInfo = getCairoDateInfo();
    const todayDateString = cairoInfo.dateString;

    // Case 1: Group Deleted
    if (!event.data.after.exists) {
      console.log(`[syncLessonsOnGroupChange] Group deleted: ${groupId} in ${academyId}`);

      // Query future scheduled lessons for this group that haven't recorded attendance
      const futureLessonsSnap = await db
        .collection("academies")
        .doc(academyId)
        .collection("Lessons")
        .where("groupId", "==", groupId)
        .where("dateString", ">=", todayDateString)
        .where("status", "==", "scheduled")
        .where("isAttendanceRecorded", "==", false)
        .get();

      if (futureLessonsSnap.empty) return;

      const batch = db.batch();
      for (const doc of futureLessonsSnap.docs) {
        batch.update(doc.ref, {
          status: "cancelled",
          cancellationReason: "تم حذف المجموعة",
          updatedAt: FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      return;
    }

    const afterData = event.data.after.data() || {};
    const beforeData = event.data.before ? event.data.before.data() || {} : {};

    // Case 2: Group Created
    if (!event.data.before || !event.data.before.exists) {
      console.log(`[syncLessonsOnGroupChange] Group created: ${groupId}`);
      // If today matches one of group's configured working days, idempotently generate today's session
      await generateLessonsForAcademyDate(
        academyId,
        cairoInfo.dateString,
        cairoInfo.dayOfWeek,
        cairoInfo.dateObj
      );
      return;
    }

    // Case 3: Group Updated
    // Detect changes in name, subject, location, teacherIds, or workingDays
    const nameChanged = beforeData.name !== afterData.name;
    const subjectChanged = beforeData.subject !== afterData.subject;
    const locationChanged =
      (beforeData.location || beforeData.room) !== (afterData.location || afterData.room);
    const teacherIdsChanged =
      JSON.stringify(beforeData.teacherIds || []) !== JSON.stringify(afterData.teacherIds || []);
    const workingDaysChanged =
      JSON.stringify(beforeData.workingDays || []) !== JSON.stringify(afterData.workingDays || []);

    if (!nameChanged && !subjectChanged && !locationChanged && !teacherIdsChanged && !workingDaysChanged) {
      return;
    }

    console.log(`[syncLessonsOnGroupChange] Updating future lessons for group: ${groupId}`);

    // Query future eligible lessons
    const futureLessonsSnap = await db
      .collection("academies")
      .doc(academyId)
      .collection("Lessons")
      .where("groupId", "==", groupId)
      .where("dateString", ">=", todayDateString)
      .where("status", "==", "scheduled")
      .where("isAttendanceRecorded", "==", false)
      .get();

    if (futureLessonsSnap.empty) return;

    // Pre-fetch teacher name if teacherIds changed
    let teacherName = "";
    const teacherIds = Array.isArray(afterData.teacherIds) ? afterData.teacherIds : [];
    const primaryTeacherId = teacherIds.length > 0 ? teacherIds[0] : "";
    if (teacherIds.length > 0) {
      const teacherDocs = await Promise.all(
        teacherIds.map((id) =>
          db.collection("academies").doc(academyId).collection("Teachers").doc(id).get()
        )
      );
      teacherName = teacherDocs
        .map((d) => (d.exists ? d.data().name : ""))
        .filter(Boolean)
        .join("، ");
    }

    // Map active working days by lowercase day name
    const activeDaysMap = {};
    if (Array.isArray(afterData.workingDays)) {
      for (const d of afterData.workingDays) {
        if (d && d.isAvailable === true && Number(d.endTime) > Number(d.startTime)) {
          activeDaysMap[String(d.day || "").toLowerCase().trim()] = d;
        }
      }
    }

    const batch = db.batch();

    for (const doc of futureLessonsSnap.docs) {
      const lessonData = doc.data() || {};
      if (lessonData.isManuallyOverridden === true) {
        continue;
      }
      const lessonDateString = lessonData.dateString;
      const parts = (lessonDateString || "").split("-").map(Number);
      if (parts.length < 3) continue;

      const lessonDateObj = new Date(Date.UTC(parts[0], parts[1] - 1, parts[2], 12, 0, 0));
      const formatterDay = new Intl.DateTimeFormat("en-US", {
        timeZone: "Africa/Cairo",
        weekday: "long",
      });
      const lessonDayOfWeek = formatterDay.format(lessonDateObj).toLowerCase();

      const activeDay = activeDaysMap[lessonDayOfWeek];

      if (!activeDay) {
        // Weekday is no longer active in group schedule: cancel future lesson safely
        batch.update(doc.ref, {
          status: "cancelled",
          cancellationReason: "تم تغيير جدول المجموعة الأسبوعي",
          updatedAt: FieldValue.serverTimestamp(),
        });
      } else {
        // Weekday still active: update times and metadata
        const updates = {
          updatedAt: FieldValue.serverTimestamp(),
        };
        if (nameChanged) updates.groupName = (afterData.name || "").trim();
        if (subjectChanged) updates.subject = (afterData.subject || "").trim();
        if (locationChanged) {
          updates.location = (afterData.location || afterData.room || "").trim();
        }
        if (teacherIdsChanged) {
          updates.teacherId = primaryTeacherId;
          updates.teacherIds = teacherIds;
          updates.teacherName = teacherName;
        }
        if (workingDaysChanged) {
          updates.startTime = Number(activeDay.startTime);
          updates.endTime = Number(activeDay.endTime);
        }
        batch.update(doc.ref, updates);
      }
    }

    await batch.commit();
  }
);

/**
 * Callable Function: generateLessonsForDate
 * Allows an authorized administrator to manually trigger/reconcile lesson generation
 * for today or a specific date.
 */
exports.generateLessonsForDate = onCall({ cors: true }, async (request) => {
  if (!request.auth || !request.auth.uid) {
    throw new HttpsError("unauthenticated", "يجب تسجيل الدخول لتنفيذ هذه العملية.");
  }

  const callerUid = request.auth.uid;
  const callerDoc = await getFirestore().collection("users").doc(callerUid).get();
  if (!callerDoc.exists || callerDoc.data().isActive !== true) {
    throw new HttpsError("permission-denied", "حسابك معطل أو غير مصرح له.");
  }

  const callerRole = callerDoc.data().role;
  const callerAcademyId = callerDoc.data().academyId;
  if (callerRole !== "admin" && callerRole !== "superAdmin") {
    throw new HttpsError("permission-denied", "ليس لديك صلاحية لإنشاء الدروس.");
  }

  const data = request.data || {};
  const academyId = callerRole === "admin" ? callerAcademyId : (data.academyId || callerAcademyId);
  if (!academyId) {
    throw new HttpsError("invalid-argument", "معرف الأكاديمية مطلوب.");
  }
  if (callerRole === "admin") {
    await assertOperationalAcademy(getFirestore(), academyId);
  }

  let targetDateString = typeof data.dateString === "string" ? data.dateString.trim() : "";
  let cairoInfo;
  if (targetDateString && /^\d{4}-\d{2}-\d{2}$/.test(targetDateString)) {
    const parts = targetDateString.split("-").map(Number);
    const dateObj = new Date(Date.UTC(parts[0], parts[1] - 1, parts[2], 12, 0, 0));
    const formatterDay = new Intl.DateTimeFormat("en-US", {
      timeZone: "Africa/Cairo",
      weekday: "long",
    });
    cairoInfo = {
      dateString: targetDateString,
      dayOfWeek: formatterDay.format(dateObj).toLowerCase(),
      dateObj: dateObj,
    };
  } else {
    cairoInfo = getCairoDateInfo();
  }

  const result = await generateLessonsForAcademyDate(
    academyId,
    cairoInfo.dateString,
    cairoInfo.dayOfWeek,
    cairoInfo.dateObj
  );

  return { success: true, ...result };
});

/**
 * Callable Function: cancelLesson
 * Allows an authorized administrator to cancel a specific lesson with a reason.
 */
exports.cancelLesson = onCall({ cors: true }, async (request) => {
  if (!request.auth || !request.auth.uid) {
    throw new HttpsError("unauthenticated", "يجب تسجيل الدخول لتنفيذ هذه العملية.");
  }

  const callerUid = request.auth.uid;
  const callerDoc = await getFirestore().collection("users").doc(callerUid).get();
  if (!callerDoc.exists || callerDoc.data().isActive !== true) {
    throw new HttpsError("permission-denied", "حسابك غير مصرح له بتنفيذ هذه العملية.");
  }

  const callerRole = callerDoc.data().role;
  const callerAcademyId = callerDoc.data().academyId;
  if (callerRole !== "admin" && callerRole !== "superAdmin") {
    throw new HttpsError("permission-denied", "ليس لديك صلاحية لإلغاء الدروس.");
  }

  const data = request.data || {};
  const academyId = callerRole === "admin" ? callerAcademyId : (data.academyId || callerAcademyId);
  const lessonId = typeof data.lessonId === "string" ? data.lessonId.trim() : "";
  const reason = typeof data.reason === "string" ? data.reason.trim() : "";

  if (!academyId || !lessonId) {
    throw new HttpsError("invalid-argument", "معرف الأكاديمية والدرس مطلوبان.");
  }
  if (callerRole === "admin") {
    await assertOperationalAcademy(getFirestore(), academyId);
  }

  const lessonRef = admin
    .firestore()
    .collection("academies")
    .doc(academyId)
    .collection("Lessons")
    .doc(lessonId);

  const lessonSnap = await lessonRef.get();
  if (!lessonSnap.exists) {
    throw new HttpsError("not-found", "الدرس غير موجود.");
  }

  const lessonData = lessonSnap.data() || {};
  if (lessonData.isAttendanceRecorded === true) {
    throw new HttpsError(
      "failed-precondition",
      "لا يمكن إلغاء درس مسجل له حضور بالفعل للحفاظ على السجلات التاريخية."
    );
  }
  if (lessonData.status === "completed") {
    throw new HttpsError(
      "failed-precondition",
      "لا يمكن إلغاء درس مكتمل."
    );
  }

  const batch = getFirestore().batch();
  batch.update(lessonRef, {
    status: "cancelled",
    cancellationReason: reason || "تم الإلغاء بواسطة مدير الأكاديمية",
    cancelledBy: callerUid,
    cancelledAt: FieldValue.serverTimestamp(),
    isManuallyOverridden: true,
    statusModifiedBy: callerUid,
    statusModifiedAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });

  const exceptionRef = admin
    .firestore()
    .collection("academies")
    .doc(academyId)
    .collection("ScheduleExceptions")
    .doc();
  batch.set(exceptionRef, {
    exceptionId: exceptionRef.id,
    academyId: academyId,
    groupId: lessonData.groupId || "",
    dateString: lessonData.dateString || "",
    type: "cancellation",
    reason: reason || "تم الإلغاء بواسطة مدير الأكاديمية",
    createdBy: callerUid,
    createdAt: FieldValue.serverTimestamp(),
  });

  await batch.commit();

  return { success: true, lessonId: lessonId };
});

/**
 * Callable Function: declareGroupHoliday
 * Allows an administrator to declare an official holiday for a group or all groups on a date.
 */
exports.declareGroupHoliday = onCall({ cors: true }, async (request) => {
  if (!request.auth || !request.auth.uid) {
    throw new HttpsError("unauthenticated", "يجب تسجيل الدخول لتنفيذ هذه العملية.");
  }

  const callerUid = request.auth.uid;
  const callerDoc = await getFirestore().collection("users").doc(callerUid).get();
  if (!callerDoc.exists || callerDoc.data().isActive !== true) {
    throw new HttpsError("permission-denied", "حسابك غير مصرح له بتنفيذ هذه العملية.");
  }

  const callerRole = callerDoc.data().role;
  const callerAcademyId = callerDoc.data().academyId;
  if (callerRole !== "admin" && callerRole !== "superAdmin") {
    throw new HttpsError("permission-denied", "ليس لديك صلاحية لإعلان العطلات.");
  }

  const data = request.data || {};
  const academyId = callerRole === "admin" ? callerAcademyId : (data.academyId || callerAcademyId);
  const groupId = typeof data.groupId === "string" ? data.groupId.trim() : "";
  const dateString = typeof data.dateString === "string" ? data.dateString.trim() : "";
  const reason = typeof data.reason === "string" ? data.reason.trim() : "عطلة رسمية";

  if (!academyId || !dateString || !/^\d{4}-\d{2}-\d{2}$/.test(dateString)) {
    throw new HttpsError("invalid-argument", "يرجى تحديد الأكاديمية والتاريخ بصيغة YYYY-MM-DD.");
  }
  if (callerRole === "admin") {
    await assertOperationalAcademy(getFirestore(), academyId);
  }

  const db = getFirestore();
  const exceptionsCol = db.collection("academies").doc(academyId).collection("ScheduleExceptions");
  const exceptionDocRef = exceptionsCol.doc();

  // Save the holiday exception record
  await exceptionDocRef.set({
    exceptionId: exceptionDocRef.id,
    academyId: academyId,
    groupId: groupId || "all",
    dateString: dateString,
    type: "holiday",
    reason: reason,
    createdBy: callerUid,
    createdAt: FieldValue.serverTimestamp(),
  });

  // Update existing scheduled lessons on that date that do NOT have attendance recorded
  let lessonsQuery = db
    .collection("academies")
    .doc(academyId)
    .collection("Lessons")
    .where("dateString", "==", dateString)
    .where("status", "==", "scheduled")
    .where("isAttendanceRecorded", "==", false);

  if (groupId && groupId !== "all") {
    lessonsQuery = lessonsQuery.where("groupId", "==", groupId);
  }

  const lessonsSnap = await lessonsQuery.get();
  if (!lessonsSnap.empty) {
    const batch = db.batch();
    for (const doc of lessonsSnap.docs) {
      batch.update(doc.ref, {
        status: "holiday",
        cancellationReason: reason,
        holidayId: exceptionDocRef.id,
        updatedAt: FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  return { success: true, exceptionId: exceptionDocRef.id, updatedLessons: lessonsSnap.size };
});

/**
 * Callable Function: updateLessonStatus
 * Allows an authorized administrator to change the status of any lesson
 * (scheduled, inProgress, completed, cancelled, holiday) while enforcing business rules:
 * - Preserving attendance history if attendance was already recorded.
 * - Requiring reasons for cancellation / holiday.
 * - Marking isManuallyOverridden: true to prevent automatic job overwrite.
 * - Creating schedule exceptions on cancellation or holiday.
 * - Tracking statusModifiedBy and statusModifiedAt.
 */
exports.updateLessonStatus = onCall({ cors: true }, async (request) => {
  if (!request.auth || !request.auth.uid) {
    throw new HttpsError("unauthenticated", "يجب تسجيل الدخول لتنفيذ هذه العملية.");
  }

  const callerUid = request.auth.uid;
  const callerDoc = await getFirestore().collection("users").doc(callerUid).get();
  if (!callerDoc.exists || callerDoc.data().isActive !== true) {
    throw new HttpsError("permission-denied", "حسابك غير مصرح له بتنفيذ هذه العملية.");
  }

  const callerRole = callerDoc.data().role;
  const callerAcademyId = callerDoc.data().academyId;
  if (callerRole !== "admin" && callerRole !== "superAdmin") {
    throw new HttpsError("permission-denied", "ليس لديك صلاحية لتعديل حالة الدروس.");
  }

  const data = request.data || {};
  const academyId = callerRole === "admin" ? callerAcademyId : (data.academyId || callerAcademyId);
  const lessonId = typeof data.lessonId === "string" ? data.lessonId.trim() : "";
  const newStatus = typeof data.newStatus === "string" ? data.newStatus.trim() : "";
  const reason = typeof data.reason === "string" ? data.reason.trim() : "";

  const validStatuses = ["scheduled", "inProgress", "completed", "cancelled", "holiday"];
  if (!validStatuses.includes(newStatus)) {
    throw new HttpsError("invalid-argument", "الحالة المحددة غير صالحة.");
  }

  if ((newStatus === "cancelled" || newStatus === "holiday") && !reason) {
    throw new HttpsError("invalid-argument", "سبب الإلغاء أو العطلة مطلوب.");
  }

  if (!academyId || !lessonId) {
    throw new HttpsError("invalid-argument", "معرف الأكاديمية والدرس مطلوبان.");
  }
  if (callerRole === "admin") {
    await assertOperationalAcademy(getFirestore(), academyId);
  }

  const db = getFirestore();
  const lessonRef = db
    .collection("academies")
    .doc(academyId)
    .collection("Lessons")
    .doc(lessonId);

  const lessonSnap = await lessonRef.get();
  if (!lessonSnap.exists) {
    throw new HttpsError("not-found", "الدرس غير موجود.");
  }

  const lessonData = lessonSnap.data() || {};
  const oldStatus = lessonData.status;
  const batch = db.batch();

  const updates = {
    status: newStatus,
    isManuallyOverridden: true,
    statusModifiedBy: callerUid,
    statusModifiedAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  };

  if (newStatus === "cancelled") {
    updates.cancellationReason = reason || "تم الإلغاء بواسطة الإدارة";
    updates.cancelledBy = callerUid;
    updates.cancelledAt = FieldValue.serverTimestamp();

    const exceptionRef = db
      .collection("academies")
      .doc(academyId)
      .collection("ScheduleExceptions")
      .doc();
    batch.set(exceptionRef, {
      exceptionId: exceptionRef.id,
      academyId: academyId,
      groupId: lessonData.groupId || "",
      dateString: lessonData.dateString || "",
      type: "cancellation",
      reason: reason || "تم الإلغاء بواسطة الإدارة",
      createdBy: callerUid,
      createdAt: FieldValue.serverTimestamp(),
    });
  } else if (newStatus === "holiday") {
    updates.cancellationReason = reason || "عطلة رسمية";
    updates.cancelledBy = callerUid;
    updates.cancelledAt = FieldValue.serverTimestamp();

    const exceptionRef = db
      .collection("academies")
      .doc(academyId)
      .collection("ScheduleExceptions")
      .doc();
    batch.set(exceptionRef, {
      exceptionId: exceptionRef.id,
      academyId: academyId,
      groupId: lessonData.groupId || "",
      dateString: lessonData.dateString || "",
      type: "holiday",
      reason: reason || "عطلة رسمية",
      createdBy: callerUid,
      createdAt: FieldValue.serverTimestamp(),
    });
  } else {
    // Reopening / setting to scheduled, inProgress, or completed
    if (oldStatus === "cancelled" || oldStatus === "holiday") {
      updates.cancellationReason = null;
      updates.cancelledBy = null;
      updates.cancelledAt = null;
      updates.holidayId = null;
    }
    if (
      (oldStatus === "cancelled" || oldStatus === "completed" || oldStatus === "holiday") &&
      (newStatus === "scheduled" || newStatus === "inProgress")
    ) {
      const existingNotes = lessonData.notes || "";
      const auditNote = `[إعادة فتح الدرس بتاريخ ${new Date().toISOString()}]`;
      updates.notes = existingNotes ? `${existingNotes}\n${auditNote}` : auditNote;
    }
  }

  batch.update(lessonRef, updates);
  await batch.commit();

  return { success: true, lessonId: lessonId, oldStatus: oldStatus, newStatus: newStatus };
});


/**
 * Callable Cloud Function: sendAcademyNotification
 * Only an active Super Admin may create a notification for an academy.
 * The client never writes notification documents directly.
 */
exports.sendAcademyNotification = onCall({ cors: true }, async (request) => {
  if (!request.auth || !request.auth.uid) {
    throw new HttpsError("unauthenticated", "يجب تسجيل الدخول لتنفيذ هذه العملية.");
  }

  const callerUid = request.auth.uid;
  const callerDoc = await getFirestore().collection("users").doc(callerUid).get();
  if (!callerDoc.exists) {
    throw new HttpsError("permission-denied", "ملف المستخدم الخاص بك غير موجود.");
  }
  const callerData = callerDoc.data() || {};
  requireSuperAdminCaller(callerData);

  const data = request.data || {};
  const academyId = typeof data.academyId === "string" ? data.academyId.trim() : "";
  const title = cleanNotificationText(data.title, 120);
  const message = cleanNotificationText(data.message, 800);
  const type = typeof data.type === "string" ? data.type.trim() : "";
  const actionType = cleanNotificationText(data.actionType, 80);
  const actionTarget = cleanNotificationText(data.actionTarget, 300);

  if (!academyId || !title || !message) {
    throw new HttpsError(
      "invalid-argument",
      "يرجى تحديد الأكاديمية وإدخال عنوان ونص الإشعار."
    );
  }
  if (!MANUAL_NOTIFICATION_TYPES.has(type)) {
    throw new HttpsError("invalid-argument", "نوع الإشعار غير صالح.");
  }

  let relatedSubscriptionEnd = null;
  if (data.relatedSubscriptionEnd) {
    const parsedEnd = asDate(data.relatedSubscriptionEnd);
    if (!parsedEnd) {
      throw new HttpsError("invalid-argument", "تاريخ نهاية الاشتراك غير صالح.");
    }
    relatedSubscriptionEnd = Timestamp.fromDate(parsedEnd);
  }

  const academySnap = await admin
    .firestore()
    .collection("academies")
    .doc(academyId)
    .get();
  if (!academySnap.exists) {
    throw new HttpsError("not-found", "الأكاديمية المحددة غير موجودة.");
  }

  const ref = admin
    .firestore()
    .collection("academies")
    .doc(academyId)
    .collection("notifications")
    .doc();

  await ref.set({
    academyId: academyId,
    title: title,
    message: message,
    type: type,
    isRead: false,
    createdAt: FieldValue.serverTimestamp(),
    readAt: null,
    relatedSubscriptionEnd: relatedSubscriptionEnd,
    actionType: actionType || null,
    actionTarget: actionTarget || null,
    senderId: callerUid,
    senderName: (callerData.name || "إدارة دَفْتَر").toString(),
    senderRole: "superAdmin",
    milestoneDays: null,
  });

  return { success: true, notificationId: ref.id };
});

/**
 * Callable Cloud Function: deleteAcademyNotification
 * Super Admin-only deletion of any academy notification.
 */
exports.deleteAcademyNotification = onCall({ cors: true }, async (request) => {
  if (!request.auth || !request.auth.uid) {
    throw new HttpsError("unauthenticated", "يجب تسجيل الدخول لتنفيذ هذه العملية.");
  }

  const callerUid = request.auth.uid;
  const callerDoc = await getFirestore().collection("users").doc(callerUid).get();
  if (!callerDoc.exists) {
    throw new HttpsError("permission-denied", "ملف المستخدم الخاص بك غير موجود.");
  }
  requireSuperAdminCaller(callerDoc.data() || {});

  const data = request.data || {};
  const academyId = typeof data.academyId === "string" ? data.academyId.trim() : "";
  const notificationId =
    typeof data.notificationId === "string" ? data.notificationId.trim() : "";

  if (!academyId || !notificationId) {
    throw new HttpsError("invalid-argument", "معرف الأكاديمية والإشعار مطلوبان.");
  }

  await admin
    .firestore()
    .collection("academies")
    .doc(academyId)
    .collection("notifications")
    .doc(notificationId)
    .delete();

  return { success: true };
});

/**
 * Callable Cloud Function: sendRenewalReminder
 * Super Admin-only manual renewal reminder. The subscription end date always
 * comes from the academy document, never from the client.
 */
exports.sendRenewalReminder = onCall({ cors: true }, async (request) => {
  if (!request.auth || !request.auth.uid) {
    throw new HttpsError("unauthenticated", "يجب تسجيل الدخول لتنفيذ هذه العملية.");
  }

  const callerUid = request.auth.uid;
  const callerDoc = await getFirestore().collection("users").doc(callerUid).get();
  if (!callerDoc.exists) {
    throw new HttpsError("permission-denied", "ملف المستخدم الخاص بك غير موجود.");
  }
  const callerData = callerDoc.data() || {};
  requireSuperAdminCaller(callerData);

  const data = request.data || {};
  const academyId = typeof data.academyId === "string" ? data.academyId.trim() : "";
  if (!academyId) {
    throw new HttpsError("invalid-argument", "معرف الأكاديمية مطلوب.");
  }

  const academyRef = getFirestore().collection("academies").doc(academyId);
  const academySnap = await academyRef.get();
  if (!academySnap.exists) {
    throw new HttpsError("not-found", "الأكاديمية المحددة غير موجودة.");
  }
  const academyData = academySnap.data() || {};
  const end = asDate(academyData.subscriptionEnd || academyData.end);
  if (!end) {
    throw new HttpsError(
      "failed-precondition",
      "لا يوجد تاريخ انتهاء اشتراك محفوظ لهذه الأكاديمية."
    );
  }

  const days = cairoCalendarDaysUntil(end, new Date());
  const copy = reminderCopy(academyData.name || "", end, days);
  const ref = academyRef.collection("notifications").doc();

  await ref.set({
    academyId: academyId,
    title: copy.title,
    message: copy.message,
    type: "subscription_reminder",
    isRead: false,
    createdAt: FieldValue.serverTimestamp(),
    readAt: null,
    relatedSubscriptionEnd: Timestamp.fromDate(end),
    actionType: "subscription",
    actionTarget: null,
    senderId: callerUid,
    senderName: (callerData.name || "إدارة دَفْتَر").toString(),
    senderRole: "superAdmin",
    milestoneDays: days < 0 ? -1 : days,
  });

  return { success: true, notificationId: ref.id, daysRemaining: days };
});

/**
 * Scheduled Cloud Function: subscriptionReminderNotifications
 * Runs daily at 09:00 Cairo time. Creates at most one notification per
 * academy + subscription end + milestone (7, 3, 1, 0 days, then expired).
 * Deterministic document ids make retries and duplicate runs harmless.
 */
exports.subscriptionReminderNotifications = onSchedule(
  {
    schedule: "0 9 * * *",
    timeZone: "Africa/Cairo",
  },
  async () => {
    const db = getFirestore();
    const now = new Date();
    const academiesSnap = await db.collection("academies").get();

    let created = 0;
    let skipped = 0;
    let failed = 0;

    for (const academyDoc of academiesSnap.docs) {
      const academy = academyDoc.data() || {};
      const end = asDate(academy.subscriptionEnd || academy.end);
      if (!end) {
        skipped += 1;
        continue;
      }

      const days = cairoCalendarDaysUntil(end, now);
      let milestone = null;
      if (days === 7 || days === 3 || days === 1 || days === 0) {
        milestone = days;
      } else if (days < 0) {
        milestone = -1;
      }

      if (milestone === null || !REMINDER_MILESTONES.has(milestone)) {
        skipped += 1;
        continue;
      }

      const notificationId = `reminder_${end.getTime()}_${milestone}`;
      const copy = reminderCopy(academy.name || "", end, days);
      const ref = db
        .collection("academies")
        .doc(academyDoc.id)
        .collection("notifications")
        .doc(notificationId);

      try {
        await ref.create({
          academyId: academyDoc.id,
          title: copy.title,
          message: copy.message,
          type: "subscription_reminder",
          isRead: false,
          createdAt: FieldValue.serverTimestamp(),
          readAt: null,
          relatedSubscriptionEnd: Timestamp.fromDate(end),
          actionType: "subscription",
          actionTarget: null,
          senderId: "system",
          senderName: "نظام دَفْتَر",
          senderRole: "system",
          milestoneDays: milestone,
        });
        created += 1;
      } catch (error) {
        const alreadyExists =
          error.code === 6 ||
          error.code === "already-exists" ||
          String(error.message || "").includes("ALREADY_EXISTS");
        if (alreadyExists) {
          skipped += 1;
        } else {
          failed += 1;
          console.error(
            `[subscriptionReminderNotifications] Failed for academy ${academyDoc.id}:`,
            error
          );
        }
      }
    }

    console.log(
      `[subscriptionReminderNotifications] created=${created} skipped=${skipped} failed=${failed}`
    );
    return { created, skipped, failed };
  }
);
