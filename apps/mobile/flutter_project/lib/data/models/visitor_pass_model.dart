enum GuestVisitStatus {
  pending,
  approved,
  rejected,
  cancelled;

  String get label {
    switch (this) {
      case GuestVisitStatus.pending:
        return 'Pending Review';
      case GuestVisitStatus.approved:
        return 'Approved';
      case GuestVisitStatus.rejected:
        return 'Rejected';
      case GuestVisitStatus.cancelled:
        return 'Cancelled';
    }
  }

  static GuestVisitStatus fromWire(String raw) {
    switch (raw.toLowerCase()) {
      case 'approved':
        return GuestVisitStatus.approved;
      case 'rejected':
        return GuestVisitStatus.rejected;
      case 'cancelled':
        return GuestVisitStatus.cancelled;
      default:
        return GuestVisitStatus.pending;
    }
  }
}

class GuestVisitVehicleInfo {
  const GuestVisitVehicleInfo({
    required this.vehicleType,
    required this.plate,
    this.details,
  });

  final String vehicleType; // 'car' | 'motorcycle'
  final String plate;
  final String? details;

  bool get isMotorcycle => vehicleType == 'motorcycle';

  Map<String, dynamic> toJson() => {
        'vehicle_type': vehicleType,
        'plate': plate,
        if (details != null && details!.isNotEmpty) 'details': details,
      };

  factory GuestVisitVehicleInfo.fromJson(Map<String, dynamic> json) {
    return GuestVisitVehicleInfo(
      vehicleType: json['vehicle_type'] as String? ?? 'car',
      plate: json['plate'] as String? ?? '',
      details: json['details'] as String?,
    );
  }
}

class GuestVisitHistoryEntry {
  const GuestVisitHistoryEntry({
    required this.at,
    required this.action,
    this.from,
    required this.to,
    this.reason,
  });

  final DateTime at;
  final String action;
  final String? from;
  final String to;
  final String? reason;

  factory GuestVisitHistoryEntry.fromJson(Map<String, dynamic> json) {
    return GuestVisitHistoryEntry(
      at: DateTime.parse(json['at'] as String),
      action: json['action'] as String? ?? '',
      from: json['from'] as String?,
      to: json['to'] as String? ?? '',
      reason: json['reason'] as String?,
    );
  }
}

class GuestVisitModel {
  const GuestVisitModel({
    required this.visitId,
    required this.status,
    required this.gateState,
    required this.visitDate,
    required this.arrivalAt,
    required this.departureAt,
    required this.validFrom,
    required this.validUntil,
    required this.purpose,
    required this.host,
    this.vehicle,
    this.decisionReason,
    this.decidedAt,
    this.enteredAt,
    this.leftAt,
    this.closedBy,
    required this.createdAt,
    required this.version,
    this.history = const [],
  });

  final String visitId;
  final GuestVisitStatus status;
  final String gateState; // not_entered | inside | exited
  final String visitDate; // YYYY-MM-DD
  final DateTime arrivalAt;
  final DateTime departureAt;
  final DateTime validFrom;
  final DateTime validUntil;
  final String purpose;
  final String host;
  final GuestVisitVehicleInfo? vehicle;
  final String? decisionReason;
  final DateTime? decidedAt;
  final DateTime? enteredAt;
  final DateTime? leftAt;
  final String? closedBy;
  final DateTime createdAt;
  final int version;
  final List<GuestVisitHistoryEntry> history;

  bool get withVehicle => vehicle != null;
  bool get canEdit => status == GuestVisitStatus.pending;
  bool get canCancel =>
      (status == GuestVisitStatus.pending ||
          status == GuestVisitStatus.approved) &&
      gateState == 'not_entered';

  String get timeWindowFormatted {
    String fmt(DateTime dt) {
      final l = dt.toLocal();
      final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
      final m = l.minute.toString().padLeft(2, '0');
      final ap = l.hour >= 12 ? 'PM' : 'AM';
      return '$h:$m $ap';
    }

    return '${fmt(arrivalAt)} – ${fmt(departureAt)}';
  }

  GuestVisitModel copyWith({
    GuestVisitStatus? status,
    String? gateState,
    String? visitDate,
    DateTime? arrivalAt,
    DateTime? departureAt,
    DateTime? validFrom,
    DateTime? validUntil,
    String? purpose,
    String? host,
    GuestVisitVehicleInfo? vehicle,
    bool clearVehicle = false,
    String? decisionReason,
    DateTime? decidedAt,
    int? version,
    List<GuestVisitHistoryEntry>? history,
  }) {
    return GuestVisitModel(
      visitId: visitId,
      status: status ?? this.status,
      gateState: gateState ?? this.gateState,
      visitDate: visitDate ?? this.visitDate,
      arrivalAt: arrivalAt ?? this.arrivalAt,
      departureAt: departureAt ?? this.departureAt,
      validFrom: validFrom ?? this.validFrom,
      validUntil: validUntil ?? this.validUntil,
      purpose: purpose ?? this.purpose,
      host: host ?? this.host,
      vehicle: clearVehicle ? null : (vehicle ?? this.vehicle),
      decisionReason: decisionReason ?? this.decisionReason,
      decidedAt: decidedAt ?? this.decidedAt,
      enteredAt: enteredAt,
      leftAt: leftAt,
      closedBy: closedBy,
      createdAt: createdAt,
      version: version ?? this.version,
      history: history ?? this.history,
    );
  }

  factory GuestVisitModel.fromJson(Map<String, dynamic> json) {
    final vRaw = json['vehicle'];
    final hRaw = json['history'] as List<dynamic>? ?? const [];
    return GuestVisitModel(
      visitId: json['visit_id'] as String,
      status: GuestVisitStatus.fromWire(json['status'] as String? ?? 'pending'),
      gateState: json['gate_state'] as String? ?? 'not_entered',
      visitDate: json['visit_date'] as String? ?? '',
      arrivalAt: DateTime.parse(json['arrival_at'] as String),
      departureAt: DateTime.parse(json['departure_at'] as String),
      validFrom: DateTime.parse(json['valid_from'] as String),
      validUntil: DateTime.parse(json['valid_until'] as String),
      purpose: json['purpose'] as String? ?? '',
      host: json['host'] as String? ?? '',
      vehicle: vRaw is Map
          ? GuestVisitVehicleInfo.fromJson(Map<String, dynamic>.from(vRaw))
          : null,
      decisionReason: json['decision_reason'] as String?,
      decidedAt: _tryParse(json['decided_at']),
      enteredAt: _tryParse(json['entered_at']),
      leftAt: _tryParse(json['left_at']),
      closedBy: json['closed_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      version: (json['version'] as num?)?.toInt() ?? 1,
      history: hRaw
          .whereType<Map>()
          .map((e) => GuestVisitHistoryEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  static DateTime? _tryParse(Object? raw) =>
      raw is String ? DateTime.tryParse(raw) : null;
}

class GuestParkingAccessModel {
  const GuestParkingAccessModel({
    required this.available,
    required this.date,
    required this.timezone,
    this.visitId,
    this.reason,
  });

  final bool available;
  final String date;
  final String timezone;
  final String? visitId;
  final String? reason;

  factory GuestParkingAccessModel.fromJson(Map<String, dynamic> json) {
    return GuestParkingAccessModel(
      available: json['available'] as bool? ?? false,
      date: json['date'] as String? ?? '',
      timezone: json['timezone'] as String? ?? 'Asia/Manila',
      visitId: json['visit_id'] as String?,
      reason: json['reason'] as String?,
    );
  }
}

class VisitorPassModel {
  const VisitorPassModel({
    required this.visitId,
    required this.code,
    required this.qrPayload,
    required this.codeFormat,
    required this.guestName,
    required this.visitDate,
    required this.arrivalAt,
    required this.departureAt,
    required this.validFrom,
    required this.validUntil,
    this.vehicle,
    required this.status,
    required this.gateState,
    this.host = '',
    this.purpose = '',
  });

  final String visitId;
  final String code; // e.g. BSUAL-0000
  final String qrPayload;
  final String codeFormat; // 'v2'
  final String guestName;
  final String visitDate;
  final DateTime arrivalAt;
  final DateTime departureAt;
  final DateTime validFrom;
  final DateTime validUntil;
  final GuestVisitVehicleInfo? vehicle;
  final GuestVisitStatus status;
  final String gateState;
  final String host;
  final String purpose;

  bool get isAdmitted => gateState == 'inside';
  String get validWindow {
    String fmt(DateTime dt) {
      final l = dt.toLocal();
      final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
      final m = l.minute.toString().padLeft(2, '0');
      final ap = l.hour >= 12 ? 'PM' : 'AM';
      return '$h:$m $ap';
    }

    return '${fmt(validFrom)} – ${fmt(validUntil)}';
  }

  factory VisitorPassModel.fromJson(
    Map<String, dynamic> json, {
    String visitId = '',
    String host = '',
    String purpose = '',
  }) {
    final vRaw = json['vehicle'];
    return VisitorPassModel(
      visitId: visitId,
      code: json['code'] as String? ?? '',
      qrPayload: json['qr_payload'] as String? ?? json['code'] as String? ?? '',
      codeFormat: json['code_format'] as String? ?? 'v2',
      guestName: json['guest_name'] as String? ?? 'Guest',
      visitDate: json['visit_date'] as String? ?? '',
      arrivalAt: DateTime.parse(json['arrival_at'] as String),
      departureAt: DateTime.parse(json['departure_at'] as String),
      validFrom: DateTime.parse(json['valid_from'] as String),
      validUntil: DateTime.parse(json['valid_until'] as String),
      vehicle: vRaw is Map
          ? GuestVisitVehicleInfo.fromJson(Map<String, dynamic>.from(vRaw))
          : null,
      status: GuestVisitStatus.fromWire(json['status'] as String? ?? 'approved'),
      gateState: json['gate_state'] as String? ?? 'not_entered',
      host: host,
      purpose: purpose,
    );
  }
}
