import '../../domain/entities/hotel.dart';

class HotelModel {
  final String id;
  final String name;
  final String city;
  final String state;
  final String country;
  final String imageUrl;
  final double price;
  final String roomName;
  final int stars; 
  final double reviewRating; 
  final int reviewCount; 
  final int propertyStar; 
  final String cancelPolicy;

  const HotelModel({
    this.id = '',
    this.name = 'Unknown',
    this.city = '',
    this.state = '',
    this.country = '',
    this.imageUrl = '',
    this.price = 0.0,
    this.roomName = '',
    this.stars = 0,
    this.reviewRating = 0.0,
    this.reviewCount = 0,
    this.propertyStar = 0,
    this.cancelPolicy = '',
  });

  factory HotelModel.fromJson(Map<String, dynamic> json) {
    return HotelModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Unknown').toString(),
      city: (json['city'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      country: (json['country'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
      price: (json['price'] is num) ? (json['price'] as num).toDouble() : double.tryParse('${json['price']}') ?? 0.0,
      roomName: (json['roomName'] ?? '').toString(),
      stars: (json['stars'] is int) ? (json['stars'] as int) : (int.tryParse('${json['stars']}') ?? 0),
      reviewRating: (json['reviewRating'] is num) ? (json['reviewRating'] as num).toDouble() : 0.0,
      reviewCount: (json['reviewCount'] is num) ? (json['reviewCount'] as num).toInt() : 0,
      propertyStar: (json['propertyStar'] is int) ? (json['propertyStar'] as int) : (int.tryParse('${json['propertyStar']}') ?? 0),
      cancelPolicy: (json['cancelPolicy'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'city': city,
      'state': state,
      'country': country,
      'imageUrl': imageUrl,
      'price': price,
      'roomName': roomName,
      'stars': stars,
    };
  }

  factory HotelModel.fromApiJson(Map<String, dynamic> json) {
    final address = json['propertyAddress'] ?? {};
    final image = json['propertyImage'] ?? {};
    final markedPrice = json['markedPrice'] ?? {};
    final googleReview = json['googleReview'] ?? {};
    final reviewData = googleReview['data'] ?? {};
    final policies = json['propertyPoliciesAndAmmenities'] ?? {};
    final policiesData = policies['data'] ?? {};
    return HotelModel(
      id: (json['propertyCode'] ?? '').toString(),
      name: (json['propertyName'] ?? '').toString(),
      city: (address['city'] ?? '').toString(),
      state: (address['state'] ?? '').toString(),
      country: (address['country'] ?? '').toString(),
      imageUrl: (image['fullUrl'] ?? '').toString(),
      price: (markedPrice['amount'] is num)
          ? (markedPrice['amount'] as num).toDouble()
          : (double.tryParse('${markedPrice['amount']}') ?? 0.0),
      roomName: (json['roomName'] ?? '').toString(),
      stars: (json['propertyStar'] is int)
          ? (json['propertyStar'] as int)
          : (int.tryParse('${json['propertyStar']}') ?? 0),
      propertyStar: (json['propertyStar'] is int)
          ? (json['propertyStar'] as int)
          : (int.tryParse('${json['propertyStar']}') ?? 0),
      reviewRating: (reviewData['overallRating'] is num)
          ? (reviewData['overallRating'] as num).toDouble()
          : (double.tryParse('${reviewData['overallRating']}') ?? 0.0),
      reviewCount: (reviewData['totalUserRating'] is num)
          ? (reviewData['totalUserRating'] as num).toInt()
          : (int.tryParse('${reviewData['totalUserRating']}') ?? 0),
      cancelPolicy: (policiesData['cancelPolicy'] ?? '').toString(),
    );
  }

  Hotel toEntity() {
    return Hotel(
      id: id,
      name: name,
      city: city,
      state: state,
      country: country,
      imageUrl: imageUrl,
      price: price,
      roomName: roomName,
      stars: stars,
      reviewRating: reviewRating,
      reviewCount: reviewCount,
      propertyStar: propertyStar,
      cancelPolicy: cancelPolicy,
    );
  }
}
