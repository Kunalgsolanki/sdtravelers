import 'flight_search_models.dart';

enum BookingLifecycleStatus {
  draft,
  travellerDetailsCompleted,
  review,
  paymentPending,
  paymentProcessing,
  paymentSuccess,
  paymentFailed,
  confirmed,
  completed,
  cancelled,
}

extension BookingLifecycleLabel on BookingLifecycleStatus {
  String get code => switch (this) {
    BookingLifecycleStatus.draft => 'DRAFT',
    BookingLifecycleStatus.travellerDetailsCompleted =>
      'TRAVELLER_DETAILS_COMPLETED',
    BookingLifecycleStatus.review => 'REVIEW',
    BookingLifecycleStatus.paymentPending => 'PAYMENT_PENDING',
    BookingLifecycleStatus.paymentProcessing => 'PAYMENT_PROCESSING',
    BookingLifecycleStatus.paymentSuccess => 'PAYMENT_SUCCESS',
    BookingLifecycleStatus.paymentFailed => 'PAYMENT_FAILED',
    BookingLifecycleStatus.confirmed => 'CONFIRMED',
    BookingLifecycleStatus.completed => 'COMPLETED',
    BookingLifecycleStatus.cancelled => 'CANCELLED',
  };

  static BookingLifecycleStatus fromCode(String? value) {
    return BookingLifecycleStatus.values.firstWhere(
      (s) => s.code == value,
      orElse: () => BookingLifecycleStatus.confirmed,
    );
  }
}

enum FareTier { saver, regular, premium }

extension FareTierDetails on FareTier {
  String get title => switch (this) {
    FareTier.saver => 'Your Selection',
    FareTier.regular => 'SD Regular',
    FareTier.premium => 'SD Premium',
  };

  int get extraPerPax => switch (this) {
    FareTier.saver => 0,
    FareTier.regular => 320,
    FareTier.premium => 950,
  };

  String get summary => switch (this) {
    FareTier.saver => 'Cabin 7 Kg · Check-in 15 Kg',
    FareTier.regular => 'Delay Protection · Free Standard Seat',
    FareTier.premium => 'Free Date Change · Priority Boarding',
  };
}

enum SeatPreference { autoAssigned, window, aisle, extraLegroom, preferred }

extension SeatPreferenceDetails on SeatPreference {
  String get label => switch (this) {
    SeatPreference.autoAssigned => 'Auto Assigned',
    SeatPreference.window => 'Window',
    SeatPreference.aisle => 'Aisle',
    SeatPreference.extraLegroom => 'Extra Legroom',
    SeatPreference.preferred => 'Preferred Seat',
  };

  int get pricePerPax => switch (this) {
    SeatPreference.autoAssigned => 0,
    SeatPreference.window => 250,
    SeatPreference.aisle => 200,
    SeatPreference.extraLegroom => 650,
    SeatPreference.preferred => 400,
  };
}

enum MealPreference { none, vegJuice, nonVegJuice, special }

extension MealPreferenceDetails on MealPreference {
  String get label => switch (this) {
    MealPreference.none => 'No Meal',
    MealPreference.vegJuice => 'Veg Meal + Juice',
    MealPreference.nonVegJuice => 'Non-Veg Meal + Juice',
    MealPreference.special => 'Special Meal',
  };

  int get pricePerPax => switch (this) {
    MealPreference.none => 0,
    MealPreference.vegJuice => 350,
    MealPreference.nonVegJuice => 390,
    MealPreference.special => 450,
  };
}

enum BaggagePreference { included, extra5Kg, extra10Kg, extra15Kg }

extension BaggagePreferenceDetails on BaggagePreference {
  String get label => switch (this) {
    BaggagePreference.included => 'Included Baggage',
    BaggagePreference.extra5Kg => 'Additional 5 KG',
    BaggagePreference.extra10Kg => 'Additional 10 KG',
    BaggagePreference.extra15Kg => 'Additional 15 KG',
  };

  int get price => switch (this) {
    BaggagePreference.included => 0,
    BaggagePreference.extra5Kg => 450,
    BaggagePreference.extra10Kg => 850,
    BaggagePreference.extra15Kg => 1200,
  };
}

enum PaymentMethodType { upi, card, netBanking, wallet }

extension PaymentMethodDetails on PaymentMethodType {
  String get label => switch (this) {
    PaymentMethodType.upi => 'UPI',
    PaymentMethodType.card => 'Credit / Debit Card',
    PaymentMethodType.netBanking => 'Net Banking',
    PaymentMethodType.wallet => 'Wallets',
  };
}

class BookingCoupon {
  const BookingCoupon({
    required this.code,
    required this.title,
    required this.description,
    this.flatDiscount = 0,
    this.percentDiscount = 0,
    this.maxDiscount = 0,
  });

  final String code;
  final String title;
  final String description;
  final int flatDiscount;
  final int percentDiscount;
  final int maxDiscount;

  int calculateDiscount(int subtotal) {
    if (flatDiscount > 0) return flatDiscount.clamp(0, subtotal);
    if (percentDiscount > 0) {
      final raw = (subtotal * percentDiscount / 100).round();
      final capped = maxDiscount > 0 && raw > maxDiscount ? maxDiscount : raw;
      return capped.clamp(0, subtotal);
    }
    return 0;
  }

  static const available = <BookingCoupon>[
    BookingCoupon(
      code: 'SAVE500',
      title: '₹500 OFF',
      description: 'Flat ₹500 instant discount on domestic flights',
      flatDiscount: 500,
    ),
    BookingCoupon(
      code: 'FLY1000',
      title: '₹1000 OFF',
      description: 'Flat ₹1,000 off on bookings above ₹5,500',
      flatDiscount: 1000,
    ),
    BookingCoupon(
      code: 'TRAVEL10',
      title: '10% OFF',
      description: '10% instant savings up to ₹1,200',
      percentDiscount: 10,
      maxDiscount: 1200,
    ),
    BookingCoupon(
      code: 'SDFLY500',
      title: '₹500 OFF',
      description: 'Exclusive SD Travelers member flight offer',
      flatDiscount: 500,
    ),
  ];
}

class TravellerDetails {
  const TravellerDetails({
    this.firstName = '',
    this.lastName = '',
    this.dateOfBirth = '',
    this.gender = 'Male',
    this.nationality = 'Indian',
    this.idType = 'Aadhaar / PAN',
    this.idNumber = '',
  });

  final String firstName;
  final String lastName;
  final String dateOfBirth;
  final String gender;
  final String nationality;
  final String idType;
  final String idNumber;

  String get fullName => '$firstName $lastName'.trim();

  bool get isValid =>
      firstName.trim().length >= 2 &&
      lastName.trim().isNotEmpty &&
      dateOfBirth.trim().isNotEmpty &&
      idNumber.trim().length >= 4;

  TravellerDetails copyWith({
    String? firstName,
    String? lastName,
    String? dateOfBirth,
    String? gender,
    String? nationality,
    String? idType,
    String? idNumber,
  }) {
    return TravellerDetails(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      nationality: nationality ?? this.nationality,
      idType: idType ?? this.idType,
      idNumber: idNumber ?? this.idNumber,
    );
  }

  Map<String, dynamic> toJson() => {
    'firstName': firstName,
    'lastName': lastName,
    'dateOfBirth': dateOfBirth,
    'gender': gender,
    'nationality': nationality,
    'idType': idType,
    'idNumber': idNumber,
  };

  factory TravellerDetails.fromJson(Map<String, dynamic> json) {
    return TravellerDetails(
      firstName: (json['firstName'] as String?) ?? '',
      lastName: (json['lastName'] as String?) ?? '',
      dateOfBirth: (json['dateOfBirth'] as String?) ?? '',
      gender: (json['gender'] as String?) ?? 'Male',
      nationality: (json['nationality'] as String?) ?? 'Indian',
      idType: (json['idType'] as String?) ?? 'Aadhaar / PAN',
      idNumber: (json['idNumber'] as String?) ?? '',
    );
  }
}

class BookingContactDetails {
  const BookingContactDetails({
    this.countryCode = '+91',
    this.mobileNumber = '',
    this.email = '',
    this.state = 'Gujarat',
    this.gstNumber = '',
  });

  final String countryCode;
  final String mobileNumber;
  final String email;
  final String state;
  final String gstNumber;

  bool get isValid {
    final digits = mobileNumber.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 10 &&
        email.trim().contains('@') &&
        email.trim().contains('.') &&
        state.trim().isNotEmpty;
  }

  String get maskedPhone {
    final digits = mobileNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return '$countryCode $mobileNumber';
    final tail = digits.substring(digits.length - 4);
    return '$countryCode ••••••$tail';
  }

  String get maskedEmail {
    final parts = email.trim().split('@');
    if (parts.length != 2 || parts.first.length < 2) return email;
    return '${parts.first.substring(0, 2)}•••@${parts.last}';
  }

  BookingContactDetails copyWith({
    String? countryCode,
    String? mobileNumber,
    String? email,
    String? state,
    String? gstNumber,
  }) {
    return BookingContactDetails(
      countryCode: countryCode ?? this.countryCode,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      email: email ?? this.email,
      state: state ?? this.state,
      gstNumber: gstNumber ?? this.gstNumber,
    );
  }

  Map<String, dynamic> toJson() => {
    'countryCode': countryCode,
    'mobileNumber': mobileNumber,
    'email': email,
    'state': state,
    'gstNumber': gstNumber,
  };

  factory BookingContactDetails.fromJson(Map<String, dynamic> json) {
    return BookingContactDetails(
      countryCode: (json['countryCode'] as String?) ?? '+91',
      mobileNumber: (json['mobileNumber'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      state: (json['state'] as String?) ?? 'Gujarat',
      gstNumber: (json['gstNumber'] as String?) ?? '',
    );
  }
}

class FareBreakdown {
  const FareBreakdown({
    required this.baseFare,
    required this.taxes,
    required this.seats,
    required this.meals,
    required this.baggage,
    required this.insurance,
    required this.discount,
    required this.total,
  });

  final int baseFare;
  final int taxes;
  final int seats;
  final int meals;
  final int baggage;
  final int insurance;
  final int discount;
  final int total;

  int get addOns => seats + meals + baggage + insurance;

  Map<String, dynamic> toJson() => {
    'baseFare': baseFare,
    'taxes': taxes,
    'seats': seats,
    'meals': meals,
    'baggage': baggage,
    'insurance': insurance,
    'addOns': addOns,
    'discount': discount,
    'total': total,
  };

  factory FareBreakdown.fromJson(Map<String, dynamic> json) {
    return FareBreakdown(
      baseFare: (json['baseFare'] as int?) ?? 0,
      taxes: (json['taxes'] as int?) ?? 0,
      seats: (json['seats'] as int?) ?? 0,
      meals: (json['meals'] as int?) ?? 0,
      baggage: (json['baggage'] as int?) ?? 0,
      insurance: (json['insurance'] as int?) ?? 0,
      discount: (json['discount'] as int?) ?? 0,
      total: (json['total'] as int?) ?? 0,
    );
  }
}

class BookedFlightSnapshot {
  const BookedFlightSnapshot({
    required this.airline,
    required this.flightNumber,
    required this.departure,
    required this.arrival,
    required this.originCode,
    required this.destinationCode,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.stops,
    required this.cabinClass,
    this.departureTerminal = 'Terminal 1D',
    this.arrivalTerminal = 'Terminal 2',
    this.aircraft = 'Airbus A320neo',
    this.refundable = 'Partially Refundable',
  });

  final String airline;
  final String flightNumber;
  final String departure;
  final String arrival;
  final String originCode;
  final String destinationCode;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final int stops;
  final String cabinClass;
  final String departureTerminal;
  final String arrivalTerminal;
  final String aircraft;
  final String refundable;

  factory BookedFlightSnapshot.fromOffer(
    FlightOffer offer, {
    required String originCity,
    required String destinationCity,
    required String cabinClass,
  }) {
    return BookedFlightSnapshot(
      airline: offer.airline,
      flightNumber: offer.flightNumber,
      departure: '$originCity (${offer.originCode})',
      arrival: '$destinationCity (${offer.destinationCode})',
      originCode: offer.originCode,
      destinationCode: offer.destinationCode,
      departureTime: offer.departureTime,
      arrivalTime: offer.arrivalTime,
      duration: offer.duration,
      stops: offer.stops,
      cabinClass: cabinClass,
    );
  }

  Map<String, dynamic> toJson() => {
    'airline': airline,
    'flightNumber': flightNumber,
    'departure': departure,
    'arrival': arrival,
    'originCode': originCode,
    'destinationCode': destinationCode,
    'departureTime': departureTime,
    'arrivalTime': arrivalTime,
    'duration': duration,
    'stops': stops,
    'cabinClass': cabinClass,
    'departureTerminal': departureTerminal,
    'arrivalTerminal': arrivalTerminal,
    'aircraft': aircraft,
    'refundable': refundable,
  };

  factory BookedFlightSnapshot.fromJson(Map<String, dynamic> json) {
    return BookedFlightSnapshot(
      airline: (json['airline'] as String?) ?? '',
      flightNumber: (json['flightNumber'] as String?) ?? '',
      departure: (json['departure'] as String?) ?? '',
      arrival: (json['arrival'] as String?) ?? '',
      originCode: (json['originCode'] as String?) ?? '',
      destinationCode: (json['destinationCode'] as String?) ?? '',
      departureTime: (json['departureTime'] as String?) ?? '',
      arrivalTime: (json['arrivalTime'] as String?) ?? '',
      duration: (json['duration'] as String?) ?? '',
      stops: (json['stops'] as int?) ?? 0,
      cabinClass: (json['cabinClass'] as String?) ?? 'Economy',
      departureTerminal:
          (json['departureTerminal'] as String?) ?? 'Terminal 1D',
      arrivalTerminal: (json['arrivalTerminal'] as String?) ?? 'Terminal 2',
      aircraft: (json['aircraft'] as String?) ?? 'Airbus A320neo',
      refundable: (json['refundable'] as String?) ?? 'Partially Refundable',
    );
  }
}

/// Safe payment receipt stored with the booking (never stores CVV or card numbers).
class BookingPaymentReceipt {
  const BookingPaymentReceipt({
    required this.method,
    required this.status,
    required this.transactionId,
  });

  final String method;
  final String status;
  final String transactionId;

  Map<String, dynamic> toJson() => {
    'method': method,
    'status': status,
    'transactionId': transactionId,
  };

  factory BookingPaymentReceipt.fromJson(Map<String, dynamic> json) {
    return BookingPaymentReceipt(
      method: (json['method'] as String?) ?? 'UPI',
      status: (json['status'] as String?) ?? 'SUCCESS',
      transactionId: (json['transactionId'] as String?) ?? '',
    );
  }
}

class FlightBookingRecord {
  const FlightBookingRecord({
    required this.id,
    required this.bookingId,
    required this.pnr,
    required this.status,
    required this.bookingDate,
    required this.travelDate,
    required this.flight,
    required this.travellers,
    required this.contactDetails,
    required this.seats,
    required this.meals,
    required this.baggage,
    required this.fareBreakdown,
    required this.payment,
    this.insuranceIncluded = false,
    this.couponCode,
  });

  final String id;
  final String bookingId;
  final String pnr;
  final BookingLifecycleStatus status;
  final String bookingDate;
  final String travelDate;
  final BookedFlightSnapshot flight;
  final List<TravellerDetails> travellers;
  final BookingContactDetails contactDetails;
  final List<String> seats;
  final List<String> meals;
  final List<String> baggage;
  final FareBreakdown fareBreakdown;
  final BookingPaymentReceipt payment;
  final bool insuranceIncluded;
  final String? couponCode;

  FlightBookingRecord copyWith({
    BookingLifecycleStatus? status,
    String? travelDate,
  }) {
    return FlightBookingRecord(
      id: id,
      bookingId: bookingId,
      pnr: pnr,
      status: status ?? this.status,
      bookingDate: bookingDate,
      travelDate: travelDate ?? this.travelDate,
      flight: flight,
      travellers: travellers,
      contactDetails: contactDetails,
      seats: seats,
      meals: meals,
      baggage: baggage,
      fareBreakdown: fareBreakdown,
      payment: payment,
      insuranceIncluded: insuranceIncluded,
      couponCode: couponCode,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookingId': bookingId,
    'pnr': pnr,
    'status': status.code,
    'bookingDate': bookingDate,
    'travelDate': travelDate,
    'flight': flight.toJson(),
    'travellers': travellers.map((t) => t.toJson()).toList(),
    'contactDetails': contactDetails.toJson(),
    'seats': seats,
    'meals': meals,
    'baggage': baggage,
    'fareBreakdown': fareBreakdown.toJson(),
    'payment': payment.toJson(),
    'insuranceIncluded': insuranceIncluded,
    'couponCode': couponCode,
  };

  factory FlightBookingRecord.fromJson(Map<String, dynamic> json) {
    return FlightBookingRecord(
      id: (json['id'] as String?) ?? '',
      bookingId: (json['bookingId'] as String?) ?? '',
      pnr: (json['pnr'] as String?) ?? '',
      status: BookingLifecycleLabel.fromCode(json['status'] as String?),
      bookingDate: (json['bookingDate'] as String?) ?? '',
      travelDate: (json['travelDate'] as String?) ?? '',
      flight: BookedFlightSnapshot.fromJson(
        (json['flight'] as Map<String, dynamic>?) ?? const {},
      ),
      travellers: ((json['travellers'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(TravellerDetails.fromJson)
          .toList(),
      contactDetails: BookingContactDetails.fromJson(
        (json['contactDetails'] as Map<String, dynamic>?) ?? const {},
      ),
      seats: List<String>.from((json['seats'] as List<dynamic>?) ?? const []),
      meals: List<String>.from((json['meals'] as List<dynamic>?) ?? const []),
      baggage: List<String>.from(
        (json['baggage'] as List<dynamic>?) ?? const [],
      ),
      fareBreakdown: FareBreakdown.fromJson(
        (json['fareBreakdown'] as Map<String, dynamic>?) ?? const {},
      ),
      payment: BookingPaymentReceipt.fromJson(
        (json['payment'] as Map<String, dynamic>?) ?? const {},
      ),
      insuranceIncluded: (json['insuranceIncluded'] as bool?) ?? false,
      couponCode: json['couponCode'] as String?,
    );
  }
}
