class Hotel {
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

  const Hotel({
    required this.id,
    required this.name,
    required this.city,
    required this.state,
    required this.country,
    required this.imageUrl,
    required this.price,
    required this.roomName,
    required this.stars,
    required this.reviewRating,
    required this.reviewCount,
    required this.propertyStar,
    required this.cancelPolicy,
  });
}
