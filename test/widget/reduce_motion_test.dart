import 'package:aktuel_vitrin_app/app/page_transitions.dart';
import 'package:aktuel_vitrin_app/app/theme.dart';
import 'package:aktuel_vitrin_app/ui/design/tokens.dart';
import 'package:aktuel_vitrin_app/ui/shared/safe_product_image.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Puts the platform's Reduce Motion flag where the framework reads it.
void setReduceMotion(WidgetTester tester, {required bool on}) {
  tester.binding.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
    disableAnimations: on,
  );
  addTearDown(tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

void main() {
  group('Motion', () {
    testWidgets('reads the platform flag', (tester) async {
      setReduceMotion(tester, on: true);
      late bool reduced;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              reduced = Motion.reduced(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(reduced, isTrue);
    });

    testWidgets('drops a duration instead of shortening it', (tester) async {
      setReduceMotion(tester, on: true);
      const base = Duration(milliseconds: 260);
      late Duration animated;
      late Duration still;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              animated = Motion.of(context, base);
              still = Motion.of(context, base);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(animated, Duration.zero);
      expect(still, Duration.zero);
    });

    testWidgets('leaves durations alone when motion is allowed', (tester) async {
      setReduceMotion(tester, on: false);
      const base = Duration(milliseconds: 260);
      late Duration animated;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              animated = Motion.of(context, base);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(animated, base);
    });
  });

  group('VitrinPageTransitionsBuilder', () {
    testWidgets('wraps the child when motion is allowed', (tester) async {
      setReduceMotion(tester, on: false);
      const child = SizedBox.shrink();
      late Widget built;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) {
              built = const VitrinPageTransitionsBuilder().buildTransitions(
                MaterialPageRoute<void>(builder: (_) => child),
                context,
                const AlwaysStoppedAnimation<double>(0.4),
                const AlwaysStoppedAnimation<double>(1),
                child,
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(built, isNot(same(child)), reason: 'the transition should wrap the child');
    });

    testWidgets('hands the child straight through under Reduce Motion', (tester) async {
      setReduceMotion(tester, on: true);
      const child = SizedBox.shrink();
      late Widget built;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) {
              built = const VitrinPageTransitionsBuilder().buildTransitions(
                MaterialPageRoute<void>(builder: (_) => child),
                context,
                const AlwaysStoppedAnimation<double>(0.4),
                const AlwaysStoppedAnimation<double>(1),
                child,
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(built, same(child), reason: 'the route still pushes, it just does not animate');
    });

    testWidgets('a pushed screen lands in place on the first frame', (tester) async {
      setReduceMotion(tester, on: true);
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ColoredBox(
                    key: key,
                    color: const Color(0xFFFFFFFF),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump();
      expect(tester.getTopLeft(find.byKey(key)), Offset.zero);
      await tester.pumpAndSettle();
      expect(find.byKey(key), findsOneWidget, reason: 'the route must still complete');
    });
  });

  group('SafeProductImage fade', () {
    const url = 'https://cdn.rossmann.com.tr/x.jpg';

    testWidgets('fades in normally', (tester) async {
      setReduceMotion(tester, on: false);
      await tester.pumpWidget(
        const MaterialApp(
          home: Center(child: SafeProductImage(url: url, size: 100)),
        ),
      );
      final image = tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));
      expect(image.fadeInDuration, const Duration(milliseconds: 120));
    });

    testWidgets('appears at once under Reduce Motion', (tester) async {
      setReduceMotion(tester, on: true);
      await tester.pumpWidget(
        const MaterialApp(
          home: Center(child: SafeProductImage(url: url, size: 100)),
        ),
      );
      final image = tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));
      expect(image.fadeInDuration, Duration.zero);
    });
  });
}
