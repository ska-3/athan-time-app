class UserLocation {
  final String city;
  final String country;
  final String address;
  final double latitude;
  final double longitude;
  final String timezone;

  UserLocation({
    required this.city,
    required this.country,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.timezone,
  });

  factory UserLocation.fromJson(Map<String, dynamic> json) { ///transforme les donnees stockée en objet user loction
    return UserLocation( ///return new object
      city: json['city'] ?? '', ///si null retourne ''
      country: json['country'] ?? '',
      address: json['address'] ?? '',
      latitude: json['latitude']?.toDouble() ?? 0.0,
      longitude: json['longitude']?.toDouble() ?? 0.0,
      timezone: json['timezone'] ?? 'UTC', ///si null retourne UTC (lblasa par défaut)
    );
  }

  Map<String, dynamic> toJson() { ///transforme l'objet dart en objet json
    return {
      'city': city,
      'country': country,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'timezone': timezone,
    };
  }
}