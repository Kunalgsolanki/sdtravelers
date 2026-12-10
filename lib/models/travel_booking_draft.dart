enum TravelBookingKind { flight, hotel, bus, train, tour }

enum TravelBookingStatus { confirmed, cancelled }

extension TravelBookingKindDetails on TravelBookingKind {
  String get label => switch (this) {
    TravelBookingKind.flight => 'Flight booking',
    TravelBookingKind.hotel => 'Hotel stay',
    TravelBookingKind.bus => 'Bus booking',
    TravelBookingKind.train => 'Train booking',
    TravelBookingKind.tour => 'Tour package',
  };
}

class BookingSummaryLine {
  const BookingSummaryLine({required this.label, required this.value});

  final String label;
  final String value;
}

/// A product-neutral draft consumed by the shared booking review screen.
class TravelBookingDraft {
  const TravelBookingDraft({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.totalAmount,
    required this.summaryLines,
    required this.travelDate,
    this.bookingDetails = const {},
    this.travellerCount = 1,
    this.travellerNames = const [],
    this.contactName = '',
    this.contactEmail = '',
    this.contactPhone = '',
    this.paymentMethod = '',
    this.bookingId = '',
    this.paymentStatus = 'Pending',
    this.status = TravelBookingStatus.confirmed,
  });

  final TravelBookingKind kind;
  final String title;
  final String subtitle;
  final String imageAsset;
  final int totalAmount;
  final List<BookingSummaryLine> summaryLines;
  final DateTime travelDate;
  final Map<String, String> bookingDetails;
  final int travellerCount;
  final List<String> travellerNames;
  final String contactName;
  final String contactEmail;
  final String contactPhone;
  final String paymentMethod;
  final String bookingId;
  final String paymentStatus;
  final TravelBookingStatus status;

  TravelBookingDraft copyWith({
    String? title,
    String? subtitle,
    String? imageAsset,
    int? totalAmount,
    List<BookingSummaryLine>? summaryLines,
    DateTime? travelDate,
    Map<String, String>? bookingDetails,
    int? travellerCount,
    List<String>? travellerNames,
    String? contactName,
    String? contactEmail,
    String? contactPhone,
    String? paymentMethod,
    String? bookingId,
    String? paymentStatus,
    TravelBookingStatus? status,
  }) {
    return TravelBookingDraft(
      kind: kind,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      imageAsset: imageAsset ?? this.imageAsset,
      totalAmount: totalAmount ?? this.totalAmount,
      summaryLines: summaryLines ?? this.summaryLines,
      travelDate: travelDate ?? this.travelDate,
      bookingDetails: bookingDetails ?? this.bookingDetails,
      travellerCount: travellerCount ?? this.travellerCount,
      travellerNames: travellerNames ?? this.travellerNames,
      contactName: contactName ?? this.contactName,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      bookingId: bookingId ?? this.bookingId,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'title': title,
    'subtitle': subtitle,
    'imageAsset': imageAsset,
    'totalAmount': totalAmount,
    'travelDate': travelDate.toIso8601String(),
    'bookingDetails': bookingDetails,
    'travellerCount': travellerCount,
    'travellerNames': travellerNames,
    'contactName': contactName,
    'contactEmail': contactEmail,
    'contactPhone': contactPhone,
    'paymentMethod': paymentMethod,
    'bookingId': bookingId,
    'paymentStatus': paymentStatus,
    'status': status.name,
    'summaryLines': summaryLines
        .map((line) => {'label': line.label, 'value': line.value})
        .toList(),
  };

  factory TravelBookingDraft.fromJson(Map<String, dynamic> json) {
    final rawLines = json['summaryLines'] as List<dynamic>? ?? const [];
    final rawDetails =
        json['bookingDetails'] as Map<String, dynamic>? ?? const {};
    return TravelBookingDraft(
      kind: TravelBookingKind.values.firstWhere(
        (value) => value.name == json['kind'],
        orElse: () => TravelBookingKind.hotel,
      ),
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      imageAsset: json['imageAsset'] as String? ?? '',
      totalAmount: json['totalAmount'] as int? ?? 0,
      travelDate:
          DateTime.tryParse(json['travelDate'] as String? ?? '') ??
          DateTime.now(),
      bookingDetails: rawDetails.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
      travellerCount: (json['travellerCount'] as int?) ?? 1,
      travellerNames: List<String>.from(
        (json['travellerNames'] as List<dynamic>?) ?? const [],
      ),
      contactName: json['contactName'] as String? ?? '',
      contactEmail: json['contactEmail'] as String? ?? '',
      contactPhone: json['contactPhone'] as String? ?? '',
      paymentMethod: json['paymentMethod'] as String? ?? '',
      bookingId: json['bookingId'] as String? ?? '',
      paymentStatus: json['paymentStatus'] as String? ?? 'Pending',
      status: TravelBookingStatus.values.firstWhere(
        (value) => value.name == json['status'],
        orElse: () => TravelBookingStatus.confirmed,
      ),
      summaryLines: rawLines
          .whereType<Map<String, dynamic>>()
          .map(
            (line) => BookingSummaryLine(
              label: line['label'] as String? ?? '',
              value: line['value'] as String? ?? '',
            ),
          )
          .toList(),
    );
  }
}
