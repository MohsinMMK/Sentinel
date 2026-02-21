import 'package:flutter/material.dart';
import 'shift.dart' show Shift;

class Colleague {
  final String id;
  final String name;
  final String initials;
  final Color backgroundColor;
  final Color textColor;

  Colleague({
    required this.id,
    required this.name,
    required this.initials,
    required this.backgroundColor,
    required this.textColor,
  });
}

class SwapRequest {
  final String id;
  final SwapRequestType type;
  final Colleague colleague;
  final Shift shift;
  final SwapRequestStatus status;

  SwapRequest({
    required this.id,
    required this.type,
    required this.colleague,
    required this.shift,
    this.status = SwapRequestStatus.pending,
  });

  SwapRequest copyWith({
    String? id,
    SwapRequestType? type,
    Colleague? colleague,
    Shift? shift,
    SwapRequestStatus? status,
  }) {
    return SwapRequest(
      id: id ?? this.id,
      type: type ?? this.type,
      colleague: colleague ?? this.colleague,
      shift: shift ?? this.shift,
      status: status ?? this.status,
    );
  }
}

enum SwapRequestType { incoming, outgoing }

enum SwapRequestStatus { pending, approved, declined }

extension SwapRequestStatusExtension on SwapRequestStatus {
  String get displayName {
    switch (this) {
      case SwapRequestStatus.pending:
        return 'Pending';
      case SwapRequestStatus.approved:
        return 'Approved';
      case SwapRequestStatus.declined:
        return 'Declined';
    }
  }
}
