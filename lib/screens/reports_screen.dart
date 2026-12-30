import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/sir_request.dart';
import '../state/sir_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ReportsScreen extends StatelessWidget {
  final SirStore store;

  const ReportsScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final s = store.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final total = store.totalCount;
    final resolved = store.countByStatus(SirStatus.resolved);
    final active = total - resolved;
    final ratePct = (store.completionRate * 100).round();

    final statusSegments = SirStatus.values
        .map(
          (st) => DonutSegment(
            color: st.color,
            value: store.countByStatus(st).toDouble(),
            label: s.statusLabel(st),
          ),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.reportsTitle),
        actions: [
          IconButton(
            tooltip: s.copyReportSummary,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: store.buildSummaryReport()));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(s.reportCopied)),
              );
            },
            icon: const Icon(Icons.ios_share_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          // Top Summary Metrics
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: s.activeItems,
                  value: active,
                  icon: Icons.bolt_rounded,
                  color: AppColors.inProgress,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: s.resolvedItems,
                  value: resolved,
                  icon: Icons.task_alt_rounded,
                  color: AppColors.resolved,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: s.totalRequests,
                  value: total,
                  icon: Icons.layers_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: s.overdueLabel,
                  value: store.overdueCount,
                  icon: Icons.warning_amber_rounded,
                  color: AppColors.highPriority,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Status Donut Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.statusBreakdown,
                    style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      DonutChart(
                        segments: statusSegments,
                        centerValue: '$ratePct%',
                        centerLabel: s.completionRate,
                        size: 146,
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          children: SirStatus.values.map((st) {
                            final count = store.countByStatus(st);
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: st.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      s.statusLabel(st),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    count.toString(),
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: muted,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Category Breakdown Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.categoryBreakdown,
                    style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  ...SirType.values.map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: HorizontalBarMetric(
                        label: s.typeLabel(t),
                        count: store.countByType(t),
                        total: total,
                        color: t.color,
                        icon: t.icon,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Priority Breakdown Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.priorityBreakdown,
                    style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  ...SirPriority.values.reversed.map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: HorizontalBarMetric(
                        label: s.priorityLabel(p),
                        count: store.countByPriority(p),
                        total: total,
                        color: p.color,
                        icon: Icons.flag_outlined,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: store.buildSummaryReport()));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(s.reportCopied)),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.copy_all_rounded),
              label: Text(
                s.copyReportSummary,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
