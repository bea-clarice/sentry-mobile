import 'campus_lot_model.dart';
import 'parking_assignment_model.dart';

enum BayStatus {
  available,
  held,
  mine,
  occupied,
  unknown,
  maintenance,
  reserved;

  static BayStatus fromWire({
    required String status,
    required bool maintenance,
    required bool held,
    bool isMine = false,
  }) {
    if (isMine) return BayStatus.mine;
    if (maintenance) return BayStatus.maintenance;
    switch (status.toLowerCase()) {
      case 'available':
        return held ? BayStatus.held : BayStatus.available;
      case 'held':
        return BayStatus.held;
      case 'reserved':
        return BayStatus.reserved;
      case 'occupied':
        return BayStatus.occupied;
      case 'maintenance':
        return BayStatus.maintenance;
      default:
        return BayStatus.unknown;
    }
  }
}

class BaySlotModel {
  const BaySlotModel({
    required this.spaceCode,
    required this.code,
    required this.label,
    required this.lotPrefix,
    required this.status,
    this.isLeftColumn = true,
    this.vehicleColor = 'slate',
    this.vehicleMake,
    this.vehicleModel,
    this.vehicleBodyType,
    this.isMotorcycle = false,
    this.isPwd = false,
    this.category = 'standard',
    this.x = 0,
    this.y = 0,
    this.width = 50,
    this.height = 24,
    this.rotation = 0,
    this.cameraOffline = false,
    this.active = true,
    this.maintenance = false,
    this.held = false,
  });

  final String spaceCode; // e.g. B-P2-L1
  final String code; // slot_id e.g. L1, R10, M3
  final String label;
  final String lotPrefix;
  final BayStatus status;
  final bool isLeftColumn;
  final String vehicleColor;
  final String? vehicleMake;
  final String? vehicleModel;
  final String? vehicleBodyType;
  final bool isMotorcycle;
  final bool isPwd;
  final String category;
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation;
  final bool cameraOffline;
  final bool active;
  final bool maintenance;
  final bool held;

  String get displaySpaceCode =>
      ParkingAssignmentModel.formatSpaceCode(spaceCode, lotCode: lotPrefix);

  BaySlotModel copyWith({
    BayStatus? status,
    String? vehicleColor,
    String? vehicleMake,
    String? vehicleModel,
    String? vehicleBodyType,
    bool? isMotorcycle,
  }) {
    return BaySlotModel(
      spaceCode: spaceCode,
      code: code,
      label: label,
      lotPrefix: lotPrefix,
      status: status ?? this.status,
      isLeftColumn: isLeftColumn,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      vehicleMake: vehicleMake ?? this.vehicleMake,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleBodyType: vehicleBodyType ?? this.vehicleBodyType,
      isMotorcycle: isMotorcycle ?? this.isMotorcycle,
      isPwd: isPwd,
      category: category,
      x: x,
      y: y,
      width: width,
      height: height,
      rotation: rotation,
      cameraOffline: cameraOffline,
      active: active,
      maintenance: maintenance,
      held: held,
    );
  }

  String get compatibilityLabel =>
      isMotorcycle ? 'motorcycle_only' : 'car_only';

  factory BaySlotModel.fromMapSlotJson(
    Map<String, dynamic> json, {
    required String lotCode,
    String? assignedSpaceCode,
  }) {
    final spaceCode = json['space_code'] as String? ?? '';
    final slotId = json['slot_id'] as String? ?? json['label'] as String? ?? '';
    final kind = json['kind'] as String? ?? 'car';
    final compat = json['compatibility'] as String? ?? '';
    final isMoto = kind == 'motorcycle' || compat == 'motorcycle_only';
    final maint = json['maintenance'] as bool? ?? false;
    final held = json['held'] as bool? ?? false;
    final rawStatus = json['status'] as String? ?? 'unknown';
    final isMine =
        assignedSpaceCode != null && assignedSpaceCode == spaceCode;
    final resolvedStatus = BayStatus.fromWire(
      status: rawStatus,
      maintenance: maint,
      held: held,
      isMine: isMine,
    );
    final hasVehicle =
        resolvedStatus == BayStatus.occupied || resolvedStatus == BayStatus.mine;
    final vehRaw = json['vehicle'];
    final vehMap = vehRaw is Map ? Map<String, dynamic>.from(vehRaw) : null;
    final vMake = hasVehicle
        ? (vehMap?['make'] as String? ?? json['vehicle_make'] as String?)
        : null;
    final vModel = hasVehicle
        ? (vehMap?['model'] as String? ?? json['vehicle_model'] as String?)
        : null;
    final vColor = hasVehicle
        ? (vehMap?['color'] as String? ?? json['vehicle_color'] as String?)
        : null;
    final vBody = hasVehicle
        ? (vehMap?['body_type'] as String? ??
              json['vehicle_body_type'] as String?)
        : null;

    return BaySlotModel(
      spaceCode: spaceCode,
      code: slotId,
      label: json['label'] as String? ?? slotId,
      lotPrefix: lotCode,
      status: resolvedStatus,
      isLeftColumn: slotId.startsWith('L'),
      vehicleColor: vColor ?? 'slate',
      vehicleMake: vMake,
      vehicleModel: vModel,
      vehicleBodyType: vBody,
      isMotorcycle: isMoto,
      isPwd: json['pwd'] as bool? ?? false,
      category: json['category'] as String? ?? 'standard',
      x: (json['x'] as num?)?.toDouble() ?? 0,
      y: (json['y'] as num?)?.toDouble() ?? 0,
      width: (json['width'] as num?)?.toDouble() ?? (isMoto ? 26 : 50),
      height: (json['height'] as num?)?.toDouble() ?? (isMoto ? 14 : 24),
      rotation: (json['rotation'] as num?)?.toDouble() ?? 0,
      cameraOffline: json['camera_offline'] as bool? ?? false,
      active: json['active'] as bool? ?? true,
      maintenance: maint,
      held: held,
    );
  }
}

class LotMapModel {
  const LotMapModel({
    required this.lot,
    required this.width,
    required this.height,
    required this.unit,
    required this.slots,
  });

  final CampusLotModel lot;
  final double width;
  final double height;
  final String unit;
  final List<BaySlotModel> slots;

  factory LotMapModel.fromJson(
    Map<String, dynamic> json, {
    String? assignedSpaceCode,
  }) {
    final lot = CampusLotModel.fromMapSummaryJson(json);
    final rawSlots = json['slots'] as List<dynamic>? ?? const [];
    final slots = rawSlots
        .whereType<Map>()
        .map(
          (e) => BaySlotModel.fromMapSlotJson(
            Map<String, dynamic>.from(e),
            lotCode: lot.lotCode,
            assignedSpaceCode: assignedSpaceCode,
          ),
        )
        .toList();

    return LotMapModel(
      lot: lot,
      width: (json['width'] as num?)?.toDouble() ?? 260,
      height: (json['height'] as num?)?.toDouble() ?? 300,
      unit: json['unit'] as String? ?? '0.1 m',
      slots: slots,
    );
  }
}
