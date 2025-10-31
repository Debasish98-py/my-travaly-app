import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/hotel.dart';
import '../../domain/repositories/hotel_repository.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/error/exceptions.dart';
import 'hotel_state.dart';


class HotelCubit extends Cubit<HotelState> {
  final HotelRepository repository;

  // search modes
  String _currentQuery = '';
  String _currentType = '';
  List<String> _currentQueryList = const [];
  bool _useTypeQuery = false;
  // params
  String _checkIn = '';
  String _checkOut = '';
  int _rooms = 1;
  int _adults = 2;

  HotelCubit({required this.repository}) : super(const HotelState.initial());

  /// Autocomplete-driven final search
  Future<void> searchByTypeQuery({
    required String type,
    required List<String> query,
    required String checkIn,
    required String checkOut,
    required int rooms,
    required int adults,
  }) async {
    _useTypeQuery = true;
    _currentType = type;
    _currentQueryList = List<String>.from(query);
    _checkIn = checkIn;
    _checkOut = checkOut;
    _rooms = rooms;
    _adults = adults;
    emit(const HotelState.loading(isPagination: false));
    try {
      final results = await repository.searchByTypeQuery(
        type,
        _currentQueryList,
        0,
        checkIn: _checkIn,
        checkOut: _checkOut,
        rooms: _rooms,
        adults: _adults,
      );
      emit(HotelState.loaded(
        hotels: results,
        rid: 0,
        hasMore: results.length >= kPageSize,
      ));
    } catch (e) {
      final message = e is ServerException ? e.message : 'Something went wrong. Please try again.';
      emit(HotelState.error(message));
    }
  }

  /// Text search -> autocomplete fallback rendering
  Future<void> searchHotels(String query) async {
    _useTypeQuery = false;
    _currentQuery = query;
    await loadInitial(query: query);
  }

  Future<void> loadInitial({String query = ''}) async {
    emit(const HotelState.loading(isPagination: false));
    try {
      if (_useTypeQuery) {
        final results = await repository.searchByTypeQuery(
          _currentType,
          _currentQueryList,
          0,
          checkIn: _checkIn,
          checkOut: _checkOut,
          rooms: _rooms,
          adults: _adults,
        );
        emit(HotelState.loaded(
          hotels: results,
          rid: 0,
          hasMore: results.length >= kPageSize,
        ));
      } else {
        final results = await repository.searchHotels(query, 0);
        emit(HotelState.loaded(
          hotels: results,
          rid: 0,
          hasMore: results.length >= kPageSize,
        ));
      }
    } catch (e) {
      final message = e is ServerException ? e.message : 'Something went wrong. Please try again.';
      emit(HotelState.error(message));
    }
  }

  Future<void> loadMore() async {
    final current = state;
    final canLoadMore = current.maybeWhen(loaded: (_, __, hasMore) => hasMore, orElse: () => false);
    if (!canLoadMore) return;
    final currentRid = current.maybeWhen(loaded: (_, rid, __) => rid, orElse: () => 0);
    final currentHotels = current.maybeWhen(loaded: (hotels, __, ___) => hotels, orElse: () => <Hotel>[]);

    emit(const HotelState.loading(isPagination: true));
    try {
      final nextRid = currentRid + kPageSize;
      final results = _useTypeQuery
          ? await repository.searchByTypeQuery(
              _currentType,
              _currentQueryList,
              nextRid,
              checkIn: _checkIn,
              checkOut: _checkOut,
              rooms: _rooms,
              adults: _adults,
            )
          : await repository.searchHotels(_currentQuery, nextRid);
      final combined = [...currentHotels, ...results];
      emit(HotelState.loaded(
        hotels: combined,
        rid: nextRid,
        hasMore: results.length >= kPageSize,
      ));
    } catch (e) {
      final message = e is ServerException ? e.message : 'Something went wrong. Please try again.';
      emit(HotelState.error(message));
    }
  }

  void reset() {
    _currentQuery = '';
    _currentType = '';
    _currentQueryList = const [];
    _useTypeQuery = false;
    emit(const HotelState.initial());
  }
}
