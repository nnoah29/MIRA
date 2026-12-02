import 'package:flutter/material.dart';

import '../data/models.dart';
import '../theme/motion.dart';

/// Une entrée de liste : message présent ou fantôme en cours de sortie.
class ListEntry {
  final Mail mail;
  final bool leaving;
  const ListEntry(this.mail, {this.leaving = false});
}

/// Mémorise les messages qui viennent de quitter la liste pour les laisser sortir en douceur.
class DepartureTracker {
  static const int maxGhosts = 12;
  String _signature = '';
  List<Mail> _previous = const [];
  final Map<String, ({Mail mail, String? after})> _ghosts = {};

  /// Entrées à afficher : la liste courante, plus les fantômes à leur ancienne place.
  List<ListEntry> entries(List<Mail> now, String signature, bool enabled) {
    _track(now, signature, enabled);
    final out = <ListEntry>[];
    final seen = <String>{};
    void emitAfter(String? id) {
      for (final g in _ghosts.values.where((g) => g.after == id)) {
        if (!seen.add(g.mail.id)) continue;
        out.add(ListEntry(g.mail, leaving: true));
        emitAfter(g.mail.id);
      }
    }

    emitAfter(null);
    for (final m in now) {
      out.add(ListEntry(m));
      emitAfter(m.id);
    }
    return out;
  }

  /// Retire un fantôme dont la sortie est terminée.
  void done(String id) => _ghosts.remove(id);

  void _track(List<Mail> now, String signature, bool enabled) {
    final ids = {for (final m in now) m.id};
    if (!enabled || signature != _signature) _ghosts.clear();
    if (enabled && signature == _signature) _addRemoved(ids);
    _ghosts.removeWhere((id, _) => ids.contains(id));
    _signature = signature;
    _previous = now;
  }

  void _addRemoved(Set<String> ids) {
    final gone = [
      for (final (i, m) in _previous.indexed)
        if (!ids.contains(m.id) && !_ghosts.containsKey(m.id)) (i, m),
    ];
    if (gone.length > maxGhosts) return;
    for (final (i, m) in gone) {
      _ghosts[m.id] = (mail: m, after: i == 0 ? null : _previous[i - 1].id);
    }
  }
}

/// Enveloppe une ligne qui part : fondu, léger glissement, puis hauteur qui se referme.
class LeavingRow extends StatefulWidget {
  final Widget child;
  final VoidCallback onDone;
  const LeavingRow({super.key, required this.child, required this.onDone});

  @override
  State<LeavingRow> createState() => _LeavingRowState();
}

class _LeavingRowState extends State<LeavingRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Motion.slow,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.value == 0) return;
    if (Motion.reduced(context)) return widget.onDone();
    _c.reverse().whenComplete(() {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Motion.settle);
    return IgnorePointer(
      child: SizeTransition(
        sizeFactor: a,
        alignment: Alignment.topCenter,
        child: FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(-.04, 0),
              end: Offset.zero,
            ).animate(a),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
