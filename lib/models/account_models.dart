class SavedTraveller {
  const SavedTraveller({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.relationship,
  });

  final String id;
  final String fullName;
  final String phone;
  final String email;
  final String relationship;

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'phone': phone,
    'email': email,
    'relationship': relationship,
  };

  factory SavedTraveller.fromJson(Map<String, dynamic> json) {
    return SavedTraveller(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      relationship: json['relationship'] as String? ?? 'Other',
    );
  }
}

class TravelDocument {
  const TravelDocument({
    required this.id,
    required this.type,
    required this.holderName,
    this.expiryDate,
    this.filePath,
    this.fileName,
  });

  final String id;
  final String type;
  final String holderName;
  final String? expiryDate;
  final String? filePath;
  final String? fileName;

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'holderName': holderName,
    'expiryDate': expiryDate,
    'filePath': filePath,
    'fileName': fileName,
  };

  factory TravelDocument.fromJson(Map<String, dynamic> json) {
    return TravelDocument(
      id: json['id'] as String,
      type: json['type'] as String,
      holderName: json['holderName'] as String,
      expiryDate: json['expiryDate'] as String?,
      filePath: json['filePath'] as String?,
      fileName: json['fileName'] as String?,
    );
  }
}

class PriceAlert {
  const PriceAlert({
    required this.id,
    required this.origin,
    required this.destination,
    required this.targetPrice,
    this.currencyCode = 'INR',
  });

  final String id;
  final String origin;
  final String destination;
  final int targetPrice;
  final String currencyCode;

  Map<String, dynamic> toJson() => {
    'id': id,
    'origin': origin,
    'destination': destination,
    'targetPrice': targetPrice,
    'currencyCode': currencyCode,
  };

  factory PriceAlert.fromJson(Map<String, dynamic> json) {
    return PriceAlert(
      id: json['id'] as String,
      origin: json['origin'] as String,
      destination: json['destination'] as String,
      targetPrice: json['targetPrice'] as int,
      currencyCode: json['currencyCode'] as String? ?? 'INR',
    );
  }
}

class AccountPreferences {
  const AccountPreferences({
    this.languageCode = 'en',
    this.currencyCode = 'INR',
    this.themeMode = 'system',
  });

  final String languageCode;
  final String currencyCode;
  final String themeMode;

  String get languageName =>
      const {
        'en': 'English',
        'hi': 'Hindi',
        'sk': 'Slovak',
        'es': 'Spanish',
      }[languageCode] ??
      'English';

  AccountPreferences copyWith({
    String? languageCode,
    String? currencyCode,
    String? themeMode,
  }) {
    return AccountPreferences(
      languageCode: languageCode ?? this.languageCode,
      currencyCode: currencyCode ?? this.currencyCode,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, dynamic> toJson() => {
    'languageCode': languageCode,
    'currencyCode': currencyCode,
    'themeMode': themeMode,
  };

  factory AccountPreferences.fromJson(Map<String, dynamic> json) {
    return AccountPreferences(
      languageCode: json['languageCode'] as String? ?? 'en',
      currencyCode: json['currencyCode'] as String? ?? 'INR',
      themeMode: switch (json['themeMode'] as String?) {
        'light' => 'light',
        'dark' => 'dark',
        _ => 'system',
      },
    );
  }
}
