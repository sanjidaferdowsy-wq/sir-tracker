import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum SirType { service, student, sales }

enum SirStatus { pending, inProgress, onHold, resolved }

enum SirPriority { low, medium, high }

extension SirTypeExt on SirType {
  String get key => name;

  IconData get icon {
    switch (this) {
      case SirType.service:
        return Icons.support_agent_rounded;
      case SirType.student:
        return Icons.school_rounded;
      case SirType.sales:
        return Icons.trending_up_rounded;
    }
  }

  Color get color {
    switch (this) {
      case SirType.service:
        return AppColors.serviceType;
      case SirType.student:
        return AppColors.studentType;
      case SirType.sales:
        return AppColors.salesType;
    }
  }

  static SirType fromKey(String? value) {
    return SirType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SirType.service,
    );
  }
}

extension SirStatusExt on SirStatus {
  String get key => name;

  IconData get icon {
    switch (this) {
      case SirStatus.pending:
        return Icons.schedule_rounded;
      case SirStatus.inProgress:
        return Icons.autorenew_rounded;
      case SirStatus.onHold:
        return Icons.pause_circle_outline_rounded;
      case SirStatus.resolved:
        return Icons.check_circle_rounded;
    }
  }

  Color get color {
    switch (this) {
      case SirStatus.pending:
        return AppColors.pending;
      case SirStatus.inProgress:
        return AppColors.inProgress;
      case SirStatus.onHold:
        return AppColors.onHold;
      case SirStatus.resolved:
        return AppColors.resolved;
    }
  }

  static SirStatus fromKey(String? value) {
    return SirStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SirStatus.pending,
    );
  }
}

extension SirPriorityExt on SirPriority {
  String get key => name;

  int get rank {
    switch (this) {
      case SirPriority.high:
        return 3;
      case SirPriority.medium:
        return 2;
      case SirPriority.low:
        return 1;
    }
  }

  Color get color {
    switch (this) {
      case SirPriority.low:
        return AppColors.lowPriority;
      case SirPriority.medium:
        return AppColors.mediumPriority;
      case SirPriority.high:
        return AppColors.highPriority;
    }
  }

  static SirPriority fromKey(String? value) {
    return SirPriority.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SirPriority.medium,
    );
  }
}

class ActivityNote {
  final String id;
  final String message;
  final DateTime timestamp;
  final String? author;

  const ActivityNote({
    required this.id,
    required this.message,
    required this.timestamp,
    this.author,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'message': message,
        'timestamp': timestamp.toIso8601String(),
        'author': author,
      };

  factory ActivityNote.fromJson(Map<String, dynamic> json) => ActivityNote(
        id: json['id'] as String? ?? '',
        message: json['message'] as String? ?? '',
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
        author: json['author'] as String?,
      );
}

class SirRequest {
  final String id;
  final String title;
  final String description;
  final SirType type;
  final SirStatus status;
  final SirPriority priority;
  final String requesterName;
  final String contactPhone;
  final String emailOrRef;
  final String assignedTo;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? dueDate;
  final List<ActivityNote> notes;

  const SirRequest({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.status,
    required this.priority,
    required this.requesterName,
    required this.contactPhone,
    this.emailOrRef = '',
    this.assignedTo = '',
    required this.createdAt,
    required this.updatedAt,
    this.dueDate,
    this.notes = const [],
  });

  bool get isOverdue {
    if (dueDate == null || status == SirStatus.resolved) return false;
    final now = DateTime.now();
    final endOfDue = DateTime(dueDate!.year, dueDate!.month, dueDate!.day, 23, 59, 59);
    return now.isAfter(endOfDue);
  }

  SirRequest copyWith({
    String? id,
    String? title,
    String? description,
    SirType? type,
    SirStatus? status,
    SirPriority? priority,
    String? requesterName,
    String? contactPhone,
    String? emailOrRef,
    String? assignedTo,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? dueDate,
    bool clearDueDate = false,
    List<ActivityNote>? notes,
  }) {
    return SirRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      requesterName: requesterName ?? this.requesterName,
      contactPhone: contactPhone ?? this.contactPhone,
      emailOrRef: emailOrRef ?? this.emailOrRef,
      assignedTo: assignedTo ?? this.assignedTo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'type': type.key,
        'status': status.key,
        'priority': priority.key,
        'requesterName': requesterName,
        'contactPhone': contactPhone,
        'emailOrRef': emailOrRef,
        'assignedTo': assignedTo,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'dueDate': dueDate?.toIso8601String(),
        'notes': notes.map((n) => n.toJson()).toList(),
      };

  factory SirRequest.fromJson(Map<String, dynamic> json) => SirRequest(
        id: json['id'] as String? ?? 'SIR-0000',
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        type: SirTypeExt.fromKey(json['type'] as String?),
        status: SirStatusExt.fromKey(json['status'] as String?),
        priority: SirPriorityExt.fromKey(json['priority'] as String?),
        requesterName: json['requesterName'] as String? ?? '',
        contactPhone: json['contactPhone'] as String? ?? '',
        emailOrRef: json['emailOrRef'] as String? ?? '',
        assignedTo: json['assignedTo'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
        dueDate: json['dueDate'] != null ? DateTime.tryParse(json['dueDate'] as String) : null,
        notes: (json['notes'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(ActivityNote.fromJson)
            .toList(),
      );
}
