import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'get_it_manager.dart';
import '../../core/widgets/main_shell.dart';
import '../../modules/watchlist/view/watchlist_page.dart';
import '../../modules/watchlist/view/edit_watchlist_page.dart';
import '../../modules/watchlist/view_model/watchlist_bloc.dart';

class NavigationManager {
  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> _shellNavigatorKey =
      GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    initialLocation: '/watchlist',
    navigatorKey: _rootNavigatorKey,
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return MainShell(
            currentIndex: _calculateSelectedIndex(state.uri.path),
            onTap: (index) => _onItemTapped(index, context),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/watchlist',
            builder: (context, state) => BlocProvider.value(
              value: getIt<WatchlistBloc>(),
              child: const WatchlistPage(),
            ),
          ),
          GoRoute(
            path: '/orders',
            builder: (context, state) => const PlaceholderView(title: 'Orders'),
          ),
          GoRoute(
            path: '/gtt',
            builder: (context, state) => const PlaceholderView(title: 'GTT+'),
          ),
          GoRoute(
            path: '/portfolio',
            builder: (context, state) =>
                const PlaceholderView(title: 'Portfolio'),
          ),
          GoRoute(
            path: '/funds',
            builder: (context, state) => const PlaceholderView(title: 'Funds'),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) =>
                const PlaceholderView(title: 'Profile'),
          ),
        ],
      ),
      GoRoute(
        path: '/edit',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => BlocProvider.value(
          value: getIt<WatchlistBloc>(),
          child: const EditWatchlistPage(),
        ),
      ),
    ],
  );

  static int _calculateSelectedIndex(String location) {
    if (location.startsWith('/watchlist')) return 0;
    if (location.startsWith('/orders')) return 1;
    if (location.startsWith('/gtt')) return 2;
    if (location.startsWith('/portfolio')) return 3;
    if (location.startsWith('/funds')) return 4;
    if (location.startsWith('/profile')) return 5;
    return 0;
  }

  static void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/watchlist');
        break;
      case 1:
        context.go('/orders');
        break;
      case 2:
        context.go('/gtt');
        break;
      case 3:
        context.go('/portfolio');
        break;
      case 4:
        context.go('/funds');
        break;
      case 5:
        context.go('/profile');
        break;
    }
  }
}

class PlaceholderView extends StatelessWidget {
  final String title;
  const PlaceholderView({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Center(
        child: Text(
          title,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
