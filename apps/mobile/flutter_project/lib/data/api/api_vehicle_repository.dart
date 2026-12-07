import '../../core/network/sentry_api_client.dart';
import '../models/rfid_model.dart';
import '../models/vehicle_model.dart';
import '../repositories/vehicle_repository.dart';

class ApiVehicleRepository implements VehicleRepository {
  ApiVehicleRepository(this._client);

  final SentryApiClient _client;

  @override
  Future<List<VehicleModel>> getMyVehicles() {
    return _client.get<List<VehicleModel>>(
      '/api/v1/me/vehicles',
      (data) {
        final map = Map<String, dynamic>.from(data! as Map);
        final list = map['vehicles'] as List<dynamic>? ?? const [];
        return list
            .whereType<Map>()
            .map((e) => VehicleModel.fromMemberJson(Map<String, dynamic>.from(e)))
            .toList();
      },
    );
  }

  @override
  Future<VehicleModel> registerVehicle({
    required String vehicleType,
    String? plate,
    String? make,
    String? model,
    String? color,
    VehicleDocumentModel? document,
  }) {
    final isMoto = vehicleType == 'motorcycle';
    return _client.post<VehicleModel>(
      '/api/v1/me/vehicles',
      (data) => VehicleModel.fromMemberJson(Map<String, dynamic>.from(data! as Map)),
      body: {
        'vehicle_type': vehicleType,
        // RULES-01: never send plate for member motorcycles
        if (!isMoto && plate != null && plate.trim().isNotEmpty)
          'plate': plate.trim(),
        if (make != null && make.trim().isNotEmpty) 'make': make.trim(),
        if (model != null && model.trim().isNotEmpty) 'model': model.trim(),
        if (color != null && color.trim().isNotEmpty) 'color': color.trim(),
        if (document != null) 'document': document.toJson(),
      },
    );
  }

  @override
  Future<VehicleModel> updatePendingVehicle({
    required String vehicleId,
    String? vehicleType,
    String? plate,
    String? make,
    String? model,
    String? color,
    VehicleDocumentModel? document,
  }) {
    final isMoto = vehicleType == 'motorcycle';
    return _client.post<VehicleModel>(
      '/api/v1/me/vehicles/$vehicleId/update',
      (data) => VehicleModel.fromMemberJson(Map<String, dynamic>.from(data! as Map)),
      body: {
        'vehicle_type': ?vehicleType,
        if (!isMoto && plate != null && plate.trim().isNotEmpty)
          'plate': plate.trim(),
        if (make != null && make.trim().isNotEmpty) 'make': make.trim(),
        if (model != null && model.trim().isNotEmpty) 'model': model.trim(),
        if (color != null && color.trim().isNotEmpty) 'color': color.trim(),
        if (document != null) 'document': document.toJson(),
      },
    );
  }

  @override
  Future<VehicleModel> requestVehicleRemoval(String vehicleId) {
    return _client.post<VehicleModel>(
      '/api/v1/me/vehicles/$vehicleId/removal-request',
      (data) => VehicleModel.fromMemberJson(Map<String, dynamic>.from(data! as Map)),
      body: const <String, dynamic>{},
    );
  }

  @override
  Future<RfidOverviewModel> getMyRfid() {
    return _client.get<RfidOverviewModel>(
      '/api/v1/me/rfid',
      (data) => RfidOverviewModel.fromJson(Map<String, dynamic>.from(data! as Map)),
    );
  }

  @override
  Future<RfidRequestModel> requestRfidLink({
    required String vehicleId,
    String? note,
  }) {
    return _client.post<RfidRequestModel>(
      '/api/v1/me/rfid/link-request',
      (data) => RfidRequestModel.fromJson(Map<String, dynamic>.from(data! as Map)),
      body: {
        'vehicle_id': vehicleId,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      },
    );
  }

  @override
  Future<RfidRequestModel> reportRfidIssue({
    required String credentialId,
    required String kind,
    String? note,
  }) {
    return _client.post<RfidRequestModel>(
      '/api/v1/me/rfid/$credentialId/report',
      (data) {
        final map = Map<String, dynamic>.from(data! as Map);
        return RfidRequestModel.fromJson(
          Map<String, dynamic>.from(map['request'] as Map),
        );
      },
      body: {
        'kind': kind,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      },
    );
  }
}
