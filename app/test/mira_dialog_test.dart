import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/ui/mira_dialog.dart';

Widget _host({bool reduced = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: Builder(
      builder: (c) => TextButton(
        onPressed: () => showMiraDialog<void>(
          context: c,
          builder: (_) => const Dialog(child: Text('boîte', key: Key('d'))),
        ),
        child: const Text('ouvrir'),
      ),
    ),
  ),
);

void main() {
  testWidgets('la boîte apparaît en fondu puis se ferme en douceur', (t) async {
    await t.pumpWidget(_host());
    await t.tap(find.text('ouvrir'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 40));
    final ops = t
        .widgetList<FadeTransition>(
          find.ancestor(
            of: find.byKey(const Key('d')),
            matching: find.byType(FadeTransition),
          ),
        )
        .map((f) => f.opacity.value);
    expect(ops.any((o) => o > 0 && o < 1), isTrue);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('d')), findsOneWidget);
    Navigator.of(t.element(find.byKey(const Key('d')))).pop();
    await t.pump(const Duration(milliseconds: 40));
    expect(find.byKey(const Key('d')), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('d')), findsNothing);
  });

  testWidgets('animations réduites : ouverture immédiate', (t) async {
    await t.pumpWidget(_host(reduced: true));
    await t.tap(find.text('ouvrir'));
    await t.pump();
    await t.pump();
    expect(find.byKey(const Key('d')), findsOneWidget);
  });
}
