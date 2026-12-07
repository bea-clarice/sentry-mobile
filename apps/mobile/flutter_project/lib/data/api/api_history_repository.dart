import '../../core/network/sentry_api_client.dart';
import '../models/gate_log_model.dart';
import '../repositories/history_repository.dart';

class ApiHistoryRepository implements HistoryRepository {
  ApiHistoryRepository(this._client);

  final SentryApiClient _client;

  @override
  Future<List<GateLogModel>> getGateLogs({
    String? vehicleId,
    String? lot,
    String? result,
    String? direction,
    DateTime? from,
    DateTime? to,
    int limit = 25,
    int offset = 0,
  }) {
    return _client.get<List<GateLogModel>>(
      '/api/v1/me/history',
      (data) {
        final map = Map<String, dynamic>.from(data! as Map);
        final list = map['events'] as List<dynamic>? ?? const [];
        return list
            .whereType<Map>()
            .map((e) => GateLogModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      },
      queryParameters: {
        if (vehicleId != null && vehicleId != 'all') 'vehicle_id': vehicleId,
        'lot': ?lot,
        if (result != null && result != 'all') 'result': result,
        if (direction != null && direction != 'all') 'direction': direction,
        if (from != null) 'from': from.toUtc().toIso8601String(),
        if (to != null) 'to': to.toUtc().toIso8601String(),
        'limit': limit,
        'offset': offset,
      },
    );
  }

  @override
  Future<GateLogModel> getAttemptDetail(String attemptId) {
    return _client.get<GateLogModel>(
      '/api/v1/me/history/$attemptId',
      (data) => GateLogModel.fromJson(Map<String, dynamic>.from(data! as Map)),
    );
  }
}
