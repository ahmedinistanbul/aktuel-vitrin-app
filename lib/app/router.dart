import 'package:aktuel_vitrin_app/ui/about/about_screen.dart';
import 'package:aktuel_vitrin_app/ui/list/saved_list_screen.dart';
import 'package:aktuel_vitrin_app/ui/offer/offer_detail_screen.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_screen.dart';
import 'package:aktuel_vitrin_app/ui/search/search_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Route names used by the app and by deep links.
abstract final class Routes {
  /// The offers list.
  static const String home = '/';

  /// A single offer; expects an `id` path parameter.
  static const String offer = '/offer/:id';

  /// Build identity, catalog age and data source.
  static const String about = '/about';

  /// The user's saved offers.
  static const String savedList = '/list';

  /// The dedicated search screen.
  static const String search = '/search';

  /// Builds the path for one offer.
  static String offerPath(String id) => '/offer/$id';

  /// Accepts only ids the site actually produces.
  static final RegExp offerIdPattern = RegExp(r'^[a-z0-9][a-z0-9-]{1,64}$');
}

/// The app's router. Only the two routes the app ships are reachable.
GoRouter buildRouter() {
  return GoRouter(
    routes: [
      GoRoute(path: Routes.home, builder: (context, state) => const OffersScreen()),
      GoRoute(path: Routes.about, builder: (context, state) => const AboutScreen()),
      GoRoute(path: Routes.savedList, builder: (context, state) => const SavedListScreen()),
      GoRoute(path: Routes.search, builder: (context, state) => const SearchScreen()),
      GoRoute(
        path: Routes.offer,
        redirect: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return Routes.offerIdPattern.hasMatch(id) ? null : Routes.home;
        },
        builder: (context, state) => OfferDetailScreen(offerId: state.pathParameters['id']!),
      ),
    ],
    errorBuilder: (context, state) => const OffersScreen(),
  );
}

/// Keeps the widget tree out of the router file.
typedef BuildContextAlias = BuildContext;
