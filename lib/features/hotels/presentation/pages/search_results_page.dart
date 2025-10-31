import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../cubit/hotel_cubit.dart';
import '../cubit/hotel_state.dart';
import '../../domain/entities/hotel.dart';
import 'widgets/hero_image.dart';
import 'widgets/location_row.dart';
import 'widgets/rating_badge.dart';
import 'widgets/rating_text.dart';
import 'widgets/offer_box.dart';
import 'widgets/trip_summary_bar.dart';

class SearchResultsPage extends StatefulWidget {
  final String query;
  final String? type;
  final String? checkIn;
  final String? checkOut;
  final int? rooms;
  final int? adults;

  const SearchResultsPage({super.key, required this.query, this.type, this.checkIn, this.checkOut, this.rooms, this.adults});

  @override
  State<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  final ScrollController _controller = ScrollController();
  final Set<int> _expandedPolicies = {};
  bool _isFetchingMore = false;

  // cache last loaded data to display while paginating
  List<Hotel> _lastHotels = const [];
  bool _lastHasMore = false;

  @override
  void initState() {
    super.initState();

    // Start based on params
    final type = widget.type;
    if (type != null && type.isNotEmpty) {
      final decodedType = Uri.decodeComponent(type);
      final queries = widget.query.split(',').where((e) => e.isNotEmpty).map(Uri.decodeComponent).toList();
      final ci = widget.checkIn ?? '2025-11-02';
      final co = widget.checkOut ?? '2025-11-05';
      final rooms = widget.rooms ?? 1;
      final adults = widget.adults ?? 2;
      context.read<HotelCubit>().searchByTypeQuery(
            type: decodedType,
            query: queries,
            checkIn: ci,
            checkOut: co,
            rooms: rooms,
            adults: adults,
          );
    } else {
      context.read<HotelCubit>().searchHotels(widget.query);
    }

    _controller.addListener(() {
      if (_controller.position.pixels >= _controller.position.maxScrollExtent - 200) {
        if (_isFetchingMore) return;
        final state = context.read<HotelCubit>().state;
        final canLoadMore = state.maybeWhen(
          loaded: (hotels, rid, hasMore) => hasMore,
          orElse: () => false,
        );
        if (canLoadMore) {
          _isFetchingMore = true;
          context.read<HotelCubit>().loadMore();
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildTile(int index, List<Hotel> hotels) {
    final h = hotels[index];
    final hasPrice = h.price > 0;
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeroImage(url: h.imageUrl),
            const SizedBox(height: 10),
            Row(
              children: [
                RatingBadge(rating: h.reviewRating),
                const SizedBox(width: 8),
                RatingText(rating: h.reviewRating),
                const SizedBox(width: 8),
                if (h.reviewRating > 0)
                  Text('(${h.reviewCount} Ratings)', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                const Spacer(),
                if (h.propertyStar > 0)
                  Row(
                    children: [
                      Text('${h.propertyStar}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 2),
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              h.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            LocationRow(city: h.city, state: h.state, country: h.country),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (h.cancelPolicy.isNotEmpty && h.cancelPolicy.toUpperCase() != 'NA')
                  const Icon(Icons.policy_outlined, color: Colors.green, size: 18)
                else
                  const SizedBox(width: 18),
                const SizedBox(width: 6),
                if (h.cancelPolicy.isNotEmpty && h.cancelPolicy.toUpperCase() != 'NA')
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          if (_expandedPolicies.contains(index)) {
                            _expandedPolicies.remove(index);
                          } else {
                            _expandedPolicies.add(index);
                          }
                        });
                      },
                      child: Text(
                        h.cancelPolicy,
                        maxLines: _expandedPolicies.contains(index) ? null : 2,
                        overflow: _expandedPolicies.contains(index) ? TextOverflow.visible : TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.green, fontSize: 12),
                      ),
                    ),
                  )
                else
                  const Expanded(child: SizedBox()),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (hasPrice)
                      Text('₹${h.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    const Text('+ taxes & fees · Per Night', style: TextStyle(fontSize: 12, color: Colors.black54)),
                  ],
                ),
              ],
            ),
            if (h.roomName.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.info_outline, size: 16, color: Colors.black45),
                  const SizedBox(width: 6),
                  Expanded(child: Text(h.roomName, style: const TextStyle(fontSize: 12, color: Colors.black54))),
                ],
              ),
            ],
            const OfferBox(),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollableList(List<Hotel> hotels, {bool showBottomLoader = false}) {
    return Stack(
      children: [
        ListView.builder(
          controller: _controller,
          itemCount: hotels.length,
          padding: EdgeInsets.only(bottom: showBottomLoader ? 72 : 12),
          itemBuilder: (context, index) => _buildTile(index, hotels),
        ),
        if (showBottomLoader)
          const Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: Center(
              child: SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    String titleText = 'Search results';

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/home');
          }
        }),
        title: Text(titleText),
      ),
      body: Column(
        children: [
          TripSummaryBar(
            checkIn: widget.checkIn ?? '',
            checkOut: widget.checkOut ?? '',
            rooms: widget.rooms ?? 1,
            adults: widget.adults ?? 2,
          ),
          Expanded(
            child: BlocConsumer<HotelCubit, HotelState>(
              listener: (context, state) {
                state.maybeWhen(
                  loaded: (hotels, rid, hasMore) {
                    _lastHotels = hotels;
                    _lastHasMore = hasMore;
                    _isFetchingMore = false;
                  },
                  error: (_) {
                    _isFetchingMore = false;
                  },
                  orElse: () {},
                );
              },
              builder: (context, state) {
                return state.when(
                  initial: () => const Center(child: Text('Start a search')),
                  loading: (isPagination) {
                    if (isPagination && _lastHotels.isNotEmpty) {
                      return _buildScrollableList(_lastHotels, showBottomLoader: true);
                    }
                    return const Center(child: CircularProgressIndicator());
                  },
                  loaded: (hotels, rid, hasMore) {
                    if (hotels.isEmpty) {
                      return const Center(
                        child: Text('No results found', style: TextStyle(fontSize: 16)),
                      );
                    }
                    return _buildScrollableList(hotels, showBottomLoader: false);
                  },
                  error: (msg) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Error: $msg', textAlign: TextAlign.center),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
