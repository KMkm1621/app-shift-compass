import 'package:flutter/widgets.dart';

import 'args.dart';
import 'cat_home.dart';
import 'mark.dart';
import 'text.dart';

/// The first screen under a shopping splash (engine.js `home()`): a shop home
/// built from the same args, so the exit always lands on a real screen. An
/// app passes its own first screen instead.
class ShopHome extends StatelessWidget {
  const ShopHome(this.a, {super.key});
  final SplashArgs a;

  @override
  Widget build(BuildContext context) {
    final hb = a.homeBg, hi = a.homeInk, ha = a.accent;
    final body = SplashFonts.sans(size: 14, color: hi, height: 1.45);
    final cats = a.categories.take(4).toList();
    Widget img(int i) => AspectRatio(aspectRatio: 1, child: Image.asset(a.img(i), package: 'splash_kit', fit: BoxFit.contain));
    const prices = [148, 62, 249, 38];
    return ColoredBox(
      color: hb,
      child: DefaultTextStyle(
        style: body,
        // The page is taller than short phones: it is clipped, never overflows.
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topCenter,
            maxHeight: double.infinity,
            child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 54, 18, 0),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Mark(a, size: 26, color: hi),
              const SizedBox(width: 10),
              Expanded(child: Text(a.brand, style: SplashFonts.display(size: 20, color: hi, height: SplashFonts.normalHeight(SplashFace.display, 20)), maxLines: 1, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 10),
              Mark(a, size: 22, color: hi, kind: 'bag'),
            ]),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: cmix(hi, .06, transparent), borderRadius: BorderRadius.circular(14)),
              child: Text('Search ${a.brand}', style: body.copyWith(color: cmix(hi, .55, transparent))),
            ),
            const SizedBox(height: 14),
            // A chip row that runs off the edge is cut there, as in the HTML.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(children: [
                for (var i = 0; i < cats.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: i == 0 ? hi : cmix(hi, .06, transparent), borderRadius: BorderRadius.circular(999)),
                    child: Text(cats[i], maxLines: 1, style: body.copyWith(fontSize: 13, color: i == 0 ? hb : hi)),
                  ),
                ],
              ]),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: cmix(ha, .22, hb), borderRadius: BorderRadius.circular(22)),
              child: Row(children: [
                Expanded(child: img(0)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text((a['heroKicker'] as String?) ?? 'New in', style: body.copyWith(fontSize: 11.67, color: cmix(hi, .6, transparent))),
                    Text((a['heroTitle'] as String?) ?? a.tagline, style: SplashFonts.display(size: 20, color: hi, height: 1.15)),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 14),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (var c = 0; c < 2; c++) ...[
                if (c > 0) const SizedBox(width: 12),
                Expanded(
                  child: Column(children: [
                    for (var r = 0; r < 2; r++) ...[
                      if (r > 0) const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: cmix(hi, .05, hb), borderRadius: BorderRadius.circular(18)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          img(1 + r * 2 + c),
                          const SizedBox(height: 4),
                          Text('${a.currency}${prices[r * 2 + c]}', style: SplashFonts.grotesk(size: 14, color: hi)),
                        ]),
                      ),
                    ],
                  ]),
                ),
              ],
            ]),
          ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// The first screen under a food splash (engine.js `foodHome()`): address,
/// search, cuisines, a restaurant card and a row of two.
class FoodHome extends StatelessWidget {
  const FoodHome(this.a, {super.key});
  final SplashArgs a;

  @override
  Widget build(BuildContext context) {
    // engine.js foodHome(): its own fallbacks when the args set none.
    final hb = a.color('homeBg') ?? const Color(0xFFFBF8F4), hi = a.color('homeInk') ?? const Color(0xFF1C1712);
    final body = SplashFonts.sans(size: 14, color: hi, height: 1.45);
    final small = body.copyWith(fontSize: 11.67, color: cmix(hi, .55, transparent));
    final bold = SplashFonts.sans(size: 14, weight: FontWeight.w700, color: hi, height: 1.45);
    final cats = a.categories.take(4).toList();
    final names = ((a['places'] as List?) ?? const ['Forno Rosso', 'Kumo Ramen', 'Little Leaf', 'Bean & Co']).cast<String>();
    Widget photo(int i, {double? w, double? h}) => Image.asset(a.img(i), package: 'splash_kit', fit: BoxFit.cover, width: w, height: h);
    final cardBg = cmix(hi, .04, hb);
    return ColoredBox(
      color: hb,
      child: DefaultTextStyle(
        style: body,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topCenter,
            maxHeight: double.infinity,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 54, 18, 0),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Mark(a, size: 26, color: hi),
                  const SizedBox(width: 10),
                  Expanded(child: Text(a.brand, style: SplashFonts.display(size: 20, color: hi, height: SplashFonts.normalHeight(SplashFace.display, 20)), maxLines: 1, overflow: TextOverflow.ellipsis)),
                ]),
                const SizedBox(height: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CssLine('Deliver to', small.copyWith(fontSize: 12)),
                  const SizedBox(height: 2),
                  CssLine((a['city'] as String?) ?? 'Home · 12 Elm Street', SplashFonts.sans(size: 14, weight: FontWeight.w600, color: hi, height: 1.45)),
                ]),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: cmix(hi, .06, transparent), borderRadius: BorderRadius.circular(14)),
                  child: CssLine('Search dishes or restaurants', body.copyWith(color: cmix(hi, .55, transparent))),
                ),
                const SizedBox(height: 14),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (var i = 0; i < cats.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: Column(children: [
                        ClipOval(child: photo(i, w: 64, h: 64)),
                        const SizedBox(height: 6),
                        CssLine(cats[i], body.copyWith(fontSize: 12), alignment: Alignment.center),
                      ]),
                    ),
                  ],
                ]),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: ColoredBox(
                    color: cardBg,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      photo(4, h: 170),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          CssLine(names[0], bold),
                          const SizedBox(height: 2),
                          CssLine('${a.sale ?? '25 min'} · Free delivery', small),
                        ]),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(height: 14),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (var k = 0; k < 2; k++) ...[
                    if (k > 0) const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: ColoredBox(
                          color: cardBg,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                            photo(5 + k, h: 110),
                            const SizedBox(height: 2),
                            Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: CssLine(names[k + 1], bold)),
                            const SizedBox(height: 2),
                            Padding(padding: const EdgeInsets.fromLTRB(10, 0, 10, 10), child: CssLine(const ['20 min', '35 min'][k], small)),
                          ]),
                        ),
                      ),
                    ),
                  ],
                ]),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// The first screen for [a]'s `homeKind` (engine.js `home()`).
Widget homeFor(SplashArgs a) => switch (a.homeKind) {
      'food' => FoodHome(a),
      'shop' => ShopHome(a),
      _ => CatHome(a),
    };
