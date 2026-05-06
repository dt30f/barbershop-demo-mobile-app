import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_config.dart';
import 'models.dart';

class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Uri _uri(String path, [Map<String, String>? query]) {
    return Uri.parse('${AppConfig.apiBaseUrl}$path').replace(queryParameters: query);
  }

  Map<String, String> _headers({String? accessToken}) {
    return {
      'content-type': 'application/json',
      'x-salon-id': AppConfig.salonId,
      if (accessToken != null) 'authorization': 'Bearer $accessToken',
    };
  }

  Future<dynamic> _decode(http.Response response) async {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return null;
      }

      return jsonDecode(response.body);
    }

    String message = 'Doslo je do greske pri komunikaciji sa serverom.';
    if (response.body.isNotEmpty) {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic> && body['message'] is String) {
        message = body['message'] as String;
      }
    }

    throw ApiException(message);
  }

  Future<CustomerSession> loginCustomer({
    required String phoneNumber,
    String? firstName,
    String? lastName,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/auth/customer/login'),
      headers: _headers(),
      body: jsonEncode({
        'phoneNumber': phoneNumber,
        if (firstName != null && firstName.trim().isNotEmpty) 'firstName': firstName.trim(),
        if (lastName != null && lastName.trim().isNotEmpty) 'lastName': lastName.trim(),
      }),
    );

    return CustomerSession.fromJson(
      await _decode(response) as Map<String, dynamic>,
    );
  }

  Future<void> logoutCustomer(String refreshToken) async {
    final response = await _client.post(
      _uri('/api/v1/auth/customer/logout'),
      headers: _headers(),
      body: jsonEncode({'refreshToken': refreshToken}),
    );

    await _decode(response);
  }

  Future<List<PublicBarberSummary>> getPublicBarbers() async {
    final response = await _client.get(
      _uri('/api/v1/public/barbers'),
      headers: _headers(),
    );

    final data = await _decode(response) as List<dynamic>;
    return data
        .map((item) => PublicBarberSummary.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<PublicBarberDetail> getPublicBarberDetail(String barberId) async {
    final response = await _client.get(
      _uri('/api/v1/public/barbers/$barberId'),
      headers: _headers(),
    );

    return PublicBarberDetail.fromJson(
      await _decode(response) as Map<String, dynamic>,
    );
  }

  Future<SalonContact> getSalonContact() async {
    final response = await _client.get(
      _uri('/api/v1/public/salon'),
      headers: _headers(),
    );

    return SalonContact.fromJson(
      await _decode(response) as Map<String, dynamic>,
    );
  }

  Future<AvailabilityResult> getBarberAvailability({
    required String barberId,
    required String barberServiceId,
    required String date,
  }) async {
    final response = await _client.get(
      _uri(
        '/api/v1/public/barbers/$barberId/availability',
        {
          'date': date,
          'barberServiceId': barberServiceId,
        },
      ),
      headers: _headers(),
    );

    return AvailabilityResult.fromJson(
      await _decode(response) as Map<String, dynamic>,
    );
  }

  Future<List<CustomerAppointment>> getMyAppointments(String accessToken) async {
    final response = await _client.get(
      _uri('/api/v1/customer/appointments'),
      headers: _headers(accessToken: accessToken),
    );

    final data = await _decode(response) as List<dynamic>;
    return data
        .map((item) => CustomerAppointment.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> createAppointment({
    required String accessToken,
    required String barberId,
    required String barberServiceId,
    required String startAt,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/customer/appointments'),
      headers: _headers(accessToken: accessToken),
      body: jsonEncode({
        'barberId': barberId,
        'barberServiceId': barberServiceId,
        'startAt': startAt,
      }),
    );

    await _decode(response);
  }

  Future<void> cancelAppointment({
    required String accessToken,
    required String appointmentId,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/customer/appointments/$appointmentId/cancel'),
      headers: _headers(accessToken: accessToken),
    );

    await _decode(response);
  }
}
