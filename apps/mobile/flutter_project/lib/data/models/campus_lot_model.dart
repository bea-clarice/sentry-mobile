class CampusLotModel {
  const CampusLotModel({
    required this.id,
    required this.lotCode,
    required this.name,
    required this.officialName,
    required this.prefix,
    required this.kind,
    required this.status,
    this.mapState = 'available',
    this.message,
    required this.total,
    required this.totalCar,
    required this.totalMotorcycle,
    required this.availableCar,
    required this.availableMotorcycle,
    required this.free,
    this.held = 0,
    this.assigned = 0,
    this.reserved = 0,
    this.occupied = 0,
    this.unknown = 0,
    this.maintenance = 0,
    required this.distanceToCeafa,
    this.isAssigned = false,
    this.hasCamera = true,
    this.isOverflow = false,
  });

  final int id;
  final String lotCode; // 'B1'..'B5'
  final String name;
  final String officialName;
  final String prefix;
  final String kind; // 'sensed' | 'overflow'
  final String status; // 'open' | 'closed' | 'standby'
  final String mapState; // 'available' | 'unavailable'
  final String? message;
  final int total;
  final int totalCar;
  final int totalMotorcycle;
  final int availableCar;
  final int availableMotorcycle;
  final int free;
  final int held;
  final int assigned;
  final int reserved;
  final int occupied;
  final int unknown;
  final int maintenance;
  final String distanceToCeafa;
  final bool isAssigned;
  final bool hasCamera;
  final bool isOverflow;

  static int _indexForLotCode(String code) {
    switch (code.toUpperCase()) {
      case 'B1':
        return 0;
      case 'B2':
        return 1;
      case 'B3':
        return 2;
      case 'B4':
        return 3;
      case 'B5':
        return 4;
      default:
        return 0;
    }
  }

  static String _officialNameForCode(String code, String fallbackName) {
    switch (code.toUpperCase()) {
      case 'B1':
        return 'Lot B1 · College of Engineering Technology';
      case 'B2':
        return 'Lot B2 · STEER Hub';
      case 'B3':
        return 'Lot B3 · Sparta Gym';
      case 'B4':
        return 'Lot B4 · Albert Einstein Building';
      case 'B5':
        return 'Lot B5 · Overflow Parking';
      default:
        return fallbackName;
    }
  }

  static String _distanceForCode(String code) {
    switch (code.toUpperCase()) {
      case 'B1':
        return '60 m';
      case 'B2':
        return '120 m';
      case 'B3':
        return '45 m';
      case 'B4':
        return '95 m';
      case 'B5':
        return '280 m';
      default:
        return '100 m';
    }
  }

  factory CampusLotModel.fromAvailabilityJson(Map<String, dynamic> json) {
    final code = (json['lot_code'] as String? ?? 'B1').toUpperCase();
    final name = json['name'] as String? ?? 'Lot $code';
    final kind = json['kind'] as String? ?? (code == 'B5' ? 'overflow' : 'sensed');
    final availCar = (json['available_car'] as num?)?.toInt() ?? 0;
    final availMoto = (json['available_motorcycle'] as num?)?.toInt() ?? 0;

    return CampusLotModel(
      id: _indexForLotCode(code),
      lotCode: code,
      name: name.toUpperCase(),
      officialName: _officialNameForCode(code, name),
      prefix: code,
      kind: kind,
      status: json['status'] as String? ?? 'open',
      mapState: kind == 'overflow' ? 'unavailable' : 'available',
      total: (json['total'] as num?)?.toInt() ?? 0,
      totalCar: (json['total_car'] as num?)?.toInt() ?? 0,
      totalMotorcycle: (json['total_motorcycle'] as num?)?.toInt() ?? 0,
      availableCar: availCar,
      availableMotorcycle: availMoto,
      free: availCar + availMoto,
      held: (json['held'] as num?)?.toInt() ?? 0,
      assigned: (json['assigned'] as num?)?.toInt() ?? 0,
      reserved: (json['reserved'] as num?)?.toInt() ?? 0,
      occupied: (json['occupied'] as num?)?.toInt() ?? 0,
      unknown: (json['unknown'] as num?)?.toInt() ?? 0,
      maintenance: (json['maintenance'] as num?)?.toInt() ?? 0,
      distanceToCeafa: _distanceForCode(code),
      hasCamera: kind == 'sensed',
      isOverflow: kind == 'overflow' || code == 'B5',
    );
  }

  factory CampusLotModel.fromMapSummaryJson(Map<String, dynamic> json) {
    final code = (json['lot_code'] as String? ?? 'B1').toUpperCase();
    final name = json['name'] as String? ?? 'Lot $code';
    final kind = json['kind'] as String? ?? (code == 'B5' ? 'overflow' : 'sensed');
    final avail = (json['available'] as num?)?.toInt() ?? 0;
    final total = (json['total'] as num?)?.toInt() ?? 0;

    return CampusLotModel(
      id: _indexForLotCode(code),
      lotCode: code,
      name: name.toUpperCase(),
      officialName: _officialNameForCode(code, name),
      prefix: code,
      kind: kind,
      status: json['status'] as String? ?? 'open',
      mapState: json['map'] as String? ?? 'available',
      message: json['message'] as String?,
      total: total,
      totalCar: total,
      totalMotorcycle: 0,
      availableCar: avail,
      availableMotorcycle: 0,
      free: avail,
      occupied: (json['occupied'] as num?)?.toInt() ?? 0,
      unknown: (json['unknown'] as num?)?.toInt() ?? 0,
      distanceToCeafa: _distanceForCode(code),
      hasCamera: kind == 'sensed',
      isOverflow: kind == 'overflow' || code == 'B5',
    );
  }
}
