import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/student_strings.dart';
import '../../../../core/utils/student_formatters.dart';
import '../../data/models/student_models.dart';
import 'student_ui.dart';

/// Finance tab: current-month dues per group plus full payments history.
class StudentFinanceTab extends StatelessWidget {
  const StudentFinanceTab({super.key, required this.workspace});

  final StudentWorkspace workspace;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final String monthKey = StudentFormatters.monthKeyFor(now);
    final StudentMonthDues dues = workspace.monthDuesFor(monthKey);
    final String monthLabel = StudentFormatters.monthLabel(now);
    final List<StudentPayment> payments = workspace.payments;

    final (Color dueFg, Color dueBg) = !dues.hasDues
        ? (StudentTones.neutralFg, StudentTones.neutralBg)
        : switch (dues.status) {
            StudentPaymentStatus.paid => (
              StudentTones.successFg,
              StudentTones.successBg,
            ),
            StudentPaymentStatus.partial => (
              StudentTones.warningFg,
              StudentTones.warningBg,
            ),
            StudentPaymentStatus.unpaid => (
              StudentTones.dangerFg,
              StudentTones.dangerBg,
            ),
          };

    return CustomScrollView(
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          sliver: SliverList.list(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: StudentStatTile(
                      icon: Icons.payments_rounded,
                      label: StudentStrings.totalPaidLabel,
                      value: StudentFormatters.formatCurrency(
                        workspace.totalPaidAllTime,
                      ),
                      foreground: StudentTones.successFg,
                      background: StudentTones.successBg,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StudentStatTile(
                      icon: Icons.account_balance_wallet_outlined,
                      label: StudentStrings.statDue,
                      value: dues.hasDues
                          ? StudentFormatters.formatCurrency(
                              dues.remainingTotal,
                            )
                          : '—',
                      hint: dues.hasDues ? null : StudentStrings.statDueNone,
                      foreground: dueFg,
                      background: dueBg,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              StudentSectionHeader(
                title: StudentStrings.monthDuesTitle.replaceAll(
                  '{month}',
                  monthLabel,
                ),
                subtitle: StudentStrings.monthDuesSubtitle,
                trailing: dues.hasDues
                    ? StudentPaymentStatusChip(status: dues.status)
                    : null,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
        if (!dues.hasDues)
          const SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: _InfoCard(
                icon: Icons.receipt_long_outlined,
                title: StudentStrings.noDuesTitle,
                message: StudentStrings.noDuesMessage,
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(child: _MonthDuesCard(dues: dues)),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          sliver: SliverToBoxAdapter(
            child: StudentSectionHeader(
              title: StudentStrings.paymentsHistoryTitle,
              subtitle: StudentStrings.paymentsHistorySubtitle,
              trailing: payments.isNotEmpty
                  ? StudentBadge(
                      label:
                          '${payments.length} ${StudentStrings.paymentsCountSuffix}',
                      foreground: AppColors.primaryDark,
                      background: AppColors.primarySoft,
                    )
                  : null,
            ),
          ),
        ),
        if (payments.isEmpty)
          const SliverToBoxAdapter(
            child: StudentEmptyState(
              icon: Icons.payments_outlined,
              title: StudentStrings.noPaymentsTitle,
              message: StudentStrings.noPaymentsMessage,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.builder(
              itemCount: payments.length,
              itemBuilder: (BuildContext context, int index) {
                final StudentPayment payment = payments[index];
                String groupName = payment.groupName.trim();
                if (groupName.isEmpty) {
                  groupName = workspace.groupNameOf(payment.groupId);
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _PaymentCard(
                    payment: payment,
                    groupName: groupName.isEmpty
                        ? StudentStrings.noData
                        : groupName,
                  ),
                );
              },
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 22)),
      ],
    );
  }
}

class _MonthDuesCard extends StatelessWidget {
  const _MonthDuesCard({required this.dues});

  final StudentMonthDues dues;

  @override
  Widget build(BuildContext context) {
    final Color progressColor = switch (dues.status) {
      StudentPaymentStatus.paid => StudentTones.successFg,
      StudentPaymentStatus.partial => StudentTones.warningFg,
      StudentPaymentStatus.unpaid => StudentTones.dangerFg,
    };
    final int percent = (dues.progress * 100).round();

    return StudentCard(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _AmountBox(
                  label: StudentStrings.requiredTotal,
                  amount: StudentFormatters.formatCurrency(dues.requiredTotal),
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _AmountBox(
                  label: StudentStrings.paidTotal,
                  amount: StudentFormatters.formatCurrency(dues.paidTotal),
                  color: StudentTones.successFg,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _AmountBox(
                  label: StudentStrings.remainingTotal,
                  amount: StudentFormatters.formatCurrency(dues.remainingTotal),
                  color: dues.remainingTotal > 0
                      ? progressColor
                      : StudentTones.successFg,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: dues.progress,
                    minHeight: 6,
                    backgroundColor: StudentTones.neutralBg,
                    color: progressColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$percent%',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: progressColor,
                ),
              ),
            ],
          ),
          if (dues.groups.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 9),
            const Text(
              StudentStrings.groupDuesSubtitle,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.body,
              ),
            ),
            const SizedBox(height: 6),
            for (int index = 0; index < dues.groups.length; index += 1) ...[
              if (index > 0) const SizedBox(height: 8),
              _GroupDueRow(due: dues.groups[index]),
            ],
          ],
        ],
      ),
    );
  }
}

class _AmountBox extends StatelessWidget {
  const _AmountBox({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.scaffold,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: color,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupDueRow extends StatelessWidget {
  const _GroupDueRow({required this.due});

  final StudentGroupDue due;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg) = switch (due.status) {
      StudentPaymentStatus.paid => (
        StudentTones.successFg,
        StudentTones.successBg,
      ),
      StudentPaymentStatus.partial => (
        StudentTones.warningFg,
        StudentTones.warningBg,
      ),
      StudentPaymentStatus.unpaid => (
        StudentTones.dangerFg,
        StudentTones.dangerBg,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                due.group.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: StudentText.cardTitle.copyWith(fontSize: 12),
              ),
            ),
            const SizedBox(width: 6),
            StudentBadge(
              label: due.status.labelAr,
              foreground: fg,
              background: bg,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: <Widget>[
            Text(
              '${StudentStrings.paidTotal}: ${StudentFormatters.formatCurrency(due.paidAmount)}',
              style: StudentText.small.copyWith(
                color: StudentTones.successFg,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${StudentStrings.requiredTotal}: ${StudentFormatters.formatCurrency(due.requiredAmount)}',
              style: StudentText.small,
            ),
            const Spacer(),
            if (due.remainingAmount > 0)
              Text(
                '${StudentStrings.remainingTotal}: ${StudentFormatters.formatCurrency(due.remainingAmount)}',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: due.progress,
            minHeight: 4,
            backgroundColor: StudentTones.neutralBg,
            color: fg,
          ),
        ),
      ],
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({required this.payment, required this.groupName});

  final StudentPayment payment;
  final String groupName;

  @override
  Widget build(BuildContext context) {
    final String month = payment.month.trim().isNotEmpty
        ? payment.displayMonth
        : StudentFormatters.displayBillingMonth(payment.monthKey);
    final String meta = <String>[
      month,
      if (payment.date.trim().isNotEmpty)
        StudentFormatters.formatDate(payment.date),
      if (payment.method.trim().isNotEmpty) payment.method.trim(),
    ].join(' • ');

    return StudentCard(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      radius: 14,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: StudentTones.successBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.payments_outlined,
              size: 16,
              color: StudentTones.successFg,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        groupName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: StudentText.cardTitle.copyWith(fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(width: 6),
                    StudentPaymentStatusChip(status: payment.status),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StudentText.small,
                ),
                if (payment.notes.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    payment.notes.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: StudentText.small.copyWith(color: AppColors.body),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                StudentFormatters.formatCurrency(payment.paidAmount),
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                  height: 1.35,
                ),
              ),
              if (payment.requiredAmount > 0 &&
                  payment.status != StudentPaymentStatus.paid)
                Text(
                  StudentStrings.ofAmount.replaceAll(
                    '{amount}',
                    StudentFormatters.formatCurrency(payment.requiredAmount),
                  ),
                  style: StudentText.small.copyWith(fontSize: 9.5),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return StudentCard(
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: AppColors.primary),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  style: StudentText.cardTitle.copyWith(fontSize: 12.5),
                ),
                const SizedBox(height: 1),
                Text(
                  message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: StudentText.small,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
