import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/hotel.dart';

part 'hotel_state.freezed.dart';

@freezed
class HotelState with _$HotelState {
  const factory HotelState.initial() = _Initial;
  const factory HotelState.loading({@Default(false) bool isPagination}) = _Loading;
  const factory HotelState.loaded({
    required List<Hotel> hotels,
    required int rid,
    required bool hasMore,
  }) = _Loaded;
  const factory HotelState.error(String message) = _Error;
}


