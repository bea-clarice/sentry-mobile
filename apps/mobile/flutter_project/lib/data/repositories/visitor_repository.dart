import '../models/user_model.dart';
import '../models/vehicle_model.dart';
import '../models/visitor_pass_model.dart';

abstract class VisitorRepository {
  Future<String> registerGuest({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? organization,
  });

  Future<GuestProfileModel> getGuestProfile();

  Future<GuestProfileModel> updateGuestProfile({
    String? fullName,
    String? phone,
    String? organization,
  });

  Future<GuestParkingAccessModel> getGuestParkingAccess();

  Future<List<VehicleModel>> getGuestVehicles();

  Future<List<VehicleModel>> addGuestVehicle({
    required String vehicleType,
    required String plate,
    String? details,
  });

  Future<List<VehicleModel>> removeGuestVehicle(String vehicleId);

  Future<List<GuestVisitModel>> getGuestVisits({
    int limit = 25,
    int offset = 0,
  });

  Future<GuestVisitModel> createGuestVisit({
    required String requestId,
    required String visitDate,
    required DateTime arrivalAt,
    required DateTime departureAt,
    required String purpose,
    required String host,
    required bool withVehicle,
    GuestVisitVehicleInfo? vehicle,
    String? vehicleId,
  });

  Future<GuestVisitModel> getGuestVisitDetail(String visitId);

  Future<GuestVisitModel> editGuestVisit({
    required String visitId,
    required String visitDate,
    required DateTime arrivalAt,
    required DateTime departureAt,
    required String purpose,
    required String host,
    required bool withVehicle,
    GuestVisitVehicleInfo? vehicle,
    String? vehicleId,
  });

  Future<GuestVisitModel> cancelGuestVisit(String visitId);

  Future<VisitorPassModel> getVisitPass(String visitId);

  List<String> getCampusBuildings();
}
