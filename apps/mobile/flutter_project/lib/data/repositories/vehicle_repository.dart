import '../models/rfid_model.dart';
import '../models/vehicle_model.dart';

abstract class VehicleRepository {
  Future<List<VehicleModel>> getMyVehicles();

  /// RULES-01: [plate] MUST be omitted / null when [vehicleType] == 'motorcycle'.
  Future<VehicleModel> registerVehicle({
    required String vehicleType,
    String? plate,
    String? make,
    String? model,
    String? color,
    VehicleDocumentModel? document,
  });

  Future<VehicleModel> updatePendingVehicle({
    required String vehicleId,
    String? vehicleType,
    String? plate,
    String? make,
    String? model,
    String? color,
    VehicleDocumentModel? document,
  });

  Future<VehicleModel> requestVehicleRemoval(String vehicleId);

  Future<RfidOverviewModel> getMyRfid();

  Future<RfidRequestModel> requestRfidLink({
    required String vehicleId,
    String? note,
  });

  Future<RfidRequestModel> reportRfidIssue({
    required String credentialId,
    required String kind, // 'lost' | 'damaged'
    String? note,
  });
}
