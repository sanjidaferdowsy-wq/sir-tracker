import 'package:flutter/material.dart';
import '../models/sir_request.dart';
import '../state/sir_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'request_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final SirStore store;
  final void Function({SirType? type, SirStatus? status}) onOpenRequests;

  const HomeScreen({
    super.key,
    required this.store,
    required this.onOpenRequests,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  SirType? _selectedType;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final s = store.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ratePct = (store.completionRate * 100).round();

    final filteredRecent = store.requests
        .where((r) => _selectedType == null || r.type == _selectedType)
        .take(5)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.appTitle),
            Text(
              s.appSubtitle,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: TextButton.icon(
              onPressed: store.toggleLanguage,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                backgroundColor:
                    (isDark ? const Color(0xFF60A5FA) : AppColors.primary).withValues(alpha: 0.10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.translate_rounded, size: 16),
              label: Text(
                s.languageToggleLabel,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
            ),
          ),
          IconButton(
            tooltip: isDark ? s.lightMode : s.darkMode,
            onPressed: () {
              store.setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
            },
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          // Hero Overview Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F4C81),
                  Color(0xFF0D7A8A),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.24),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.greeting,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.overviewTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        children: [
                          _HeroPill(
                            icon: Icons.layers_outlined,
                            text: '${store.totalCount} ${s.navRequests}',
                          ),
                          if (store.overdueCount > 0)
                            _HeroPill(
                              icon: Icons.warning_amber_rounded,
                              text: '${store.overdueCount} ${s.overdueLabel}',
                              warn: true,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 82,
                  height: 82,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 82,
                        height: 82,
                        child: CircularProgressIndicator(
                          value: store.completionRate,
                          strokeWidth: 8,
                          strokeCap: StrokeCap.round,
                          backgroundColor: Colors.white.withValues(alpha: 0.22),
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$ratePct%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            s.statusLabel(SirStatus.resolved),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // KPI 2x2 Grid
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: s.statusLabel(SirStatus.pending),
                  value: store.countByStatus(SirStatus.pending),
                  icon: Icons.schedule_rounded,
                  color: AppColors.pending,
                  onTap: () => widget.onOpenRequests(status: SirStatus.pending),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: s.statusLabel(SirStatus.inProgress),
                  value: store.countByStatus(SirStatus.inProgress),
                  icon: Icons.autorenew_rounded,
                  color: AppColors.inProgress,
                  onTap: () => widget.onOpenRequests(status: SirStatus.inProgress),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: s.statusLabel(SirStatus.onHold),
                  value: store.countByStatus(SirStatus.onHold),
                  icon: Icons.pause_circle_outline_rounded,
                  color: AppColors.onHold,
                  onTap: () => widget.onOpenRequests(status: SirStatus.onHold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: s.statusLabel(SirStatus.resolved),
                  value: store.countByStatus(SirStatus.resolved),
                  icon: Icons.check_circle_rounded,
                  color: AppColors.resolved,
                  onTap: () => widget.onOpenRequests(status: SirStatus.resolved),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Category strip
          Text(
            s.byCategory,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Row(
            children: SirType.values.map((type) {
              final count = store.countByType(type);
              final isLast = type == SirType.values.last;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: isLast ? 0 : 10),
                  child: Card(
                    child: InkWell(
                      onTap: () => widget.onOpenRequests(type: type),
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                        child: Column(
                          children: [
                            TypeIconBox(type: type, size: 40),
                            const SizedBox(height: 8),
                            Text(
                              count.toString(),
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s.typeLabel(type),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColors.darkTextMuted
                                    : AppColors.lightTextMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 22),

          // Recent Requests Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                s.recentRequests,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () => widget.onOpenRequests(),
                child: Text(
                  s.viewAll,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),

          // Quick Type Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: Text(s.all),
                  selected: _selectedType == null,
                  onSelected: (_) => setState(() => _selectedType = null),
                ),
                const SizedBox(width: 8),
                ...SirType.values.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      avatar: Icon(t.icon, size: 16, color: t.color),
                      label: Text(s.typeLabel(t)),
                      selected: _selectedType == t,
                      onSelected: (_) => setState(
                        () => _selectedType = _selectedType == t ? null : t,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          if (filteredRecent.isEmpty)
            EmptyStateView(
              icon: Icons.inbox_outlined,
              title: s.noRequestsTitle,
              subtitle: s.noRequestsSubtitle,
            )
          else
            ...filteredRecent.map(
              (req) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SirRequestCard(
                  request: req,
                  strings: s,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RequestDetailScreen(
                          store: store,
                          requestId: req.id,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool warn;

  const _HeroPill({
    required this.icon,
    required this.text,
    this.warn = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: warn
            ? const Color(0xFFDC2626).withValues(alpha: 0.35)
            : Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
