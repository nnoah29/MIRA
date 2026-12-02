import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/ui/reveal.dart';

Widget _host(bool show, {bool reduced = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: Column(
      children: [
        Reveal(
          show: show,
          child: const SizedBox(height: 40, key: Key('box')),
        ),
        const Text('suite'),
      ],
    ),
  ),
);

void main() {
  testWidgets(
    'apparition progressive : la hauteur grandit sur plusieurs images',
    (t) async {
      await t.pumpWidget(_host(false));
      expect(find.byKey(const Key('box')), findsNothing);
      await t.pumpWidget(_host(true));
      await t.pump(const Duration(milliseconds: 60));
      final mid = t.getSize(find.byType(Reveal)).height;
      await t.pumpAndSettle();
      final end = t.getSize(find.byType(Reveal)).height;
      expect(mid, greaterThan(0));
      expect(mid, lessThan(end));
      expect(end, 40);
    },
  );

  testWidgets('disparition progressive puis retrait du widget', (t) async {
    await t.pumpWidget(_host(true));
    await t.pumpAndSettle();
    await t.pumpWidget(_host(false));
    await t.pump(const Duration(milliseconds: 60));
    expect(find.byKey(const Key('box')), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('box')), findsNothing);
  });

  testWidgets('animations réduites : effet immédiat', (t) async {
    await t.pumpWidget(_host(false, reduced: true));
    await t.pumpWidget(_host(true, reduced: true));
    await t.pump();
    expect(t.getSize(find.byType(Reveal)).height, 40);
  });
}
