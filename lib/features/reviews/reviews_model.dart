class TravelReview {
  const TravelReview({
    required this.bookingId,
    required this.destination,
    required this.travelDate,
    required this.rating,
    required this.categoryRatings,
    required this.title,
    required this.body,
    required this.tips,
    required this.photoPaths,
    required this.status,
  });

  final String bookingId;
  final String destination;
  final DateTime travelDate;
  final int rating;
  final Map<String, int> categoryRatings;
  final String title;
  final String body;
  final String tips;
  final List<String> photoPaths;
  final String status;

  Map<String, Object> toJson() => {
    'bookingId': bookingId,
    'destination': destination,
    'travelDate': travelDate.toIso8601String(),
    'rating': rating,
    'categoryRatings': categoryRatings,
    'title': title,
    'body': body,
    'tips': tips,
    'photoPaths': photoPaths,
    'status': status,
  };

  factory TravelReview.fromJson(Map<String, dynamic> json) => TravelReview(
    bookingId: json['bookingId'] as String? ?? '',
    destination: json['destination'] as String? ?? '',
    travelDate:
        DateTime.tryParse(json['travelDate'] as String? ?? '') ??
        DateTime.now(),
    rating: json['rating'] as int? ?? 0,
    categoryRatings: (json['categoryRatings'] as Map<String, dynamic>? ?? {})
        .map((key, value) => MapEntry(key, value as int)),
    title: json['title'] as String? ?? '',
    body: json['body'] as String? ?? '',
    tips: json['tips'] as String? ?? '',
    photoPaths: List<String>.from(json['photoPaths'] as List? ?? const []),
    status: json['status'] as String? ?? 'Pending',
  );
}
