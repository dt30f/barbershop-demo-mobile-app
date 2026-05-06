import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../core/models.dart';
import '../core/session_storage.dart';

class AppController extends ChangeNotifier {
  AppController({
    required ApiClient apiClient,
    required SessionStorage sessionStorage,
  })  : _apiClient = apiClient,
        _sessionStorage = sessionStorage;

  final ApiClient _apiClient;
  final SessionStorage _sessionStorage;

  bool isBootstrapping = true;
  bool isBusy = false;
  String? errorMessage;
  CustomerSession? session;
  List<PublicBarberSummary> barbers = const [];
  List<CustomerAppointment> bookings = const [];
  SalonContact? salonContact;

  bool get isAuthenticated => session != null;

  Future<void> bootstrap() async {
    isBootstrapping = true;
    notifyListeners();

    try {
      session = await _sessionStorage.readSession();
      await Future.wait([
        loadHome(),
        if (session != null) loadBookings(),
      ]);
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isBootstrapping = false;
      notifyListeners();
    }
  }

  Future<void> loadHome() async {
    errorMessage = null;
    try {
      final results = await Future.wait([
        _apiClient.getPublicBarbers(),
        _apiClient.getSalonContact(),
      ]);
      barbers = results[0] as List<PublicBarberSummary>;
      salonContact = results[1] as SalonContact;
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      notifyListeners();
    }
  }

  Future<void> login({
    required String phoneNumber,
    String? firstName,
    String? lastName,
  }) async {
    if (phoneNumber.trim().isEmpty) {
      errorMessage = 'Unesi broj telefona da bi nastavio.';
      notifyListeners();
      return;
    }

    isBusy = true;
    errorMessage = null;
    notifyListeners();

    try {
      final nextSession = await _apiClient.loginCustomer(
        phoneNumber: phoneNumber,
        firstName: firstName,
        lastName: lastName,
      );
      session = nextSession;
      await _sessionStorage.writeSession(nextSession);
      errorMessage = null;
      await loadBookings();
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> loadBookings() async {
    if (session == null) {
      bookings = const [];
      notifyListeners();
      return;
    }

    try {
      bookings = await _apiClient.getMyAppointments(session!.accessToken);
      errorMessage = null;
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      notifyListeners();
    }
  }

  Future<PublicBarberDetail> loadBarberDetail(String barberId) {
    return _apiClient.getPublicBarberDetail(barberId);
  }

  Future<AvailabilityResult> loadAvailability({
    required String barberId,
    required String barberServiceId,
    required String date,
  }) {
    return _apiClient.getBarberAvailability(
      barberId: barberId,
      barberServiceId: barberServiceId,
      date: date,
    );
  }

  Future<String?> createAppointment({
    required String barberId,
    required String barberServiceId,
    required String startAt,
  }) async {
    if (session == null) {
      return 'Potrebno je da budes ulogovan da bi zakazao termin.';
    }

    try {
      await _apiClient.createAppointment(
        accessToken: session!.accessToken,
        barberId: barberId,
        barberServiceId: barberServiceId,
        startAt: startAt,
      );
      await loadBookings();
      errorMessage = null;
      return null;
    } catch (error) {
      return error.toString();
    }
  }

  Future<String?> cancelAppointment(String appointmentId) async {
    if (session == null) {
      return 'Potrebno je da budes ulogovan.';
    }

    try {
      await _apiClient.cancelAppointment(
        accessToken: session!.accessToken,
        appointmentId: appointmentId,
      );
      await loadBookings();
      errorMessage = null;
      return null;
    } catch (error) {
      return error.toString();
    }
  }

  Future<void> logout() async {
    final currentSession = session;
    session = null;
    bookings = const [];
    await _sessionStorage.writeSession(null);
    notifyListeners();

    if (currentSession == null) {
      return;
    }

    try {
      await _apiClient.logoutCustomer(currentSession.refreshToken);
    } catch (_) {
      return;
    }
  }
}
