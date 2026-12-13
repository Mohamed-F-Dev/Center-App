Academy Admin Dashboard — Existing UI Specification
This document describes the interface currently implemented in this project. It is an implementation inventory, not a redesign or a list of desired future features. Where the current UI is narrower than the broader build brief, the omission is called out rather than filled with invented behavior.

1. Project and UI Overview
Product: “مدار الأكاديميات” / “Madar Academies”, a mock super-admin workspace for managing multiple academies.
Application: React + TypeScript + Vite, using Wouter for path navigation, React state for prototype data, Lucide React icons, inline SVG/CSS for charts, and Tailwind/shadcn scaffold components for the fallback screens.
Runtime data: Local in-memory React state initialized from mock records. There are no API calls, database reads/writes, authentication, or browser-storage persistence in the dashboard. A refresh restores the seed data and settings.
Default language/layout: Arabic UI, with direction: rtl on .app; a few contact/English inputs explicitly use dir="ltr".
Document metadata: The HTML document still declares lang="en" and its generic description says “built on Replit. Update this description to reflect the app.” The actual page title is “Academy Admin Dashboard”.
Identity shown in the shell: Miriam Abdullah (مريم عبدالله), role text مديرة النظام. The UI does not display the literal label “Super Admin”.
Primary source files: artifacts/academy-admin/src/App.tsx, src/index.css, index.html, src/components/error-boundary.tsx, and src/pages/not-found.tsx.
2. Route Inventory
Route	Arabic page title	Purpose	Main content
/	نظرة عامة	View platform-wide mock metrics and attention items.	Statistics, academy growth chart, status donut, plan bars, recent registrations, attention list, activity strip, quick actions.
/academies	الأكاديميات	Find and locally manage academies.	Search/filter/sort/column controls, academy table, pagination, create/edit/detail dialogs.
/subscriptions	الاشتراكات والمدفوعات	Track subscription state and payment history.	Status tabs, search, plan filter, table, pagination, create/detail/status dialogs.
/plans	الخطط والأسعار	Manage package definitions and assignments.	Plan summary stats, plan table, create/edit/detail/delete dialogs, row action menu.
/settings	إعدادات المنصة	Edit platform identity and default settings in local state.	Branding/support form, default settings form, maintenance toggle, save/reset.
Other path	404 Page Not Found	Fallback for unknown paths.	English scaffold 404 card.
Navigation is handled by Wouter inside the artifact base path. The sidebar links above are the only application routes. There are no separate academy or subscription URL routes; their detail screens are modal overlays.

3. Design System
3.1 Color values
The app uses both explicit HEX colors in index.css/App.tsx and HSL theme variables. HEX values below are exact literals unless marked as an HSL-to-HEX conversion.

Role	Value	Source/notes
Main page background	#F5FAF9	Explicit body background.
Main text	#153B49	Explicit body text and heading color.
Sidebar	#07545B	Explicit sidebar background; also toast background.
Primary action	#087F78	Explicit primary button, active tabs, icons, ring accents.
Secondary teal	#16A6A0	Explicit chart bars/status accents.
Brand accent	#55DED3	Sidebar logo mark and active-nav inset indicator.
White surface	#FFFFFF / #fff	Cards, tables, controls, menus.
Card/panel border	#e2edeb	Explicit panel/stat-card border.
General pale border	#e2efed, #e3eeec, #edf3f2	Used for separators and table rows.
Pale jade surface	#e6f6f3, #e8f6f3, #eff8f6	Icon wells, hover, and quick-action surface.
Muted body text	#718b8b, #819795, #849694, #91a4a2	Used for subtitles, labels, and metadata.
Success badge	Background #e5f6ef; text #25805b	Active/paid.
Pending/trial badge	Background #fff4dc; text #a86a12	Review/trial.
Suspended/late/failed badge	Background #ffebe8; text #b24e45	Suspended/late/failed.
Expired/cancelled badge	Background #edf0f2; text #647679	Expired/cancelled.
Near/featured badge	Background #e9f4fb; text #347398	Near-expiry and featured marker.
Draft badge	Background #edf0f2; text #718184	Draft.
Attention icon	Background #fff4e5; foreground #b77a24	Attention items.
Danger button	Background #fff7f5; border #f1d3cf; text #b44e48	Destructive action.
Theme tokens in :root are stored as HSL. Their approximate standard HEX conversions are:

Token	HSL in CSS	Approx. HEX
--background	160 38% 97%	#F4FAF8
--foreground	195 55% 19%	#163E4B
--primary	177 88% 26%	#087D77
--secondary	177 75% 37%	#18A59E
--muted	165 27% 93%	#E8F2F0
--muted-foreground	194 18% 47%	#62838D
--accent	174 68% 89%	#D0F6F2
--accent-foreground	185 82% 18%	#084D54
--destructive	2 70% 53%	#DB3933
--border / --input	165 22% 87%	#D7E5E1
--chart-1	177 88% 26%	#087D77
--chart-2	174 68% 62%	#5CE0D3
--chart-3	200 57% 40%	#2C79A0
--chart-4	41 82% 58%	#ECB43C
--chart-5	9 68% 62%	#E0705C
The explicit body and component HEX colors are the visible light-theme source of truth; some differ slightly from the semantic HSL tokens. A .dark token palette exists in CSS, but there is no dark-mode toggle and the dashboard does not activate it.

3.2 Typography
index.css imports IBM Plex Sans Arabic (weights 400, 500, 600, 700) and Manrope (400, 500, 600, 700, 800).
The app font token is 'IBM Plex Sans Arabic', 'Manrope', sans-serif; the mono token is 'Manrope', monospace.
index.html also imports Inter, but the application body uses the CSS app-font token above.
Common observed sizes: page heading 25px (21px on mobile), stat value 27px (24px on mobile), panel heading 16px, modal title 18px, body/control text usually 11–14px, table headers 10px, table cells 12px.
Most line heights are browser defaults; no general typography line-height scale is declared. A few descriptive/detail elements set local line-height.
3.3 Layout, spacing, borders, and controls
Element	Implemented values
App shell	min-height: 100dvh, flex row, RTL.
Sidebar	250px wide desktop; sticky at top, full viewport height, #07545B, padding 22px 15px. At ≤1050px it is 220px; at ≤760px it becomes a fixed 265px drawer.
Brand mark	38×38px, 12px radius; icon in #55DED3 square.
Topbar	76px high desktop, 64px mobile; sticky, translucent pale surface, bottom border, backdrop blur.
Main content	Max width 1480px; default padding 30px 34px 50px; ≤1050px 24px 22px; ≤760px 21px 14px 35px.
Stats card	White surface, border #e2edeb, 15px radius, 0 2px 8px #174e4410 shadow, 18px padding, min-height 128px.
Panel	White surface, same border/shadow, 15px radius, 20px padding, 16px bottom margin.
Buttons	10px radius, 9px × 14px padding, 13px/600; primary teal, ghost, and danger variants; hover lifts 1px and may change border/background.
Form controls	9px radius, 10px × 11px padding, 12px text; focus border #69b7ae and 0 0 0 3px #087f7815 shadow.
Tables	Right aligned, collapse borders, min-width 700px (some detail tables set 480/500/850px); horizontally scrollable wrapper; header 10px with pale background; cells 12px with 12px padding.
Status pills	Rounded 30px, 5px × 9px padding, 10px/700 text.
Modal	Default width max 760px; max-height min(90dvh, 900px); 18px radius. “Wide” variant max 1000px.
Forms	Two columns by default, one column at ≤760px. Full-width fields span both columns.
Detail grids	Three columns by default; two columns at ≤760px and remain two columns at ≤420px.
Checkbox grid	Three columns desktop, two columns ≤760px, one column ≤420px.
Toast	Fixed bottom-left, 24px inset; dark teal surface; clears after 3 seconds.
Pagination	Footer with visible result range and previous/next buttons; buttons are disabled at the respective page bounds.
No separate design-token spacing scale is declared. Spacing values are direct CSS values such as 4px, 5px, 6px, 8px, 9px, 10px, 11px, 12px, 13px, 14px, 15px, 16px, 17px, 18px, 20px, 22px, 23px, 24px, 26px, 30px, 34px, 35px, 50px.

3.4 RTL, breakpoints, and responsive behavior
RTL is set on .app; the sidebar appears on the right, tables and field labels align right, and navigation links use right-side active indication.
Email fields and some English-name fields set dir="ltr"; the phone fields also set dir="ltr".
≤1050px: sidebar narrows to 220px, stats grid becomes two columns, content/topbar horizontal padding decreases.
≤760px: sidebar becomes an off-canvas right drawer; hamburger button appears; scrim appears behind open drawer; topbar becomes 64px; content padding tightens; dashboard grids become one column; detail/form/check grids compact.
≤420px: stats stay two columns, title/action spacing tightens, detail grid remains two columns, plan feature grid becomes one column.
Tables preserve their minimum width and scroll horizontally rather than collapsing every column.
Unknown-route and error-boundary scaffold screens are English and use their own gray/black styling; they are not RTL-styled dashboard pages.
3.5 Icon and motion conventions
Icons use lucide-react, usually 14–18px; examples include LayoutDashboard, Building2, CreditCard, Wallet, Settings, Bell, Search, Eye, Pencil, MoreHorizontal, Download, Upload, Check, X, and status-specific icons.
The logo mark uses GraduationCap; academy table/detail placeholders use the academy’s first character when no uploaded logo is rendered.
Transitions are generally 0.18s; the mobile drawer uses 0.25s; modal/toast entrance uses the appear keyframe (fade-in plus 5px upward movement).
Buttons, nav links, and menu items have hover states. Inputs have custom focus treatment. No global keyboard/focus-trap or modal Escape-key behavior is implemented in the custom modal.
4. Shared Shell and Components
4.1 Sidebar and header
Brand area: logo upload preview if settings.logo is present, otherwise a graduation-cap mark; Arabic and English platform names.
Sidebar navigation, in order: نظرة عامة → /, الأكاديميات → /academies, الاشتراكات → /subscriptions, الخطط والأسعار → /plans, الإعدادات → /settings.
Active link receives translucent white background and a 3px #55DED3 inset at the RTL edge.
Bottom section includes مركز المساعدة, operator identity, role, and a more-actions button. Help triggers a toast naming the current support email; it does not open a separate support page.
Header shows الرئيسية, current page title, notifications, account menu, and the mobile-menu button at small widths.
Notifications dropdown contains three static items: academy awaiting review, subscription nearing expiry, and payment received. Its last action navigates to /academies and sets the review filter.
Account menu contains identity, إعدادات المنصة, and تسجيل الخروج. Sign-out only shows the toast تم تسجيل الخروج (واجهة تجريبية); no authentication session is changed.
4.2 Reusable components
Component	Behavior
PageHeader	Arabic title, subtitle, optional right-side action.
Stat	Title, icon, value, subtitle; used on dashboard and plans.
Pager	Fixed page size of eight, result count/range, previous/next controls.
Field	Label wrapper around the supplied control.
Empty	Search icon, title, helper text; used for no-result/no-payment/clear-attention states.
ModalRouter	Custom overlay for academy, plan, subscription, and reset-settings flows. Clicking the backdrop or close button closes it. Dialog receives role="dialog" and aria-modal="true".
Toast	Plain fixed-position success/feedback message; notify() replaces current text and clears it after 3000ms.
Error boundary	Generic “Something went wrong” screen with “Try again”; in development it also shows the error message.
Not found	English “404 Page Not Found” card with “Did you forget to add the page to the router?”
There is no app-level loading skeleton or API error state because all dashboard data is synchronous mock state.

5. Data Models, Defaults, and Relationships
5.1 Type models
Model	Properties
Academy	id, code, name, owner, email, phone, city, students, teachers, groups, planId, start, end, status, registered, optional logo.
Plan	id, Arabic name, English en, description, prices (monthly, quarterly, semiannual, annual), currency, trial, students, teachers, groups, admins, storage, storageUnit (MB/GB), features[], extras[], visibility (عام/مخفي), status, order, featured, notes.
Sub	id, academyId, planId, owner, start, end, amount, currency, status, period, payments[].
Payment entry	date, amount, status, method, ref.
EventItem	title, date, detail.
SettingsData	nameAr, nameEn, logo, email, phone, currency, trial, grace, warning, language, dateFormat, maintenance.
Exact status unions:

Academy: نشطة, قيد المراجعة, معلّقة, منتهية.
Plan: نشطة, مسودة, مؤرشفة.
Subscription: نشطة, قيد التجربة, متأخرة, منتهية, ملغاة.
Payment data uses strings; seed values include مدفوعة and متأخرة.
5.2 Initial plans
All four plans use ج.م; IDs are PLN-001 through PLN-004.

| ID / Arabic (English) | Description | Monthly / quarterly / semiannual / annual | Trial | Limits: students / teachers / groups / admins | Storage | Visibility / status / order / featured | Included features | Extras / notes | |---|---|---|---:|---|---|---|---|---|---| | PLN-001 — البداية (Launch) | للأكاديميات الناشئة التي تبدأ رحلتها الرقمية. | 590 / 1,590 / 2,990 / 5,490 | 14 days | 250 / 20 / 15 / 2 | 5 GB | عام / نشطة / 1 / no | تقارير الأداء، تصدير PDF، إدارة الحضور، الواجبات والاختبارات | دعم عبر البريد الإلكتروني / خطة مناسبة للانطلاق. | | PLN-002 — النمو (Growth) | إدارة مرنة للفرق الأكاديمية المتنامية. | 1,190 / 3,190 / 5,990 / 10,990 | 14 days | 900 / 65 / 50 / 5 | 25 GB | عام / نشطة / 2 / yes | تقارير الأداء، تصدير PDF، تصدير Excel، إدارة الحضور، الواجبات والاختبارات، رسائل أولياء الأمور | دعم أولوية، تقويم أكاديمي / الخيار الأكثر طلباً. | | PLN-003 — التميز (Scale) | منظومة متقدمة للأكاديميات الكبيرة متعددة البرامج. | 2,290 / 6,190 / 11,990 / 21,990 | 21 days | 3,000 / 200 / 180 / 15 | 100 GB | عام / نشطة / 3 / no | تقارير الأداء، تصدير PDF، تصدير Excel، تحليلات متقدمة، إدارة الحضور، الواجبات والاختبارات، رسائل أولياء الأمور، تعدد الفروع | مدير نجاح مخصص، تكاملات مخصصة / تشمل إعداداً مخصصاً. | | PLN-004 — مؤسسي (Enterprise) | خطة مخصصة لمجموعات الأكاديميات. | 4,990 / 13,490 / 25,990 / 48,990 | 0 days | 10,000 / 800 / 600 / 50 | 500 GB | مخفي / نشطة / 4 / no | تقارير الأداء، تصدير PDF، تصدير Excel، تحليلات متقدمة، إدارة الحضور، الواجبات والاختبارات، رسائل أولياء الأمور، تعدد الفروع | مدير حساب مخصص، اتفاقية مستوى خدمة / للتواصل مع فريق المبيعات. |

5.3 Initial academy records and plan assignment
Twenty academy records are generated from the seed list. IDs use AC- plus a four-digit sequence beginning at 2401; codes use ACA- plus a zero-padded number beginning at 0731, increasing by seven. admin1@academy1.edu.eg…admin20@academy20.edu.eg, generated Egyptian mobile strings, student/teacher/group counts, and dates are created by index-based arrays/functions.

ID	Academy	City	Owner	Initial status	Plan
AC-2401	أكاديمية أفق المعرفة	القاهرة	محمود الشاذلي	نشطة	PLN-002 النمو
AC-2402	مركز روافد للتعلّم	الجيزة	سارة منصور	نشطة	PLN-001 البداية
AC-2403	أكاديمية خطوة	الإسكندرية	كريم عادل	قيد المراجعة	PLN-001 البداية
AC-2404	مدارس جيل المستقبل	المنصورة	منى السيد	نشطة	PLN-003 التميز
AC-2405	أكاديمية بيان	طنطا	أحمد فوزي	نشطة; seeded near expiry	PLN-002 النمو
AC-2406	مركز نبراس التعليمي	القاهرة	هالة مصطفى	نشطة	PLN-002 النمو
AC-2407	أكاديمية مسار	الزقازيق	عمرو عبدالعزيز	معلّقة	PLN-001 البداية
AC-2408	دار العلوم الحديثة	الإسكندرية	دينا شريف	نشطة	PLN-003 التميز
AC-2409	أكاديمية أجيال	أسيوط	حسام إبراهيم	منتهية	PLN-001 البداية
AC-2410	منصة المعلّم الصغير	القاهرة	نهى سمير	نشطة	PLN-001 البداية
AC-2411	مركز إشراقة	دمياط	طارق حسن	قيد المراجعة	PLN-001 البداية
AC-2412	أكاديمية نقطة انطلاق	الجيزة	ريم خالد	نشطة	PLN-002 النمو
AC-2413	مدارس الريادة	الإسماعيلية	وليد جمال	نشطة	PLN-003 التميز
AC-2414	معهد الفاروق	المنصورة	مي يوسف	منتهية	PLN-001 البداية
AC-2415	أكاديمية مدى	طنطا	ياسر علي	نشطة; seeded near expiry	PLN-002 النمو
AC-2416	مركز فكرة	سوهاج	ندى طه	نشطة	PLN-002 النمو
AC-2417	أكاديمية القمة	القاهرة	خالد محمد	معلّقة	PLN-002 النمو
AC-2418	روضة الحروف	الإسكندرية	إيمان عاطف	نشطة	PLN-002 النمو
AC-2419	أكاديمية النخبة	الفيوم	مروان رضا	قيد المراجعة	PLN-001 البداية
AC-2420	مركز جسر التعلم	بورسعيد	بسمة أشرف	نشطة	PLN-002 النمو
Initial academy status counts: 13 active, 3 review, 2 suspended, 2 expired. “Near expiry” is an end-date condition on two otherwise-active records, not a separate academy status.

5.4 Initial subscriptions, payments, events, and settings
One subscription is generated per seeded academy: SUB-9101…SUB-9120; each refers to an existing academy and that academy’s plan.
Seed subscriptions use annual period, the academy’s start/end dates, plan annual price, and ج.م.
Initial subscription status is derived as follows: suspended academy → ملغاة; expired academy → منتهية; review academy → قيد التجربة; active academy at indices divisible by seven → متأخرة; otherwise نشطة.
Initial subscription status counts: 10 active, 3 trial, 3 late, 2 expired, 2 cancelled.
Each subscription starts with a payment PAY-5100…PAY-5119, amount equal to the plan’s annual price, date equal to subscription start, and method cycling through بطاقة بنكية, تحويل بنكي, فوري. Indices divisible by seven have متأخرة payment state; other first payments are مدفوعة.
Five extra paid card payments (PAY-4100, PAY-4104, PAY-4108, PAY-4112, PAY-4116) are generated for indices 0, 4, 8, 12, 16, dated 180 days before current date. There are 25 initial payment records total.
Three timeline events are generated for each academy: account creation, either admin update or subscription activation depending on index parity, and “last activity” (login/class management). Newly added academies get one “إضافة أكاديمية” event; subscription creation prepends a renewal event.
Default settings: مدار الأكاديميات; Madar Academies; no logo; support@madar.edu.eg; +20 2 2736 1840; currency ج.م; trial 14 days; grace 7 days; warning 14 days; language العربية; date format يوم/شهر/سنة; maintenance false.
6. Page Specifications
6.1 Overview — /
Header: نظرة عامة; subtitle صباح الخير، مريم. إليك نبذة سريعة عن مدار اليوم.; تقرير المنصة button. The button navigates to /academies; it does not generate a report file.

Statistics cards (first row):

Card	Calculation/meaning
إجمالي الأكاديميات	academies.length; initial 20. Subtitle shows a static +١٢٪ مقارنة بالفترة السابقة.
أكاديميات نشطة	Count where academy status is نشطة; initial 13. Subtitle shows count of active academies whose end date is under 15 days away; initially 2.
الطلاب المسجلون	Sum of all academy students; initially 7,023. Subtitle is static +٨٫٤٪ نمو هذا الشهر.
إيرادات التحصيل	Sum of every payment amount with status مدفوعة; initially 225,280, formatted with ج.م. Subtitle is subscription count.
Second row:

Card	Calculation/meaning
الاشتراكات النشطة	Count of subscriptions with نشطة; initial 10.
الاشتراكات المنتهية	Count with منتهية; initial 2.
إجمالي الاشتراكات	subs.length; initial 20. Subtitle shows count of متأخرة subscriptions; initial 3.
Charts and distribution:

نمو الأكاديميات: custom SVG line/area graph, horizontal dashed grid, circles, Arabic date labels, and a legend أكاديميات مسجلة. Period options: آخر ٦ أشهر (default; 6 month bins), آخر ٣٠ يومًا (6 five-day bins), آخر ١٢ شهرًا (12 month bins). Values count seeded/locally-added academy registrations in each period; each displayed point is clamped to at least 0.5 for visibility. The filter changes this chart’s bins/labels; it does not filter the statistic cards.
حالة الأكاديميات: donut built with a CSS conic gradient from current academy status counts. Legend order/colors: active #16a6a0, review #e7ad4c, suspended #dd7768, expired #9caeae; center shows academy total.
توزيع الخطط: horizontal bars for only the first three plan records (plans.slice(0, 3)), counting academies assigned to each. Width has a 10% minimum; the fourth plan is omitted even when it has academies.
Lower sections:

تسجيلات حديثة: newest five academies by registration date; columns الأكاديمية, المدينة, تاريخ التسجيل, الحالة. Clicking a row opens academy details. عرض الكل navigates to academies.
تحتاج إلى انتباهك: academies in review, expired, or active with less than 15 days remaining; shows up to four in seed array order. The button opens academy detail. Empty state: كل شيء على ما يرام.
آخر النشاطات: five cards built from academies.slice(0,5), date is each academy’s registration date and the displayed activity phrase is chosen by row index from a fixed list. It is not populated from the full events timeline or subscription/payment history.
Quick-action strip: أكاديمية جديدة opens the academy form; الاشتراكات navigates to /subscriptions. There is no overview quick action that navigates to plans.
6.2 Academies — /academies
Header: الأكاديميات; subtitle includes current academy count; إضافة أكاديمية opens the create dialog.

Toolbar, in visual order:

Search input; placeholder ابحث بالاسم أو المعرف أو المسؤول...; searches academy name, ID, code, owner, email, city. Phone is not searched.
Status select: الكل, نشطة, قيد المراجعة, معلّقة, منتهية.
Sort select: الأحدث تسجيلًا (default; registration descending), الأقدم تسجيلًا, الاسم (Arabic locale), عدد الطلاب (descending).
الأعمدة menu with checkbox labels المسؤول والتواصل, المدينة, الأعداد, الخطة والتواريخ, تاريخ التسجيل.
تصدير: downloads a client-generated UTF-8 CSV named academies.csv with only الاسم, المعرف, المدينة, المسؤول, الحالة columns.
The column-visibility groups hide table positions through body[data-colN] attributes: owner/contact hides column 2; city column 3; counts column 4; plan/dates columns 5 and 6; registration date column 8. The checkbox menu’s initial checked state is assigned in the rendered menu; the CSS only hides a group after its corresponding body data attribute becomes "0".

Table columns, exact order:

الأكاديمية / المعرف — initial-letter mark, academy name, ID and code.
المسؤول والتواصل — owner, email, phone.
المدينة.
الطلاب / المدرسون / المجموعات.
الخطة.
الاشتراك — start and end dates.
الحالة.
تاريخ التسجيل.
Unlabelled action column — view, edit, quick status toggle.
Pagination is 8 rows per page and displays result range/total. Search and status filter reset academy pagination to page 1. Empty state: لا توجد نتائج مطابقة.

Row actions and status behavior:

View opens تفاصيل الأكاديمية.
Edit opens the prefilled academy form.
More/status button toggles معلّقة to نشطة; any other current status to معلّقة. This action does not ask for confirmation.
Search/sort/filter/table state is in memory and resets on page navigation for search/filter state.
Create/edit Academy form, field order and rules:

#	Label / property	Control	Required/default/options/behavior
1	اسم الأكاديمية / name	Text	Required; blank on create.
2	المعرف الفريد / id	Text	Required; generated as AC- plus the last four timestamp digits on create; read-only on edit.
3	رمز الأكاديمية / code	Text	Required; generated as ACA- plus the last four timestamp digits on create; editable on edit.
4	المدينة / city	Select	Default القاهرة; options: القاهرة، الجيزة، الإسكندرية، المنصورة، طنطا، الزقازيق، أسيوط، دمياط، سوهاج، الإسماعيلية، الفيوم، بورسعيد.
5	اسم المالك / المسؤول / owner	Text	Required; blank on create.
6	البريد الإلكتروني / email	Email input, LTR	Required; blank on create; submit guard checks presence of @.
7	رقم الهاتف / phone	Text, LTR	Optional; blank on create.
8	الخطة / planId	Select	Defaults to first active plan; options include active plans only; option text includes Arabic plan, monthly price, currency.
9	عدد الطلاب / students	Number	Required, min 0; default 0.
10	عدد المدرسين / teachers	Number	Required, min 0; default 0.
11	عدد المجموعات / groups	Number	Required, min 0; default 0.
12	حالة الأكاديمية / status	Select	Default نشطة; options: نشطة، قيد المراجعة، معلّقة، منتهية.
13	بداية الاشتراك / start	Date	Defaults to today.
14	نهاية الاشتراك / end	Date	Defaults to today + 365 days.
15	تاريخ التسجيل / registered	Date	Defaults to today.
16	شعار الأكاديمية / logo	Image file input	Optional; image/*; selected file is shown as a local object-URL preview.
Native required/min attributes apply where specified. Submit guard also rejects a blank name/owner or email without @; there is no custom inline error message. Duplicate academy ID or code is rejected with a toast. No English academy name, description, cover image, postal address, notes, or separate admin account entity is implemented.

Create behavior inserts the academy, creates one linked subscription, and creates one academy event. The new subscription uses the plan’s annual amount/currency and annual period; academy status منتهية maps to expired subscription, معلّقة maps to cancelled, and other academy statuses map to active. Edit updates academy fields and updates linked subscriptions’ academy/plan/owner/dates/amount/currency.

Academy detail dialog:

Header displays first character, name, ID, code, city, status badge, and تعديل.
Tabs: نظرة عامة (shown), الاشتراك والمدفوعات (opens the first linked subscription detail), السجل الزمني (currently only triggers a toast; it does not switch to a separate timeline pane).
Overview detail fields in order: المسؤول, البريد الإلكتروني, رقم الهاتف, المدينة, عدد الطلاب, عدد المدرسين, عدد المجموعات, الخطة الحالية, معرف الخطة, بداية الاشتراك, نهاية الاشتراك, تاريخ التسجيل.
Activity timeline uses events[academy.id].
Actions: تعليق الأكاديمية / إعادة تفعيل toggles current status between active and suspended without confirmation; عرض الاشتراك opens the first linked subscription detail.
Uploaded academy logo is stored on the academy but this detail header still uses the academy’s initial letter.
6.3 Subscriptions — /subscriptions
Header: الاشتراكات والمدفوعات; subtitle متابعة التجديدات وحالة التحصيل لكل أكاديمية.; تسجيل اشتراك opens the create form.

Filters and table:

Status tabs in order: الكل, نشطة, قيد التجربة, متأخرة, منتهية, ملغاة.
Search placeholder: ابحث باسم الأكاديمية أو رقم الاشتراك...; matches academy name, subscription ID, or owner.
Plan select: كل الخطط, then every plan (including non-active plans).
مسح المرشحات resets plan filter, status tab, and search, then shows a toast.
No subscription sorting control is implemented.
Page size: 8.
Table columns, exact order: رقم الاشتراك; الأكاديمية / المسؤول; الخطة; الفترة; القيمة; تاريخ البداية والنهاية; الحالة; آخر دفعة; unlabelled actions.

Row actions: eye opens subscription details; more opens the subscription status dialog. Empty state is لا توجد اشتراكات.

Create subscription dialog (subscription-new), field order:

#	Label / property	Control/default/options
1	الأكاديمية / academyId	Select of all academies; defaults to first academy.
2	الخطة / planId	Select of active plans only; defaults to first active plan.
3	الفترة / period	Select: شهري (monthly), ربع سنوي (quarterly), نصف سنوي (semiannual), سنوي (annual); default annual.
4	القيمة	Read-only display derived from selected plan/cycle; displays selected plan currency or default settings currency.
5	تاريخ البداية / start	Date, defaults today.
6	تاريخ الانتهاء / end	Date, defaults today + 365 days.
Submit requires a selected academy and plan. Amount comes from the selected plan and period; generated ID is SUB- plus the last six timestamp digits; new subscription status is نشطة; payment list starts empty. It updates the academy’s plan/dates/status and adds a renewal event. There is no billing-cycle-based end-date calculation, discount, original/final price, tax, or date-order validation.

Subscription detail dialog:

Header shows academy name, subscription ID, owner, current plan, status badge.
Tabs: تفاصيل الاشتراك (shown); ملف الأكاديمية opens academy detail; النشاط only shows a toast saying activity is linked to the academy profile.
Fields: رقم الاشتراك, الخطة, المسؤول, الفترة, القيمة, الحالة, تاريخ البداية, تاريخ الانتهاء, أيام متبقية.
Payment history table columns: رقم العملية, التاريخ, القيمة, طريقة الدفع, الحالة. Empty payment state: لا توجد دفعات مسجلة.
Timeline shows start and end of current period.
تسجيل دفعة adds a paid payment dated today, with transfer-bank method and generated PAY- reference, then marks subscription and academy active.
تغيير الحالة opens status dialog.
Subscription status dialog: select label الحالة الجديدة; options are active, trial, late, expired, cancelled. حفظ الحالة updates subscription state. Academy state synchronization: expired subscription → expired academy; cancelled → suspended academy; active → active academy; trial/late leave academy state unchanged. No confirmation dialog is used.

There is no separate edit or renew subscription dialog. The status and payment actions are the only subscription mutations beyond creating a subscription.

6.4 Plans — /plans
Header: الخطط والأسعار; subtitle باقات مرنة تناسب مراحل نمو الأكاديميات.; إنشاء خطة.

Summary cards:

الخطط النشطة: number of plans with status نشطة.
الأكاديميات المشتركة: count of academies referencing any current plan; with current data this equals 20.
الخطة الأكثر استخداماً: plan with greatest academy count; current seed leader is النمو with 9 academies.
Plan table, exact order: الخطة / المعرف; السعر الشهري; حد الطلاب; حد المدرسين; التخزين; الظهور; الحالة; الأكاديميات; unlabelled actions. Rows sort by order ascending. The first column includes Arabic/English plan names, ID, and a featured badge when enabled.

Table/menu actions:

Eye → plan detail.
Pencil → edit form.
More menu → نسخ الخطة, إيقاف الخطة/تفعيل الخطة, أرشفة, حذف الخطة.
نسخ الخطة adds a copied plan with generated ID, Arabic suffix “— نسخة”, English suffix “copy”, draft status, and next order value.
Toggle changes active ↔ draft; archived or draft values toggle back to active.
Archive sets status to مؤرشفة.
Delete opens a confirmation dialog. If any academy uses the plan, deletion is prevented and a toast advises archive/deactivate; otherwise the plan is removed.
Header button ترتيب العرض currently only shows a toast and does not provide a reorder interaction.
Create/edit plan form, exact visual order:

#	Label / property	Control/default/options/validation
1	اسم الخطة بالعربية / name	Text; required; blank on create.
2	اسم الخطة بالإنجليزية / en	Text, LTR; required; blank on create.
3	المعرف الفريد / id	Text; required; generated PLN- + last four timestamp digits; read-only on edit.
4	الوصف / description	Text; optional.
5	السعر الشهري / prices.monthly	Number, min 0, required; default 0.
6	السعر الربع سنوي / prices.quarterly	Number, min 0, required; default 0.
7	السعر نصف السنوي / prices.semiannual	Number, min 0, required; default 0.
8	السعر السنوي / prices.annual	Number, min 0, required; default 0.
9	العملة / currency	Select: ج.م, ر.س, د.إ, د.ك; default ج.م.
10	مدة الفترة التجريبية (يوم) / trial	Number, min 0; optional; default 0.
11	الحد الأقصى للطلاب / students	Number, min 0, required; default 100.
12	الحد الأقصى للمدرسين / teachers	Number, min 0, required; default 10.
13	الحد الأقصى للمجموعات / groups	Number, min 0, required; default 10.
14	الحد الأقصى للمشرفين / admins	Number, min 0, required; default 1.
15	مساحة التخزين / storage	Number, min 0, required; default 5.
16	وحدة التخزين / storageUnit	Select MB, GB; default GB.
17	الظهور العام / visibility	Select عام, مخفي; default عام.
18	حالة الخطة / status	Select نشطة, مسودة, مؤرشفة; default مسودة.
19	ترتيب العرض / order	Number, min 1; default 1.
20	ملاحظات داخلية / notes	Text; optional; blank on create.
21	الميزات / features[]	Checkboxes: تقارير الأداء، تصدير PDF، تصدير Excel، تحليلات متقدمة، إدارة الحضور، الواجبات والاختبارات، رسائل أولياء الأمور، تعدد الفروع. Defaults: تقارير الأداء and إدارة الحضور.
22	ميزات إضافية / extras[]	Text entry plus إضافة; Enter also adds; clicking a rendered feature badge removes it.
23	مميزة / موصى بها / featured	Checkbox; default false.
All numeric controls show min values where noted. Price change handler clamps values to ≥0. The submit guard checks nonblank Arabic/English names and nonnegative monthly/annual price; native required/min validation also applies to required controls. No custom field-level validation text is implemented. Plan ID uniqueness is checked before save.

Plan detail dialog: Arabic and English name, ID, display order, status, description; monthly/quarterly/semiannual/annual prices, currency, trial, student/teacher/group/admin limits, storage, visibility, featured, notes; included and extra feature badges; list of assigned academies and statuses. It includes تعديل; each listed academy is not a separate navigation link.

6.5 Settings — /settings
Header: إعدادات المنصة; subtitle إدارة الهوية والإعدادات الافتراضية لمساحة مدار.

Section: هوية المنصة والدعم, field order:

اسم المنصة بالعربية / nameAr — text, default مدار الأكاديميات.
اسم المنصة بالإنجليزية / nameEn — text, LTR, default Madar Academies.
البريد الإلكتروني للدعم / email — email, LTR, default support@madar.edu.eg.
هاتف الدعم / phone — text, LTR, default +20 2 2736 1840.
الشعار / logo — image input (image/*), optional; local preview appears after selection.
Section: الإعدادات الافتراضية, field order:

العملة الافتراضية / currency — select ج.م, ر.س, د.إ, د.ك; default ج.م.
مدة الفترة التجريبية (يوم) / trial — number min 0; default 14.
فترة السماح بعد الانتهاء (يوم) / grace — number min 0; default 7.
تنبيه قرب الانتهاء (يوم) / warning — number min 0; default 14.
لغة المنصة الافتراضية / language — select العربية, English; default العربية.
تنسيق التاريخ / dateFormat — select يوم/شهر/سنة, شهر/يوم/سنة, سنة-شهر-يوم; default يوم/شهر/سنة.
Maintenance: وضع الصيانة toggle; helper text says إيقاف وصول الأكاديميات مؤقتاً (واجهة فقط). It changes local settings draft only and does not block access.

Actions:

حفظ التغييرات: copies draft to settings and shows تم حفظ إعدادات المنصة; no confirmation dialog.
إعادة تعيين: opens a confirmation dialog. Confirm restores all fields to defaultSettings and shows تمت استعادة الإعدادات الافتراضية; cancel closes without changes.
Platform names/logo update the sidebar when saved. Support email is read by the help action. Default currency is used for newly generated academy subscriptions; language/date settings do not currently reconfigure the whole app’s localization or date renderer.
7. Form and Control Reference
Dropdown options
Control	Options
Academy status	نشطة، قيد المراجعة، معلّقة، منتهية
Subscription status	نشطة، قيد التجربة، متأخرة، منتهية، ملغاة
Plan status	نشطة، مسودة، مؤرشفة
Plan visibility	عام، مخفي
Currency	ج.م، ر.س، د.إ، د.ك
Storage unit	MB، GB
Subscription period	شهري، ربع سنوي، نصف سنوي، سنوي
Dashboard chart period	آخر ٦ أشهر، آخر ٣٠ يومًا، آخر ١٢ شهرًا
Academy city	القاهرة، الجيزة، الإسكندرية، المنصورة، طنطا، الزقازيق، أسيوط، دمياط، سوهاج، الإسماعيلية، الفيوم، بورسعيد
Default language	العربية، English
Date format	يوم/شهر/سنة، شهر/يوم/سنة، سنة-شهر-يوم
Plan features	تقارير الأداء، تصدير PDF، تصدير Excel، تحليلات متقدمة، إدارة الحضور، الواجبات والاختبارات، رسائل أولياء الأمور، تعدد الفروع
Modal close/confirmation behavior
All custom modal types have an × close button.
Clicking the overlay background closes the modal; clicking inside does not.
Forms have cancel buttons where present.
Plan deletion and settings reset have explicit confirmation text and confirm/cancel buttons.
Academy status changes, plan activate/deactivate/archive, subscription status changes, and payment registration do not have a separate confirmation dialog.
Modals have no custom Escape-key, focus-trap, or initial-focus handler in ModalRouter.
8. Interaction and Navigation Map
Interactive element	Trigger/result
Sidebar link	Navigates to route, closes drawer, clears search and common filters, resets page to 1, and clears academy column-hide data when leaving academy page.
Mobile menu	Opens right-side drawer; scrim click closes it.
Notification bell	Toggles static notification dropdown.
Notification action	Navigates to academies and sets review filter.
Profile button	Toggles profile dropdown.
Profile settings	Navigates to settings.
Sign out	Shows demo-only toast; no auth state exists.
Help center	Shows toast containing current support email.
Dashboard report action	Navigates to academy page; no report file created.
Dashboard chart period	Recomputes growth chart labels/counts only.
Recent academy row	Opens academy detail modal.
Academy add/edit	Validates and updates in-memory academy/subscription/event state.
Academy status action	Directly toggles active/suspended state and shows toast.
Academy column controls	Show/hide grouped columns using body[data-colN] attributes.
Academy export	Creates browser-side CSV using currently filtered academy rows, with five fields.
Academy/subscription search	Filters matching records in current page list; navigation clears shared search state.
Academy sort/status select	Reorders or filters; resets page to 1.
Table pagination	Moves 8 records per page; previous/next disabled at bounds.
Subscription tabs/plan filter	Filters status or plan; reset action also clears search.
Subscription detail	Shows plan/dates/amount/payment history and academy link.
Subscription create	Creates a local subscription and updates linked academy/event.
Subscription status save	Updates subscription and mapped academy status.
Record payment	Prepends a payment and marks subscription/academy active.
Plan duplicate	Adds a draft copy locally.
Plan status toggle	Switches active/draft locally.
Plan archive	Sets archived state locally.
Plan delete	Confirmation; refuses removal if any academy references the plan.
Plan detail/edit	Shows details/assigned academies; edit saves plan state used by current selectors/displays.
Plan order button	Toast only; no ordering UI is opened.
Settings inputs/toggle	Edit settings draft in component state.
Settings save/reset	Save commits draft; reset opens confirmation and restores defaults.
File upload	Creates a local object URL and preview; no upload service or persistent file storage.
Toast	Appears bottom-left and auto-clears after three seconds.
9. Calculated Values and State Propagation
Dashboard totals and charts read the same academies, subs, plans, and settings state used by management pages.
Academy status donut uses current academy status totals.
Plan bars use academy planId relationships and only show the first three plan records.
Revenue is the sum of all current payment records where status === 'مدفوعة'; initial result is 225,280. It is not a subscription-price forecast.
Student total is the sum of every academy’s students; initial result 7,023.
Near-expiry count/attention filter uses a hard-coded 15-day threshold rather than settings.warning.
Settings grace period/trial values are not used to automatically create trials, suspend accounts, or calculate expiry.
events are stateful per academy for create/subscription-create and are displayed in academy detail; the overview’s آخر النشاطات is a separate simplified list.
Plan edits are reflected in plan selectors and plan name displays through planId lookups. Existing subscription amount is stored separately; saving a plan does not recalculate all existing subscription amounts.
Academy edit updates the related subscription’s academy ID, plan, owner, dates, amount based on the subscription period, and currency.
Subscription creation updates the academy’s plan, dates, and status to active.
Payment registration updates subscription/payment state and academy status.
All these updates exist only until page refresh.
10. Implemented States and Limitations
Implemented
Empty search-result state for academies and subscriptions.
Empty payment-history state.
Empty “needs attention” state.
Confirmation dialogs for plan deletion and settings reset.
Success/feedback toast for most mutations.
Generic React error-boundary fallback and an English unknown-route 404.
Responsive mobile navigation drawer and horizontally scrollable tables.
Not implemented or intentionally simplified in the current UI
No server persistence, API integration, database, authentication, or cross-session data.
No academy English name, Arabic/English description, cover image, full address, administrative notes, or separate academy-admin user record.
Academy logo upload is preview-only and the row/detail avatar uses the first letter rather than the selected logo.
No subscription edit/renew workflow, discounts, tax, original/final price comparison, custom payment method form, or subscription sorting.
No academy approval confirmation dialog; status transitions are direct.
No standalone academy activity route; some detail tabs show a toast instead of changing panes.
Overview has no separate recent-subscription activity list; its activity cards are static labels attached to a slice of academy records.
The report button routes to academies, and the plan-order control only shows a toast.
Plan usage data is not compared against academy counts; plan limits do not block academy edits.
Settings language/date options do not switch the whole UI locale/date format. Maintenance is a visual setting only.
Notification entries are static; they are not derived from current subscription/payment state.
No loading skeletons or API error/retry flows are present for the dashboard’s mock data.
Revenue always appends ج.م even if newly-created plan/payment data uses another currency; mixed-currency amounts are not normalized.
Academy timeline tab and subscription activity tab do not render a separate activity panel.
The document language is English (<html lang="en">) although the main dashboard content is Arabic.
Initial records intentionally use mock emails/phone values and generated dates; they are not verified customer data.
11. Completeness Checklist
 Main shell, RTL behavior, sidebar, header, profile menu, notifications, mobile drawer.
 All implemented routes and fallback behavior.
 Academy list columns, search/filter/sort/pagination/column controls/export.
 Academy create/edit form fields, defaults, options, and validation.
 Academy detail fields, status actions, subscription link, activity timeline.
 Subscription list columns, tabs/search/plan filter/pagination.
 Subscription create, detail, payment, and status flows.
 Plan table, create/edit fields, feature controls, duplicate/status/archive/delete/detail behavior.
 Settings fields, local upload preview, save/reset/maintenance behavior.
 Dashboard statistics, charts, filters, attention, registrations, activity, quick actions.
 Mock models, seed plan/academy records, ID schemes, relationships, payment and event structure.
 Design values, dimensions, controls, status colors, responsive breakpoints, typography, and RTL specifics.
 Gaps and behaviors that appear static, incomplete, or different from a broader product brief are explicitly labeled.