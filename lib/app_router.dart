import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/presentation/page/login_page.dart';
import 'features/hotels/presentation/pages/home_page.dart';
import 'features/hotels/presentation/pages/search_results_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/home',
      name: 'home',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/search',
      name: 'search',
      builder: (context, state) {
        final query = state.uri.queryParameters['q'] ?? '';
        final type = state.uri.queryParameters['type'];
        final ci = state.uri.queryParameters['ci'];
        final co = state.uri.queryParameters['co'];
        final rooms = int.tryParse(state.uri.queryParameters['rooms'] ?? '1');
        final adults = int.tryParse(state.uri.queryParameters['adults'] ?? '2');
        return SearchResultsPage(query: query, type: type, checkIn: ci, checkOut: co, rooms: rooms, adults: adults);
      },
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text(
        'Page not found 😕\n${state.error}',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 16),
      ),
    ),
  ),
);
