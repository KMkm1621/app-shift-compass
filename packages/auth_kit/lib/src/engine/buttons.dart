import 'model.dart';
import 'order.g.dart';

/// The main button's answers per design (variants/buttons.js): twelve sets of
/// loading · success · fail, spread so the four designs in a category never
/// share one. Calm categories never get confetti; editorial and gate keep
/// their sweep; a design with `axes.buttons` keeps its own. Runs over the HTML
/// kit's whole registry in its load order ([kHtmlDesignOrder]), so each design
/// gets exactly the set the HTML gives it.
const List<List<String>> kButtonSets = [
  ['circle', 'burst', 'x'],
  ['dots', 'label', 'label'],
  ['fill', 'fill', 'flash'],
  ['ring', 'glow', 'shake'],
  ['label', 'label', 'label'],
  ['shimmer', 'seal', 'wobble'],
  ['spinner', 'check', 'shake'],
  ['sweep', 'expand', 'flash'],
  ['circle', 'seal', 'x'],
  ['dots', 'confetti', 'shake'],
  ['label', 'expand', 'wobble'],
  ['shimmer', 'fill', 'label'],
];
const List<String> _calm = [
  'finance',
  'medical',
  'realestate',
  'productivity',
  'news',
  'assistant',
  'jobs',
];
const List<String> _keepLoading = ['editorial', 'gate'];

AuAxes assignButtons(AuthDesign d) {
  if (d.axes.buttons) return d.axes;
  final order = [...kHtmlDesignOrder];
  if (!order.any((r) => r.$1 == d.id)) {
    order.add((d.id, d.cat ?? '', d.family, false));
  }
  final cats = <String>[];
  final n = <String, int>{};
  for (final (j, r) in order.indexed) {
    final (id, cat, fam, own) = r;
    if (own) continue;
    final int k;
    if (cat.isNotEmpty) {
      if (!cats.contains(cat)) cats.add(cat);
      k = cats.indexOf(cat);
    } else {
      k = 25 + j;
    }
    final key = cat.isNotEmpty ? cat : '$j';
    final i = n[key] = (n[key] ?? -1) + 1;
    if (id != d.id) continue;
    var set = kButtonSets[(k * 4 + i * 5) % kButtonSets.length];
    if (set[1] == 'confetti' && _calm.contains(cat)) set = kButtonSets[8];
    return d.axes.copyWith(
      success: set[1],
      fail: set[2],
      loading: _keepLoading.contains(fam) ? null : set[0],
    );
  }
  return d.axes;
}
