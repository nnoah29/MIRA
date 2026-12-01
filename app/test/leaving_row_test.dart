import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/ui/mail_departures.dart';

Widget _host({required VoidCallback onDone, bool reduced = false}) =>
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Column(
          children: [
            LeavingRow(
              onDone: onDone,
              child: const SizedBox(height: 50, key: Key('row')),
            ),
          ],
        ),
      ),
    );

void main() {
  testWidgets('la ligne se referme progressivement puis signale la fin', (
    t,
  ) async {
    var done = 0;
    await t.pumpWidget(_host(onDone: () => done++));
    await t.pump(const Duration(milliseconds: 100));
    final h = t.getSize(find.byType(LeavingRow)).height;
    expect(h, lessThan(50));
    expect(done, 0);
    await t.pumpAndSettle();
    expect(done, 1);
  });

  testWidgets('animations réduites : fin immédiate', (t) async {
    var done = 0;
    await t.pumpWidget(_host(onDone: () => done++, reduced: true));
    await t.pump();
    expect(done, 1);
  });
}
