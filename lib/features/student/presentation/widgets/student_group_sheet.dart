import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/student_strings.dart';
import '../../../../core/utils/student_formatters.dart';
import '../../data/models/student_models.dart';
import 'student_ui.dart';

/// Compact bottom sheet showing a group's schedule, location and monthly fee.
Future<void> showStudentGroupDetailsSheet(
  BuildContext context, {
  required StudentGroup group,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext _) => StudentGroupDetailsSheet(group: group),
  );
}

class StudentGroupDetailsSheet extends StatelessWidget {
  const StudentGroupDetailsSheet({super.key, required this.group});

  final StudentGroup group;

  @override
  Widget build(BuildContext context) {
    final List<StudentWorkingDay> activeDays = group.activeWorkingDays;
    final String location = group.location.trim().isEmpty
        ? StudentStrings.noLocation
        : group.location.trim();
    final String subject = group.subject.trim().isEmpty
        ? StudentStrings.noData
        : group.subject.trim();

    return Material(
      color: AppColors.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.groups_2_outlined,
                      size: 19,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          group.displayName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                            height: 1.35,
                          ),
                        ),
                        const Text(
                          StudentStrings.groupDetailsTitle,
                          style: StudentText.caption,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: StudentStrings.close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 19),
                    color: AppColors.muted,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              StudentCard(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Column(
                  children: <Widget>[
                    _InfoRow(
                      icon: Icons.menu_book_outlined,
                      label: StudentStrings.subjectLabel,
                      value: subject,
                    ),
                    const Divider(height: 12),
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      label: StudentStrings.locationLabel,
                      value: location,
                    ),
                    const Divider(height: 12),
                    _InfoRow(
                      icon: Icons.payments_outlined,
                      label: StudentStrings.monthlyFeeLabel,
                      value: group.fee > 0
                          ? StudentFormatters.formatCurrency(group.fee)
                          : StudentStrings.noData,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                StudentStrings.weeklyScheduleLabel,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              if (activeDays.isEmpty)
                StudentCard(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    group.legacySchedule.trim().isNotEmpty
                        ? group.legacySchedule.trim()
                        : StudentStrings.noWeeklySchedule,
                    style: StudentText.caption,
                  ),
                )
              else
                for (final StudentWorkingDay day in activeDays)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: StudentCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      radius: 12,
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: StudentTones.infoBg,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(
                              Icons.schedule_rounded,
                              size: 15,
                              color: StudentTones.infoFg,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            StudentFormatters.dayLabel(day.day),
                            style: StudentText.cardTitle.copyWith(
                              fontSize: 12.5,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            StudentFormatters.formatTimeRange(
                              day.startTime,
                              day.endTime,
                            ),
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.body,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: 6),
              SizedBox(
                height: 42,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    shape: const StadiumBorder(),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: const Text(StudentStrings.close),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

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
            textAlign: TextAlign.end,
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
      ],
    );
  }
}
