import 'package:flutter_test/flutter_test.dart';
import 'package:mira/data/models.dart';
import 'package:mira/ui/mail_departures.dart';

Mail _m(String id) => Mail(
  id: id,
  folder: 'inbox',
  from: const Person('A', 'a@x.fr'),
  to: const [],
  subject: id,
  date: 0,
  msgs: [],
);

List<String> _ids(List<ListEntry> l) => [
  for (final e in l) e.leaving ? '~${e.mail.id}' : e.mail.id,
];

void main() {
  test('un message retiré reste en fantôme à sa place', () {
    final t = DepartureTracker();
    t.entries([_m('a'), _m('b'), _m('c')], 'x', true);
    expect(_ids(t.entries([_m('a'), _m('c')], 'x', true)), ['a', '~b', 'c']);
  });

  test('le fantôme disparaît une fois sa sortie terminée', () {
    final t = DepartureTracker();
    t.entries([_m('a'), _m('b')], 'x', true);
    t.entries([_m('a')], 'x', true);
    t.done('b');
    expect(_ids(t.entries([_m('a')], 'x', true)), ['a']);
  });

  test('premier message retiré : fantôme en tête', () {
    final t = DepartureTracker();
    t.entries([_m('a'), _m('b')], 'x', true);
    expect(_ids(t.entries([_m('b')], 'x', true)), ['~a', 'b']);
  });

  test('deux messages consécutifs retirés gardent leur ordre', () {
    final t = DepartureTracker();
    t.entries([_m('a'), _m('b'), _m('c'), _m('d')], 'x', true);
    expect(_ids(t.entries([_m('a'), _m('d')], 'x', true)), [
      'a',
      '~b',
      '~c',
      'd',
    ]);
  });

  test('changement de dossier ou de recherche : aucun fantôme', () {
    final t = DepartureTracker();
    t.entries([_m('a'), _m('b')], 'x', true);
    expect(_ids(t.entries([_m('a')], 'y', true)), ['a']);
  });

  test('animations réduites : aucun fantôme', () {
    final t = DepartureTracker();
    t.entries([_m('a'), _m('b')], 'x', false);
    expect(_ids(t.entries([_m('a')], 'x', false)), ['a']);
  });

  test('retrait massif : pas de fantômes', () {
    final t = DepartureTracker();
    final many = [for (var i = 0; i < 30; i++) _m('m$i')];
    t.entries(many, 'x', true);
    expect(t.entries([], 'x', true), isEmpty);
  });

  test('un message qui revient n est plus fantôme', () {
    final t = DepartureTracker();
    t.entries([_m('a'), _m('b')], 'x', true);
    t.entries([_m('a')], 'x', true);
    expect(_ids(t.entries([_m('a'), _m('b')], 'x', true)), ['a', 'b']);
  });
}
