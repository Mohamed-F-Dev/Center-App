import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/student_strings.dart';
import '../../../../core/utils/student_formatters.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../data/models/student_models.dart';
import 'student_ui.dart';

/// Account tab: read-only student/guardian/academy details plus logout.
class StudentAccountTab extends StatelessWidget {
  const StudentAccountTab({super.key, required this.workspace});

  final StudentWorkspace workspace;

  Future<void> _call(BuildContext context, String phone) async {
    final String cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (cleaned.isEmpty) return;
    bool launched = false;
    try {
      launched = await launchUrl(
        Uri(scheme: 'tel', path: cleaned),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      launched = false;
    }
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text(StudentStrings.callFailed)),
        );
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            StudentStrings.logoutConfirmTitle,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          content: const Text(
            StudentStrings.logoutConfirmMessage,
            style: StudentText.body,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(StudentStrings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 38),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text(StudentStrings.logout),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      await context.read<AuthCubit>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final StudentWorkspace data = workspace;
    final StudentInfo student = data.student;
    final StudentAcademy academy = data.academy;
    final StudentAttendanceStats stats = data.attendanceStats;
    final String groupNames = data.groupNamesFor(student);
    final String guardianPhone = student.effectiveGuardianPhone;
    final String academyPhone = academy.phone.trim();
    final String academyAddress = academy.address.trim();
    final String birthDate = student.birthDate.trim();
    final String gender = _genderLabel(student.gender);
    final String address = student.address.trim();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          StudentCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    StudentAvatar(name: student.displayName, size: 58),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            student.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: <Widget>[
                              StudentBadge(
                                label: student.displayCode,
                                foreground: AppColors.primaryDark,
                                background: AppColors.primarySoft,
                                icon: Icons.badge_outlined,
                              ),
                              StudentStatusChip(status: student.status),
                            ],
                          ),
                          if (groupNames.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 4),
                            Text(
                              groupNames,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: StudentText.small.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 9),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _AccountSummary(
                        label: StudentStrings.statGroupsCount,
                        value: '${data.groups.length}',
                      ),
                    ),
                    Expanded(
                      child: _AccountSummary(
                        label: StudentStrings.statRecordedLessons,
                        value: '${stats.totalRecorded}',
                      ),
                    ),
                    Expanded(
                      child: _AccountSummary(
                        label: StudentStrings.statTotalPaid,
                        value: StudentFormatters.formatCurrency(
                          data.totalPaidAllTime,
                        ),
                        small: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _SectionCard(
            icon: Icons.badge_outlined,
            title: StudentStrings.studentInfoTitle,
            children: <Widget>[
              _ReadOnlyRow(
                icon: Icons.person_outline_rounded,
                label: StudentStrings.nameLabel,
                value: student.displayName,
              ),
              const SizedBox(height: 7),
              _ReadOnlyRow(
                icon: Icons.qr_code_2_rounded,
                label: StudentStrings.codeLabel,
                value: student.displayCode,
              ),
              if (gender.isNotEmpty) ...<Widget>[
                const SizedBox(height: 7),
                _ReadOnlyRow(
                  icon: Icons.wc_rounded,
                  label: StudentStrings.genderLabel,
                  value: gender,
                ),
              ],
              if (birthDate.isNotEmpty) ...<Widget>[
                const SizedBox(height: 7),
                _ReadOnlyRow(
                  icon: Icons.cake_outlined,
                  label: StudentStrings.birthDateLabel,
                  value: StudentFormatters.formatDate(birthDate) == '—'
                      ? birthDate
                      : StudentFormatters.formatDate(birthDate),
                ),
              ],
              const SizedBox(height: 7),
              _ReadOnlyRow(
                icon: Icons.location_on_outlined,
                label: StudentStrings.addressLabel,
                value: address.isEmpty ? StudentStrings.noData : address,
              ),
            ],
          ),
          const SizedBox(height: 10),
          _SectionCard(
            icon: Icons.family_restroom_outlined,
            title: StudentStrings.guardianInfoTitle,
            children: <Widget>[
              _ReadOnlyRow(
                icon: Icons.person_outline_rounded,
                label: StudentStrings.guardianNameLabel,
                value: student.guardian.trim().isEmpty
                    ? StudentStrings.noData
                    : student.guardian.trim(),
              ),
              const SizedBox(height: 7),
              _ReadOnlyRow(
                icon: Icons.phone_outlined,
                label: StudentStrings.guardianPhoneLabel,
                value: guardianPhone.isEmpty
                    ? StudentStrings.noGuardianPhone
                    : guardianPhone,
                ltr: true,
                trailing: guardianPhone.isEmpty
                    ? null
                    : IconButton(
                        tooltip: StudentStrings.callGuardian,
                        onPressed: () => _call(context, guardianPhone),
                        icon: const Icon(Icons.call_outlined, size: 17),
                        color: AppColors.primary,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 34,
                          minHeight: 34,
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _SectionCard(
            icon: Icons.verified_user_outlined,
            title: StudentStrings.accountInfoTitle,
            children: <Widget>[
              _ReadOnlyRow(
                icon: Icons.mail_outline_rounded,
                label: StudentStrings.emailLabel,
                value: student.authEmail.trim().isEmpty
                    ? StudentStrings.noData
                    : student.authEmail.trim(),
                ltr: true,
              ),
              const SizedBox(height: 7),
              _ReadOnlyRow(
                icon: Icons.apartment_rounded,
                label: StudentStrings.academyLabel,
                value: academy.displayName,
              ),
              if (academyPhone.isNotEmpty) ...<Widget>[
                const SizedBox(height: 7),
                _ReadOnlyRow(
                  icon: Icons.phone_outlined,
                  label: StudentStrings.academyPhoneLabel,
                  value: academyPhone,
                  ltr: true,
                  trailing: IconButton(
                    tooltip: StudentStrings.callAcademy,
                    onPressed: () => _call(context, academyPhone),
                    icon: const Icon(Icons.call_outlined, size: 17),
                    color: AppColors.primary,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 34,
                      minHeight: 34,
                    ),
                  ),
                ),
              ],
              if (academyAddress.isNotEmpty) ...<Widget>[
                const SizedBox(height: 7),
                _ReadOnlyRow(
                  icon: Icons.location_on_outlined,
                  label: StudentStrings.academyAddressLabel,
                  value: academyAddress,
                ),
              ],
              const SizedBox(height: 8),
              const Text(StudentStrings.readOnlyNote, style: StudentText.small),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () => _confirmLogout(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: StudentTones.dangerFg,
                side: BorderSide(
                  color: AppColors.danger.withValues(alpha: 0.28),
                ),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 17),
              label: const Text(StudentStrings.logout),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            StudentStrings.copyright,
            textAlign: TextAlign.center,
            style: StudentText.small.copyWith(
              fontSize: 9.5,
              color: AppColors.subtle,
            ),
          ),
        ],
      ),
    );
  }

  static String _genderLabel(String raw) {
    final String value = raw.trim().toLowerCase();
    if (value == 'female' || value == 'أنثى' || value == 'انثى') {
      return StudentStrings.genderFemale;
    }
    if (value == 'male' || value == 'ذكر') return StudentStrings.genderMale;
    return '';
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return StudentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 17, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(title, style: StudentText.section),
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _AccountSummary extends StatelessWidget {
  const _AccountSummary({
    required this.label,
    required this.value,
    this.small = false,
  });

  final String label;
  final String value;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: small ? 12.5 : 16,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDark,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: StudentText.small,
        ),
      ],
    );
  }
}

class _ReadOnlyRow extends StatelessWidget {
  const _ReadOnlyRow({
    required this.icon,
    required this.label,
    required this.value,
    this.ltr = false,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool ltr;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: AppColors.muted),
        const SizedBox(width: 8),
        Text(label, style: StudentText.caption),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            textDirection: ltr ? TextDirection.ltr : null,
            textAlign: ltr ? TextAlign.right : TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
              height: 1.45,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
