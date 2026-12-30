import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/sir_request.dart';
import '../state/sir_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'request_form_screen.dart';

class RequestDetailScreen extends StatefulWidget {
  final SirStore store;
  final String requestId;

  const RequestDetailScreen({
    super.key,
    required this.store,
    required this.requestId,
  });

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.store.s.copiedSnack)),
    );
  }

  Future<void> _confirmDelete(SirRequest req) async {
    final s = widget.store.s;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteTitle),
        content: Text(s.deleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.highPriority),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.delete),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await widget.store.deleteRequest(req.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.deletedSnack)),
        );
        Navigator.pop(context);
      }
    }
  }

  Future<void> _postNote(String id) async {
    final text = _noteCtrl.text.trim();
    if (text.isEmpty) return;
    _noteCtrl.clear();
    FocusScope.of(context).unfocus();
    await widget.store.addNote(id, text);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final s = widget.store.s;
        final req = widget.store.findById(widget.requestId);
        if (req == null) {
          return Scaffold(
            appBar: AppBar(title: Text(s.detailTitle)),
            body: EmptyStateView(
              icon: Icons.search_off_rounded,
              title: s.noRequestsTitle,
              subtitle: '',
            ),
          );
        }

        final isDark = Theme.of(context).brightness == Brightness.dark;
        final muted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

        return Scaffold(
          appBar: AppBar(
            title: Text(req.id),
            actions: [
              IconButton(
                tooltip: s.editRequestTitle,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RequestFormScreen(
                        store: widget.store,
                        existing: req,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: s.delete,
                onPressed: () => _confirmDelete(req),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
            children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        TypeIconBox(type: req.type, size: 46),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                onTap: () => _copy(req.id),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      req.id,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? const Color(0xFF60A5FA)
                                            : AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(Icons.copy_rounded, size: 13, color: muted),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                s.typeLabel(req.type),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: req.type.color,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusBadge(status: req.status, strings: s),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      req.title,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    if (req.description.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        req.description,
                        style: TextStyle(fontSize: 14, height: 1.5, color: muted),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        PriorityBadge(priority: req.priority, strings: s),
                        if (req.dueDate != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: req.isOverdue
                                  ? AppColors.highPriority.withValues(alpha: 0.12)
                                  : (isDark
                                      ? AppColors.darkSurfaceElevated
                                      : AppColors.lightBg),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  req.isOverdue
                                      ? Icons.warning_amber_rounded
                                      : Icons.event_outlined,
                                  size: 13,
                                  color: req.isOverdue ? AppColors.highPriority : muted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  s.formatDate(req.dueDate!),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: req.isOverdue ? AppColors.highPriority : muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Quick Status Update
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.quickStatusUpdate,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: SirStatus.values.map((st) {
                          final selected = req.status == st;
                          return ChoiceChip(
                            avatar: Icon(
                              st.icon,
                              size: 16,
                              color: selected ? st.color : muted,
                            ),
                            label: Text(s.statusLabel(st)),
                            selected: selected,
                            selectedColor: st.color.withValues(alpha: 0.18),
                            labelStyle: TextStyle(
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected ? st.color : null,
                            ),
                            onSelected: (_) => widget.store.updateStatus(req.id, st),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Contact & Metadata Info
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.contactInfo,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      _InfoRow(
                        icon: Icons.person_outline_rounded,
                        label: req.requesterName,
                      ),
                      const SizedBox(height: 10),
                      _InfoRow(
                        icon: Icons.phone_outlined,
                        label: req.contactPhone,
                        trailing: IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _copy(req.contactPhone),
                          icon: const Icon(Icons.copy_rounded, size: 17),
                        ),
                      ),
                      if (req.emailOrRef.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.alternate_email_rounded,
                          label: req.emailOrRef,
                          trailing: IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _copy(req.emailOrRef),
                            icon: const Icon(Icons.copy_rounded, size: 17),
                          ),
                        ),
                      ],
                      if (req.assignedTo.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.badge_outlined,
                          label: '${s.assignedToLabel}: ${req.assignedTo}',
                        ),
                      ],
                      const Divider(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${s.createdOn}: ${s.formatDate(req.createdAt)}',
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                          Text(
                            '${s.lastUpdated}: ${s.formatDate(req.updatedAt)}',
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Activity & Notes
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.timelineTitle,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _noteCtrl,
                              decoration: InputDecoration(
                                hintText: s.addNoteHint,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                              ),
                              onSubmitted: (_) => _postNote(req.id),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () => _postNote(req.id),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 13,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(s.addNoteButton),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (req.notes.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            s.noNotesYet,
                            style: TextStyle(color: muted, fontSize: 13),
                          ),
                        )
                      else
                        ...req.notes.map(
                          (note) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(top: 5),
                                  width: 9,
                                  height: 9,
                                  decoration: const BoxDecoration(
                                    color: AppColors.secondary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        note.message,
                                        style: const TextStyle(fontSize: 13.5, height: 1.35),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        s.formatDateTime(note.timestamp),
                                        style: TextStyle(fontSize: 11.5, color: muted),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;

  const _InfoRow({
    required this.icon,
    required this.label,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
