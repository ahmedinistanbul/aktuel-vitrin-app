import 'package:aktuel_vitrin_app/app/providers.dart';
import 'package:aktuel_vitrin_app/app/theme.dart';
import 'package:aktuel_vitrin_app/core/result.dart';
import 'package:aktuel_vitrin_app/domain/entities/offers_snapshot.dart';
import 'package:aktuel_vitrin_app/domain/entities/saved_item.dart';
import 'package:aktuel_vitrin_app/domain/repositories/offers_repository.dart';
import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/about/about_screen.dart';
import 'package:aktuel_vitrin_app/ui/list/saved_list_controller.dart';
import 'package:aktuel_vitrin_app/ui/list/saved_list_screen.dart';
import 'package:aktuel_vitrin_app/ui/offer/offer_detail_screen.dart';
import 'package:aktuel_vitrin_app/ui/offers/offers_screen.dart';
import 'package:aktuel_vitrin_app/ui/search/search_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_saved_list.dart';
import '../helpers/fixtures.dart';

final class _Repo implements OffersRepository {
  _Repo(this.snapshot);
  final OffersSnapshot snapshot;
  @override
  Future<Result<OffersSnapshot>> loadCached() async => Success<OffersSnapshot>(snapshot);
  @override
  Future<RefreshOutcome> refresh() async => RefreshUpdated(snapshot);
}

/// Icons whose shape points somewhere. Material mirrors some of them in a
/// right-to-left layout (BackButton and arrow_back do); these do not, so a
/// screen that uses one has to mirror it itself or the arrow points the wrong
/// way for an Arabic reader.
final _directional = <IconData>{
  Icons.chevron_right,
  Icons.chevron_left,
  Icons.keyboard_arrow_right,
  Icons.keyboard_arrow_left,
  Icons.arrow_forward,
  Icons.arrow_back,
  Icons.arrow_forward_ios,
  Icons.arrow_back_ios,
  Icons.navigate_next,
  Icons.navigate_before,
  Icons.last_page,
  Icons.first_page,
};

void main() {
  final rows = [
    row(title: 'Süt 1 L', price: 32.5, oldPrice: 65, discount: 50),
    row(id: 'a101-2', store: 'a101', title: 'Çikolata 100 g', price: 24.5, oldPrice: 49),
  ];
  final screens = <String, Widget>{
    'offers': const OffersScreen(),
    'search': const SearchScreen(),
    'saved list': const SavedListScreen(),
    'offer detail': const OfferDetailScreen(offerId: 'sok-1'),
    'about': const AboutScreen(),
  };

  for (final entry in screens.entries) {
    testWidgets('${entry.key}: Arabic is right to left and nothing overflows', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            offersRepositoryProvider.overrideWithValue(_Repo(parseFixture(rows))),
            savedListProvider.overrideWith(
              () => FakeSavedListNotifier(const [SavedItem(offerId: 'sok-1')]),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('ar'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.light(),
            home: entry.value,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(Scaffold).first);
      expect(Directionality.of(context), TextDirection.rtl);
      expect(tester.takeException(), isNull, reason: '${entry.key} threw while laying out');

      // BackButton sets matchTextDirection, so its arrow flips on its own and
      // is not a finding; anything else that points has to be dealt with.
      // BackButton flips its own arrow in a right-to-left layout, so an icon
      // inside one is not a finding; anything else that points has to be
      // mirrored by the screen itself.
      final insideBackButton = find.descendant(
        of: find.byType(BackButton),
        matching: find.byType(Icon),
      );
      final backIcons = tester.widgetList<Icon>(insideBackButton).toSet();
      final icons = tester
          .widgetList<Icon>(find.byType(Icon))
          .where((icon) => !backIcons.contains(icon))
          .map((icon) => icon.icon)
          .whereType<IconData>()
          .where(_directional.contains)
          .toList();
      expect(icons, isEmpty, reason: '${entry.key} shows an arrow that will not mirror in Arabic');
    });
  }
}
