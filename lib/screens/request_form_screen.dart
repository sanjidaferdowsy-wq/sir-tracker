import 'package:flutter/material.dart';
import '../models/sir_request.dart';
import '../state/sir_store.dart';
import '../theme/app_theme.dart';

class RequestFormScreen extends StatefulWidget {
  final SirStore store;
  final SirRequest? existing;

  const RequestFormScreen({
    super.key,
    required this.store,
    this.existing,
  });

  @override
  State<RequestFormScreen> createState() => _RequestFormScreenState();
}

class _RequestFormScreenState extends State<RequestFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _assignedCtrl;
  late final TextEditingController _descCtrl;

  late SirType _type;
  late SirStatus _status;
  late SirPriority _priority;
  DateTime? _dueDate;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _nameCtrl = TextEditingController(text: e?.requesterName ?? '');
    _phoneCtrl = TextEditingController(text: e?.contactPhone ?? '');
    _emailCtrl = TextEditingController(text: e?.emailOrRef ?? '');
    _assignedCtrl = TextEditingController(text: e?.assignedTo ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _type = e?.type ?? SirType.service;
    _status = e?.status ?? SirStatus.pending;
    _priority = e?.priority ?? SirPriority.medium;
    _dueDate = e?.dueDate;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _assignedCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now.add(const Duration(days: 2)),
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final s = widget.store.s;
    if (_isEditing) {
      await widget.store.updateRequest(
        widget.existing!.copyWith(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          type: _type,
          status: _status,
          priority: _priority,
          requesterName: _nameCtrl.text.trim(),
          contactPhone: _phoneCtrl.text.trim(),
          emailOrRef: _emailCtrl.text.trim(),
          assignedTo: _assignedCtrl.text.trim(),
          dueDate: _dueDate,
          clearDueDate: _dueDate == null,
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.updatedSnack)),
        );
        Navigator.pop(context, true);
      }
    } else {
      await widget.store.addRequest(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        type: _type,
        status: _status,
        priority: _priority,
        requesterName: _nameCtrl.text.trim(),
        contactPhone: _phoneCtrl.text.trim(),
        emailOrRef: _emailCtrl.text.trim(),
        assignedTo: _assignedCtrl.text.trim(),
        dueDate: _dueDate,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.savedSnack)),
        );
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final idPreview = _isEditing ? widget.existing!.id : widget.store.previewNextId();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? s.editRequestTitle : s.createRequestTitle),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          children: [
            // Auto ID banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: (isDark ? const Color(0xFF60A5FA) : AppColors.primary)
                    .withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: (isDark ? const Color(0xFF60A5FA) : AppColors.primary)
                      .withValues(alpha: 0.22),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.tag_rounded,
                    size: 18,
                    color: isDark ? const Color(0xFF60A5FA) : AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${s.requestId}: ',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    idPreview,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFF60A5FA) : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Category selector
            Text(
              s.categoryLabel,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Row(
              children: SirType.values.map((t) {
                final selected = _type == t;
                final isLast = t == SirType.values.last;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: isLast ? 0 : 8),
                    child: InkWell(
                      onTap: () => setState(() => _type = t),
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                        decoration: BoxDecoration(
                          color: selected
                              ? t.color.withValues(alpha: 0.14)
                              : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? t.color
                                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                            width: selected ? 1.8 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(t.icon, color: t.color, size: 22),
                            const SizedBox(height: 5),
                            Text(
                              s.typeLabel(t),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                color: selected ? t.color : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 18),

            // Title
            TextFormField(
              controller: _titleCtrl,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: s.titleLabel,
                hintText: s.titleHint,
                prefixIcon: const Icon(Icons.title_rounded),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? s.requiredFieldError : null,
            ),

            const SizedBox(height: 14),

            // Requester Name
            TextFormField(
              controller: _nameCtrl,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: s.requesterNameLabel,
                hintText: s.requesterNameHint,
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? s.requiredFieldError : null,
            ),

            const SizedBox(height: 14),

            // Phone
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: s.phoneLabel,
                hintText: s.phoneHint,
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? s.requiredFieldError : null,
            ),

            const SizedBox(height: 14),

            // Email / Ref
            TextFormField(
              controller: _emailCtrl,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: s.emailOrRefLabel,
                hintText: s.emailOrRefHint,
                prefixIcon: const Icon(Icons.alternate_email_rounded),
              ),
            ),

            const SizedBox(height: 14),

            // Assigned To
            TextFormField(
              controller: _assignedCtrl,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: s.assignedToLabel,
                hintText: s.assignedToHint,
                prefixIcon: const Icon(Icons.badge_outlined),
              ),
            ),

            const SizedBox(height: 18),

            // Priority selector
            Text(
              s.filterPriority,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: SirPriority.values.map((p) {
                final selected = _priority == p;
                return ChoiceChip(
                  label: Text(s.priorityLabel(p)),
                  selected: selected,
                  selectedColor: p.color.withValues(alpha: 0.18),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected ? p.color : null,
                  ),
                  onSelected: (_) => setState(() => _priority = p),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Status selector
            Text(
              s.filterStatus,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: SirStatus.values.map((st) {
                final selected = _status == st;
                return ChoiceChip(
                  label: Text(s.statusLabel(st)),
                  selected: selected,
                  selectedColor: st.color.withValues(alpha: 0.18),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected ? st.color : null,
                  ),
                  onSelected: (_) => setState(() => _status = st),
                );
              }).toList(),
            ),

            const SizedBox(height: 18),

            // Due Date Picker
            InkWell(
              onTap: _pickDueDate,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: s.dueDateLabel,
                  prefixIcon: const Icon(Icons.event_outlined),
                  suffixIcon: _dueDate != null
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () => setState(() => _dueDate = null),
                        )
                      : null,
                ),
                child: Text(
                  _dueDate != null ? s.formatDate(_dueDate!) : s.pickDate,
                  style: TextStyle(
                    color: _dueDate != null
                        ? null
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Description
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: s.descriptionLabel,
                hintText: s.descriptionHint,
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _saving ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(
                  _isEditing ? s.updateRequest : s.saveRequest,
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
