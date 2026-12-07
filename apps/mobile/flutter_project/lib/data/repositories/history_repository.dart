import '../models/gate_log_model.dart';

abstract class HistoryRepository {
  Future<List<GateLogModel>> getGateLogs({
    String? vehicleId,
    String? lot,
    String? result,
    String? direction,
    DateTime? from,
    DateTime? to,
    int limit = 25,
    int offset = 0,
  });

  Future<GateLogModel> getAttemptDetail(String attemptId);
}
