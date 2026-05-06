class CustomerSession {
  const CustomerSession({
    required this.accessToken,
    required this.refreshToken,
    required this.customer,
  });

  final String accessToken;
  final String refreshToken;
  final CustomerProfile customer;

  factory CustomerSession.fromJson(Map<String, dynamic> json) {
    return CustomerSession(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      customer: CustomerProfile.fromJson(json['customer'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'customer': customer.toJson(),
    };
  }
}

class CustomerProfile {
  const CustomerProfile({
    required this.id,
    required this.phoneNumber,
    this.firstName,
    this.lastName,
  });

  final String id;
  final String phoneNumber;
  final String? firstName;
  final String? lastName;

  String get displayName {
    final fullName = [firstName, lastName]
        .whereType<String>()
        .where((value) => value.trim().isNotEmpty)
        .join(' ');
    return fullName.isEmpty ? phoneNumber : fullName;
  }

  factory CustomerProfile.fromJson(Map<String, dynamic> json) {
    return CustomerProfile(
      id: json['id'] as String,
      phoneNumber: json['phoneNumber'] as String,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phoneNumber': phoneNumber,
      'firstName': firstName,
      'lastName': lastName,
    };
  }
}

class PublicBarberSummary {
  const PublicBarberSummary({
    required this.id,
    required this.displayName,
    required this.activeServicesCount,
    this.level,
    this.bio,
    this.photoUrl,
  });

  final String id;
  final String displayName;
  final String? level;
  final String? bio;
  final String? photoUrl;
  final int activeServicesCount;

  factory PublicBarberSummary.fromJson(Map<String, dynamic> json) {
    return PublicBarberSummary(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      level: json['level'] as String?,
      bio: json['bio'] as String?,
      photoUrl: json['photoUrl'] as String?,
      activeServicesCount: (json['activeServicesCount'] as num).toInt(),
    );
  }
}

class PublicBarberDetail {
  const PublicBarberDetail({
    required this.id,
    required this.displayName,
    required this.services,
    this.level,
    this.bio,
    this.photoUrl,
  });

  final String id;
  final String displayName;
  final String? level;
  final String? bio;
  final String? photoUrl;
  final List<PublicBarberService> services;

  factory PublicBarberDetail.fromJson(Map<String, dynamic> json) {
    return PublicBarberDetail(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      level: json['level'] as String?,
      bio: json['bio'] as String?,
      photoUrl: json['photoUrl'] as String?,
      services: (json['services'] as List<dynamic>)
          .map((item) => PublicBarberService.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PublicBarberService {
  const PublicBarberService({
    required this.barberServiceId,
    required this.serviceId,
    required this.serviceName,
    required this.priceAmount,
    required this.currency,
    required this.durationMinutes,
    this.description,
  });

  final String barberServiceId;
  final String serviceId;
  final String serviceName;
  final String? description;
  final int priceAmount;
  final String currency;
  final int durationMinutes;

  factory PublicBarberService.fromJson(Map<String, dynamic> json) {
    return PublicBarberService(
      barberServiceId: json['barberServiceId'] as String,
      serviceId: json['serviceId'] as String,
      serviceName: json['serviceName'] as String,
      description: json['description'] as String?,
      priceAmount: (json['priceAmount'] as num).toInt(),
      currency: json['currency'] as String,
      durationMinutes: (json['durationMinutes'] as num).toInt(),
    );
  }
}

class AvailabilityResult {
  const AvailabilityResult({
    required this.date,
    required this.barberId,
    required this.barberServiceId,
    required this.barberAvailable,
    required this.slotGranularityMinutes,
    required this.serviceDurationMinutes,
    required this.slots,
    this.message,
  });

  final String date;
  final String barberId;
  final String barberServiceId;
  final bool barberAvailable;
  final String? message;
  final int slotGranularityMinutes;
  final int serviceDurationMinutes;
  final List<AvailabilitySlot> slots;

  factory AvailabilityResult.fromJson(Map<String, dynamic> json) {
    return AvailabilityResult(
      date: json['date'] as String,
      barberId: json['barberId'] as String,
      barberServiceId: json['barberServiceId'] as String,
      barberAvailable: json['barberAvailable'] as bool,
      message: json['message'] as String?,
      slotGranularityMinutes: (json['slotGranularityMinutes'] as num).toInt(),
      serviceDurationMinutes: (json['serviceDurationMinutes'] as num).toInt(),
      slots: (json['slots'] as List<dynamic>)
          .map((item) => AvailabilitySlot.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class AvailabilitySlot {
  const AvailabilitySlot({
    required this.startAt,
    required this.endAt,
  });

  final String startAt;
  final String endAt;

  factory AvailabilitySlot.fromJson(Map<String, dynamic> json) {
    return AvailabilitySlot(
      startAt: json['startAt'] as String,
      endAt: json['endAt'] as String,
    );
  }
}

class CustomerAppointment {
  const CustomerAppointment({
    required this.id,
    required this.status,
    required this.barberId,
    required this.barberName,
    required this.serviceId,
    required this.serviceName,
    required this.startAt,
    required this.endAt,
    required this.priceAmount,
    required this.currency,
    required this.canCancel,
  });

  final String id;
  final String status;
  final String barberId;
  final String barberName;
  final String serviceId;
  final String serviceName;
  final String startAt;
  final String endAt;
  final int priceAmount;
  final String currency;
  final bool canCancel;

  factory CustomerAppointment.fromJson(Map<String, dynamic> json) {
    return CustomerAppointment(
      id: json['id'] as String,
      status: json['status'] as String,
      barberId: json['barberId'] as String,
      barberName: json['barberName'] as String,
      serviceId: json['serviceId'] as String,
      serviceName: json['serviceName'] as String,
      startAt: json['startAt'] as String,
      endAt: json['endAt'] as String,
      priceAmount: (json['priceAmount'] as num).toInt(),
      currency: json['currency'] as String,
      canCancel: json['canCancel'] as bool,
    );
  }
}

class SalonContact {
  const SalonContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.timezone,
    required this.currency,
    required this.slotGranularityMinutes,
    required this.workingHours,
    this.brandName,
  });

  final String id;
  final String name;
  final String? brandName;
  final String phone;
  final String address;
  final String timezone;
  final String currency;
  final int slotGranularityMinutes;
  final List<WorkingHoursItem> workingHours;

  String get displayName => (brandName?.trim().isNotEmpty ?? false) ? brandName! : name;

  factory SalonContact.fromJson(Map<String, dynamic> json) {
    return SalonContact(
      id: json['id'] as String,
      name: json['name'] as String,
      brandName: json['brandName'] as String?,
      phone: json['phone'] as String,
      address: json['address'] as String,
      timezone: json['timezone'] as String,
      currency: json['currency'] as String,
      slotGranularityMinutes: (json['slotGranularityMinutes'] as num).toInt(),
      workingHours: (json['workingHours'] as List<dynamic>)
          .map((item) => WorkingHoursItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class WorkingHoursItem {
  const WorkingHoursItem({
    required this.dayOfWeek,
    required this.startTimeLocal,
    required this.endTimeLocal,
    required this.isActive,
  });

  final int dayOfWeek;
  final String startTimeLocal;
  final String endTimeLocal;
  final bool isActive;

  factory WorkingHoursItem.fromJson(Map<String, dynamic> json) {
    return WorkingHoursItem(
      dayOfWeek: (json['dayOfWeek'] as num).toInt(),
      startTimeLocal: json['startTimeLocal'] as String,
      endTimeLocal: json['endTimeLocal'] as String,
      isActive: json['isActive'] as bool,
    );
  }
}
