import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_strings.dart';
import '../models/sir_request.dart';

class SirStore extends ChangeNotifier {
  static const _requestsKey = 'sir_tracker_requests_v1';
  static const _langKey = 'sir_tracker_lang_v1';
  static const _themeKey = 'sir_tracker_theme_v1';
  static const _counterKey = 'sir_tracker_counter_v1';

  SharedPreferences? _prefs;
  List<SirRequest> _requests = [];
  bool _isBangla = true;
  ThemeMode _themeMode = ThemeMode.system;
  int _counter = 7;
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;
  bool get isBangla => _isBangla;
  ThemeMode get themeMode => _themeMode;
  AppStrings get s => AppStrings(_isBangla);
  List<SirRequest> get requests => List.unmodifiable(_requests);

  int get totalCount => _requests.length;
  int countByStatus(SirStatus status) => _requests.where((r) => r.status == status).length;
  int countByType(SirType type) => _requests.where((r) => r.type == type).length;
  int countByPriority(SirPriority p) => _requests.where((r) => r.priority == p).length;
  int get overdueCount => _requests.where((r) => r.isOverdue).length;
  double get completionRate {
    if (_requests.isEmpty) return 0;
    return countByStatus(SirStatus.resolved) / _requests.length;
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _isBangla = _prefs?.getBool(_langKey) ?? true;

    final themeStr = _prefs?.getString(_themeKey) ?? 'light';
    _themeMode = switch (themeStr) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };

    _counter = _prefs?.getInt(_counterKey) ?? 7;

    final raw = _prefs?.getString(_requestsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _requests = decoded
            .whereType<Map<String, dynamic>>()
            .map(SirRequest.fromJson)
            .toList();
      } catch (_) {
        _requests = _buildSeedData();
        await _persistRequests();
      }
    } else {
      _requests = _buildSeedData();
      await _persistRequests();
    }

    _isLoaded = true;
    notifyListeners();
  }

  String previewNextId() {
    final year = DateTime.now().year;
    final num = _counter.toString().padLeft(4, '0');
    return 'SIR-$year-$num';
  }

  Future<void> toggleLanguage() async {
    _isBangla = !_isBangla;
    await _prefs?.setBool(_langKey, _isBangla);
    notifyListeners();
  }

  Future<void> setLanguage({required bool bangla}) async {
    if (_isBangla == bangla) return;
    _isBangla = bangla;
    await _prefs?.setBool(_langKey, _isBangla);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final val = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
    await _prefs?.setString(_themeKey, val);
    notifyListeners();
  }

  Future<void> addRequest({
    required String title,
    required String description,
    required SirType type,
    required SirStatus status,
    required SirPriority priority,
    required String requesterName,
    required String contactPhone,
    String emailOrRef = '',
    String assignedTo = '',
    DateTime? dueDate,
  }) async {
    final now = DateTime.now();
    final id = previewNextId();
    _counter++;
    await _prefs?.setInt(_counterKey, _counter);

    final req = SirRequest(
      id: id,
      title: title.trim(),
      description: description.trim(),
      type: type,
      status: status,
      priority: priority,
      requesterName: requesterName.trim(),
      contactPhone: contactPhone.trim(),
      emailOrRef: emailOrRef.trim(),
      assignedTo: assignedTo.trim(),
      createdAt: now,
      updatedAt: now,
      dueDate: dueDate,
      notes: [
        ActivityNote(
          id: 'note-${now.millisecondsSinceEpoch}',
          message: _isBangla ? 'রিকোয়েস্ট তৈরি করা হয়েছে।' : 'Request created.',
          timestamp: now,
        ),
      ],
    );

    _requests.insert(0, req);
    await _persistRequests();
    notifyListeners();
  }

  Future<void> updateRequest(SirRequest updated) async {
    final idx = _requests.indexWhere((r) => r.id == updated.id);
    if (idx == -1) return;
    _requests[idx] = updated.copyWith(updatedAt: DateTime.now());
    await _persistRequests();
    notifyListeners();
  }

  Future<void> updateStatus(String id, SirStatus newStatus) async {
    final idx = _requests.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    final current = _requests[idx];
    if (current.status == newStatus) return;

    final now = DateTime.now();
    final label = s.statusLabel(newStatus);
    final note = ActivityNote(
      id: 'note-${now.millisecondsSinceEpoch}',
      message: _isBangla ? 'স্ট্যাটাস পরিবর্তন করা হয়েছে: $label' : 'Status updated to $label',
      timestamp: now,
    );

    _requests[idx] = current.copyWith(
      status: newStatus,
      updatedAt: now,
      notes: [note, ...current.notes],
    );
    await _persistRequests();
    notifyListeners();
  }

  Future<void> addNote(String id, String message) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;
    final idx = _requests.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    final current = _requests[idx];
    final now = DateTime.now();
    final note = ActivityNote(
      id: 'note-${now.millisecondsSinceEpoch}',
      message: trimmed,
      timestamp: now,
    );
    _requests[idx] = current.copyWith(
      updatedAt: now,
      notes: [note, ...current.notes],
    );
    await _persistRequests();
    notifyListeners();
  }

  Future<void> deleteRequest(String id) async {
    _requests.removeWhere((r) => r.id == id);
    await _persistRequests();
    notifyListeners();
  }

  Future<void> clearAll() async {
    _requests = [];
    await _persistRequests();
    notifyListeners();
  }

  Future<void> restoreDemoData() async {
    _requests = _buildSeedData();
    _counter = 7;
    await _prefs?.setInt(_counterKey, _counter);
    await _persistRequests();
    notifyListeners();
  }

  SirRequest? findById(String id) {
    for (final r in _requests) {
      if (r.id == id) return r;
    }
    return null;
  }

  String exportJson() {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(_requests.map((r) => r.toJson()).toList());
  }

  String buildSummaryReport() {
    final buf = StringBuffer();
    final str = s;
    final nowStr = str.formatDateTime(DateTime.now());
    final rate = (completionRate * 100).toStringAsFixed(0);

    buf.writeln('${str.appTitle} — ${str.reportsTitle}');
    buf.writeln('${str.lastUpdated}: $nowStr');
    buf.writeln('────────────────────────');
    buf.writeln('${str.totalRequests}: $totalCount');
    buf.writeln('${str.completionRate}: $rate%');
    buf.writeln('${str.overdueLabel}: $overdueCount');
    buf.writeln('');
    buf.writeln('${str.statusBreakdown}:');
    for (final st in SirStatus.values) {
      buf.writeln('• ${str.statusLabel(st)}: ${countByStatus(st)}');
    }
    buf.writeln('');
    buf.writeln('${str.categoryBreakdown}:');
    for (final ty in SirType.values) {
      buf.writeln('• ${str.typeLabel(ty)}: ${countByType(ty)}');
    }
    return buf.toString();
  }

  Future<void> _persistRequests() async {
    final encoded = jsonEncode(_requests.map((r) => r.toJson()).toList());
    await _prefs?.setString(_requestsKey, encoded);
  }

  List<SirRequest> _buildSeedData() {
    final now = DateTime.now();
    return [
      SirRequest(
        id: 'SIR-2026-0006',
        title: 'Network router outage on 3rd floor',
        description:
            'Wi-Fi access point keeps dropping every 15 minutes near the main conference room. Needs technician inspection.',
        type: SirType.service,
        status: SirStatus.inProgress,
        priority: SirPriority.high,
        requesterName: 'Mahmudul Hasan',
        contactPhone: '01711-223344',
        emailOrRef: 'mahmud@office.local',
        assignedTo: 'IT Support Team',
        createdAt: now.subtract(const Duration(hours: 5)),
        updatedAt: now.subtract(const Duration(hours: 1)),
        dueDate: now.add(const Duration(days: 1)),
        notes: [
          ActivityNote(
            id: 'seed-6b',
            message: 'Technician inspected firmware logs; replacement cable ordered.',
            timestamp: now.subtract(const Duration(hours: 1)),
          ),
          ActivityNote(
            id: 'seed-6a',
            message: 'Ticket assigned to IT Support Team.',
            timestamp: now.subtract(const Duration(hours: 5)),
          ),
        ],
      ),
      SirRequest(
        id: 'SIR-2026-0005',
        title: 'Transcript verification & seal request',
        description:
            'Official academic transcript copy needed for scholarship application deadline next week.',
        type: SirType.student,
        status: SirStatus.pending,
        priority: SirPriority.high,
        requesterName: 'Nusrat Jahan',
        contactPhone: '01819-556677',
        emailOrRef: 'Roll: CS-2023-104',
        assignedTo: 'Registrar Office',
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
        dueDate: now.add(const Duration(days: 3)),
        notes: [
          ActivityNote(
            id: 'seed-5a',
            message: 'Application received with fee receipt attached.',
            timestamp: now.subtract(const Duration(days: 1)),
          ),
        ],
      ),
      SirRequest(
        id: 'SIR-2026-0004',
        title: 'Enterprise package quotation inquiry',
        description:
            'Prospective client requested pricing for 25 annual seats including onboarding training and SLA support.',
        type: SirType.sales,
        status: SirStatus.inProgress,
        priority: SirPriority.medium,
        requesterName: 'Tariqul Islam',
        contactPhone: '01912-889900',
        emailOrRef: 'tariq@bdsystems.com',
        assignedTo: 'Farhana Akter',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 12)),
        dueDate: now.add(const Duration(days: 2)),
        notes: [
          ActivityNote(
            id: 'seed-4b',
            message: 'Drafted custom proposal PDF and scheduled follow-up call.',
            timestamp: now.subtract(const Duration(hours: 12)),
          ),
        ],
      ),
      SirRequest(
        id: 'SIR-2026-0003',
        title: 'ID card replacement (damaged chip)',
        description:
            'Student smart ID card is not scanning at the library gate. Replacement requested.',
        type: SirType.student,
        status: SirStatus.onHold,
        priority: SirPriority.low,
        requesterName: 'Rafiqul Karim',
        contactPhone: '01670-334455',
        emailOrRef: 'Roll: EEE-2024-052',
        assignedTo: 'Student Affairs',
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 2)),
        dueDate: now.add(const Duration(days: 5)),
        notes: [
          ActivityNote(
            id: 'seed-3a',
            message: 'Waiting for updated passport-size photo from student.',
            timestamp: now.subtract(const Duration(days: 2)),
          ),
        ],
      ),
      SirRequest(
        id: 'SIR-2026-0002',
        title: 'Product demo follow-up (Dhaka branch)',
        description:
            'Completed live demo for the retail POS bundle. Client approved contract and payment cleared.',
        type: SirType.sales,
        status: SirStatus.resolved,
        priority: SirPriority.medium,
        requesterName: 'Sadia Afrin',
        contactPhone: '01755-667788',
        emailOrRef: 'INV-2026-441',
        assignedTo: 'Sales Team',
        createdAt: now.subtract(const Duration(days: 6)),
        updatedAt: now.subtract(const Duration(days: 1)),
        dueDate: now.subtract(const Duration(days: 1)),
        notes: [
          ActivityNote(
            id: 'seed-2a',
            message: 'Onboarding completed and invoice marked paid.',
            timestamp: now.subtract(const Duration(days: 1)),
          ),
        ],
      ),
      SirRequest(
        id: 'SIR-2026-0001',
        title: 'AC maintenance in Training Room B',
        description:
            'Air conditioner cooling efficiency dropped significantly. Filter cleaning and gas check completed.',
        type: SirType.service,
        status: SirStatus.resolved,
        priority: SirPriority.low,
        requesterName: 'Kamrul Chowdhury',
        contactPhone: '01521-990011',
        emailOrRef: 'Room B-204',
        assignedTo: 'Facility Maintenance',
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: now.subtract(const Duration(days: 3)),
        notes: [
          ActivityNote(
            id: 'seed-1a',
            message: 'Service completed and tested at 22°C.',
            timestamp: now.subtract(const Duration(days: 3)),
          ),
        ],
      ),
    ];
  }
}
