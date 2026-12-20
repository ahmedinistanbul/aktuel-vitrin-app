import 'package:aktuel_vitrin_app/l10n/app_localizations.dart';
import 'package:aktuel_vitrin_app/ui/shared/safe_product_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    locale: const Locale('ar'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('an offer without a picture shows a glyph and no text', (tester) async {
    await tester.pumpWidget(wrap(const SafeProductImage(url: '', size: 100, label: 'Süt 1 L')));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    expect(find.byType(Text), findsNothing, reason: 'the placeholder must be language neutral');
  });

  testWidgets('a host outside the allowlist is not fetched', (tester) async {
    await tester.pumpWidget(
      wrap(const SafeProductImage(url: 'https://evil.example.com/x.jpg', size: 100)),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
  });
}
