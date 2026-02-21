import 'package:flutter/material.dart';
import 'shift.dart' show Shift;

class Colleague {
  final String id;
  final String name;
  final String initials;
  final Color backgroundColor;
  final Color textColor;
  final String? avatarUrl;
  final String availabilityStatus; // 'available', 'on_shift', 'off_duty', 'unavailable'
  final String? contactNumber;
  final String role;

  Colleague({
    required this.id,
    required this.name,
    required this.initials,
    required this.backgroundColor,
    required this.textColor,
    this.avatarUrl,
    this.availabilityStatus = 'available',
    this.contactNumber,
    this.role = 'Guard',
  });

  Colleague copyWith({
    String? id,
    String? name,
    String? initials,
    Color? backgroundColor,
    Color? textColor,
    String? avatarUrl,
    String? availabilityStatus,
    String? contactNumber,
    String? role,
  }) {
    return Colleague(
      id: id ?? this.id,
      name: name ?? this.name,
      initials: initials ?? this.initials,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      textColor: textColor ?? this.textColor,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      contactNumber: contactNumber ?? this.contactNumber,
      role: role ?? this.role,
    );
  }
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
