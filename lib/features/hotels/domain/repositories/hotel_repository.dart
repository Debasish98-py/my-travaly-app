import '../entities/hotel.dart';

class AutocompleteResult {
  final String title;
  final String city;
  final String state;
  final String country;
  final String searchType;
  final List<String> searchQuery;

  const AutocompleteResult({
    required this.title,
    required this.city,
    required this.state,
    required this.country,
    required this.searchType,
    required this.searchQuery,
  });
}

abstract class HotelRepository {

  Future<List<Hotel>> searchHotels(String query, int rid);

  Future<List<AutocompleteResult>> autocomplete(String input);

  Future<List<Hotel>> searchByTypeQuery(
    String type,
    List<String> query,
    int rid, {
    required String checkIn,
    required String checkOut,
    required int rooms,
    required int adults,
  });
}
