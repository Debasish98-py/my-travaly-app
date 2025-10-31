import '../../domain/entities/hotel.dart';
import '../../domain/repositories/hotel_repository.dart';
import '../datasources/hotel_remote_data_source.dart';
import '../models/hotel_model.dart';
import '../models/autocomplete_suggestion.dart' as data_model;

class HotelRepositoryImpl implements HotelRepository {
  final HotelRemoteDataSource dataSource;

  HotelRepositoryImpl({required this.dataSource});

  @override
  Future<List<Hotel>> searchHotels(String query, int rid) async {
    final List<HotelModel> models = await dataSource.searchHotels(query, rid);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<AutocompleteResult>> autocomplete(String input) async {
    final List<data_model.AutocompleteSuggestion> list = await dataSource.autocomplete(input);
    return list
        .map((s) => AutocompleteResult(
              title: s.title,
              city: s.city,
              state: s.state,
              country: s.country,
              searchType: s.searchType,
              searchQuery: s.searchQuery,
            ))
        .toList();
  }

  @override
  Future<List<Hotel>> searchByTypeQuery(
    String type,
    List<String> query,
    int rid, {
    required String checkIn,
    required String checkOut,
    required int rooms,
    required int adults,
  }) async {
    final List<HotelModel> models = await dataSource.searchByTypeQuery(
      type,
      query,
      rid,
      checkIn: checkIn,
      checkOut: checkOut,
      rooms: rooms,
      adults: adults,
    );
    return models.map((m) => m.toEntity()).toList();
  }
}
