import 'package:flutter/material.dart';
import '../models/sir_request.dart';
import '../state/sir_store.dart';
import '../widgets/common_widgets.dart';
import 'request_detail_screen.dart';

enum SortMode { newest, dueSoon, priority }

class RequestsScreen extends StatefulWidget {
  final SirStore store;
  final SirType? initialType;
  final SirStatus? initialStatus;

  const RequestsScreen({
    super.key,
    required this.store,
    this.initialType,
    this.initialStatus,
  });

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  SirType? _typeFilter;
  SirStatus? _statusFilter;
  SirPriority? _priorityFilter;
  SortMode _sortMode = SortMode.newest;

  @override
  void initState() {
    super.initState();
    _typeFilter = widget.initialType;
    _statusFilter = widget.initialStatus;
  }

  @override
  void didUpdateWidget(covariant RequestsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialType != oldWidget.initialType ||
        widget.initialStatus != oldWidget.initialStatus) {
      setState(() {
        _typeFilter = widget.initialType;
        _statusFilter = widget.initialStatus;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<SirRequest> _filteredList() {
    final query = _searchCtrl.text.trim().toLowerCase();
    final list = widget.store.requests.where((r) {
      if (_typeFilter != null && r.type != _typeFilter) return false;
      if (_statusFilter != null && r.status != _statusFilter) return false;
      if (_priorityFilter != null && r.priority != _priorityFilter) return false;
      if (query.isNotEmpty) {
        final haystack =
            '${r.id} ${r.title} ${r.requesterName} ${r.contactPhone} ${r.emailOrRef} ${r.assignedTo}'
                .toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();

    switch (_sortMode) {
      case SortMode.newest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case SortMode.dueSoon:
        list.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
      case SortMode.priority:
        list.sort((a, b) => b.priority.rank.compareTo(a.priority.rank));
    }

    return list;
  }

  bool get _hasActiveFilters =>
      _typeFilter != null ||
      _statusFilter != null ||
      _priorityFilter != null ||
      _searchCtrl.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final s = widget.store.s;
    final items = _filteredList();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.navRequests),
        actions: [
          PopupMenuButton<SortMode>(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort_rounded),
            initialValue: _sortMode,
            onSelected: (mode) => setState(() => _sortMode = mode),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: SortMode.newest,
                child: Text(s.sortNewest),
              ),
              PopupMenuItem(
                value: SortMode.dueSoon,
                child: Text(s.sortDueSoon),
              ),
              PopupMenuItem(
                value: SortMode.priority,
                child: Text(s.sortPriority),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: s.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded, size: 19),
                      )
                    : null,
              ),
            ),
          ),

          // Type filter row
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  label: Text(s.all),
                  selected: _typeFilter == null,
                  onSelected: (_) => setState(() => _typeFilter = null),
                ),
                const SizedBox(width: 8),
                ...SirType.values.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      avatar: Icon(t.icon, size: 15, color: t.color),
                      label: Text(s.typeLabel(t)),
                      selected: _typeFilter == t,
                      onSelected: (_) => setState(
                        () => _typeFilter = _typeFilter == t ? null : t,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Status & Priority filter dropdowns
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                ...SirStatus.values.map(
                  (st) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        s.statusLabel(st),
                        style: const TextStyle(fontSize: 12.5),
                      ),
                      selected: _statusFilter == st,
                      selectedColor: st.color.withValues(alpha: 0.18),
                      onSelected: (_) => setState(
                        () => _statusFilter = _statusFilter == st ? null : st,
                      ),
                    ),
                  ),
                ),
                if (_hasActiveFilters)
                  TextButton.icon(
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() {
                        _typeFilter = null;
                        _statusFilter = null;
                        _priorityFilter = null;
                      });
                    },
                    icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
                    label: Text(s.clearFilters),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // List count strip
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${items.length} ${s.navRequests}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                PopupMenuButton<SirPriority?>(
                  onSelected: (p) => setState(() => _priorityFilter = p),
                  itemBuilder: (_) => [
                    PopupMenuItem<SirPriority?>(
                      value: null,
                      child: Text('${s.filterPriority}: ${s.all}'),
                    ),
                    ...SirPriority.values.map(
                      (p) => PopupMenuItem<SirPriority?>(
                        value: p,
                        child: Text(s.priorityLabel(p)),
                      ),
                    ),
                  ],
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.flag_outlined, size: 15),
                      const SizedBox(width: 4),
                      Text(
                        _priorityFilter == null
                            ? s.filterPriority
                            : s.priorityLabel(_priorityFilter!),
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                      const Icon(Icons.arrow_drop_down_rounded, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: items.isEmpty
                ? EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: s.noRequestsTitle,
                    subtitle: s.noRequestsSubtitle,
                    action: _hasActiveFilters
                        ? OutlinedButton.icon(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {
                                _typeFilter = null;
                                _statusFilter = null;
                                _priorityFilter = null;
                              });
                            },
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: Text(s.clearFilters),
                          )
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final req = items[index];
                      return SirRequestCard(
                        request: req,
                        strings: s,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RequestDetailScreen(
                                store: widget.store,
                                requestId: req.id,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
