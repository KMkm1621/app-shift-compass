import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'args.dart';
import 'css.dart';
import 'mark.dart';
import 'svg.dart';
import 'text.dart';

/// The first screen under a finance, health, social, travel, learning or
/// productivity splash (engine.js `catHome()`, `.sp-cat` in splash.css):
/// drawn from the args, with avatars for social and no other photos.
class CatHome extends StatelessWidget {
  const CatHome(this.a, {super.key});
  final SplashArgs a;

  static const avatars = ['assets/img/avatar.webp', 'assets/img/avatar2.webp', 'assets/img/avatar3.webp'];

  @override
  Widget build(BuildContext context) {
    // engine.js catHome(): its own fallbacks when the args set none.
    final hb = a.color('homeBg') ?? const Color(0xFFF7F6F3), hi = a.color('homeInk') ?? const Color(0xFF17181C), ha = a.accent;
    final body = SplashFonts.sans(size: 14, color: hi, height: 1.45);
    final small = body.copyWith(fontSize: 11.67);
    // An inline <small> in a block sits on the block's 14 / 1.45 line.
    const inlineStrut = StrutStyle(fontSize: 14, height: 1.45);
    final bold = SplashFonts.sans(size: 14, weight: FontWeight.w700, color: hi, height: 1.45);
    final words = (a.values['categories'] as List? ?? const ['One', 'Two', 'Three', 'Four']).cast<String>().take(4).toList();
    final panel = cmix(hi, .04, hb);
    // `font:` shorthands reset line-height to normal.
    TextStyle display(double size) => SplashFonts.display(size: size, color: hi, height: SplashFonts.normalHeight(SplashFace.display, size));

    Widget card(String label, String title, String hint) => Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: a.bg, borderRadius: BorderRadius.circular(22)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Opacity(opacity: .75, child: Text(label, maxLines: 1, style: body.copyWith(fontSize: 12, color: a.ink))),
            const SizedBox(height: 4),
            Text(title, maxLines: 1, style: SplashFonts.display(size: 26, color: a.ink, height: SplashFonts.normalHeight(SplashFace.display, 26))),
            const SizedBox(height: 4),
            Opacity(opacity: .8, child: Text(hint, maxLines: 1, style: body.copyWith(fontSize: 13, color: a.ink))),
          ]),
        );

    Widget list(List<(String, String?)> rows, {bool tasks = false}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20)),
          child: Column(children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: i > 0 ? BoxDecoration(border: Border(top: BorderSide(color: cmix(hi, .07, transparent)))) : null,
                child: Row(children: [
                  if (tasks)
                    SizedBox(
                      width: 24,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i < 2 ? ha : null,
                            border: Border.all(width: 2, color: i < 2 ? ha : cmix(hi, .3, transparent)),
                          ),
                        ),
                      ),
                    )
                  else
                    Container(width: 36, height: 36, decoration: BoxDecoration(color: cmix(ha, .25, hb), borderRadius: BorderRadius.circular(12))),
                  const SizedBox(width: 10),
                  Expanded(child: Text(rows[i].$1, maxLines: 1, style: bold)),
                  if (rows[i].$2 != null) ...[
                    const SizedBox(width: 10),
                    Text(rows[i].$2!, maxLines: 1, style: body.copyWith(fontSize: 13, color: cmix(hi, .55, transparent))),
                  ],
                ]),
              ),
            ],
          ]),
        );

    // .cat-actions: four columns, a 52 px rounded tile over each word
    // (as in the finance case).
    Widget actions() => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < words.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Column(children: [
                Container(width: 52, height: 52, decoration: BoxDecoration(color: cmix(ha, .22, hb), borderRadius: BorderRadius.circular(18))),
                const SizedBox(height: 6),
                Text(words[i], maxLines: 1, softWrap: false, overflow: TextOverflow.visible, style: body.copyWith(fontSize: 12)),
              ]),
            ),
          ],
        ]);

    // .sp-home-chips: a flex row (no wrap), the first chip on (as in the
    // news case). When the words are wider than the row, the chips shrink as
    // CSS flex items do (flex-shrink 1, weighted by their text width, never
    // below their min-content: the longest word, a hyphen being a break) and
    // their text wraps; past that the row runs off the screen, which clips it.
    Widget chips() => LayoutBuilder(builder: (context, box) {
          final scaler = MediaQuery.textScalerOf(context);
          final style = body.copyWith(fontSize: 13);
          double textW(String s) =>
              (TextPainter(text: TextSpan(text: s, style: style), textDirection: TextDirection.ltr, textScaler: scaler, maxLines: 1)..layout()).width;
          const pad = 24.0, gap = 8.0;
          // Flutter's static Inter sets these words a hair narrower than
          // Chrome: a row that fits by less than this overflows there
          // (measured, tools/out/fold-care/chips.mjs: "Rates, Calculator,
          // Pre-approve, Refinance" is 0.52 px over in Chrome and fits in
          // Flutter; every other estate preset fits by 26 px or more, or is
          // 32 px over).
          const slack = 1.0;
          final maxW = [for (final w in words) textW(w)];
          final minW = [for (final w in words) w.split(RegExp(r' |(?<=-)')).map(textW).fold<double>(0, math.max)];
          final free = box.maxWidth - maxW.fold<double>(0, (s, w) => s + w + pad) - gap * math.max(0, words.length - 1);
          Widget chip(int i, double? w) => Container(
                width: w == null ? null : w + pad,
                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 12),
                decoration: BoxDecoration(color: i == 0 ? hi : cmix(hi, .06, transparent), borderRadius: BorderRadius.circular(999)),
                child: Text(words[i], maxLines: w == null ? 1 : null, style: style.copyWith(color: i == 0 ? hb : hi)),
              );
          if (!box.hasBoundedWidth || free >= slack) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(children: [
                for (var i = 0; i < words.length; i++) ...[if (i > 0) const SizedBox(width: gap), chip(i, null)],
              ]),
            );
          }
          // CSS flex: shrink each by its share of the overflow (weight = its
          // inner base size), freeze those that hit their min-content, repeat.
          final room = (free >= 0 ? box.maxWidth - slack : box.maxWidth) - gap * (words.length - 1);
          final w = [...maxW];
          final frozen = List.filled(words.length, false);
          while (true) {
            final over = [for (var i = 0; i < w.length; i++) (frozen[i] ? w[i] : maxW[i]) + pad].fold<double>(0, (s, x) => s + x) - room;
            if (over <= 0) break;
            final weight = [for (var i = 0; i < w.length; i++) frozen[i] ? 0.0 : maxW[i]].fold<double>(0, (s, x) => s + x);
            if (weight <= 0) break;
            var clamped = false;
            for (var i = 0; i < w.length; i++) {
              if (frozen[i]) continue;
              w[i] = maxW[i] - over * maxW[i] / weight;
              if (w[i] < minW[i]) {
                w[i] = minW[i];
                frozen[i] = clamped = true;
              }
            }
            if (!clamped) break;
          }
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (var i = 0; i < words.length; i++) ...[if (i > 0) const SizedBox(width: gap), chip(i, w[i])],
              ]),
            ),
          );
        });

    final List<Widget> parts;
    switch (a.homeKind) {
      case 'finance':
        parts = [
          card((a['cardLabel'] as String?) ?? 'Main account', '${a.currency} ••••', (a['cardHint'] as String?) ?? 'Tap to show balance'),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (var i = 0; i < words.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Column(children: [
                  Container(width: 52, height: 52, decoration: BoxDecoration(color: cmix(ha, .22, hb), borderRadius: BorderRadius.circular(18))),
                  const SizedBox(height: 6),
                  Text(words[i], maxLines: 1, softWrap: false, overflow: TextOverflow.visible, style: body.copyWith(fontSize: 12)),
                ]),
              ),
            ],
          ]),
          list([for (var i = 0; i < 4; i++) (const ['Coffee', 'Salary', 'Rent', 'Groceries'][i], const ['Today', 'Yesterday', 'Mon', 'Sun'][i])]),
        ];
      case 'health':
        const radii = [52.0, 40.0, 28.0], frac = [.72, .55, .86];
        parts = [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(22)),
            child: Row(children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CustomPaint(painter: _RingsPainter(ha, radii, frac)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text('Today', strutStyle: inlineStrut, style: small.copyWith(color: cmix(hi, .55, transparent))),
                  Text(a.sale ?? '7,420 steps', maxLines: 1, style: display(24)),
                  Text(a.tagline, style: body.copyWith(fontSize: 13, color: cmix(hi, .65, transparent))),
                ]),
              ),
            ]),
          ),
          list([for (var i = 0; i < 3; i++) (i < words.length ? words[i] : 'Session', const ['20 min', '35 min', '10 min'][i])]),
        ];
      case 'social':
        final people = ((a['people'] as List?) ?? const ['Maya', 'Leo', 'Sana']).cast<String>();
        Widget face(int i, double size) => ClipOval(child: Image.asset(avatars[i % 3], package: 'splash_kit', width: size, height: size, fit: BoxFit.cover));
        parts = [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            child: Row(children: [
              for (var i = 0; i < 5; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Container(
                  width: 60,
                  height: 60,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(color: ha, shape: BoxShape.circle),
                  child: Container(
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(width: 2, color: hb)),
                    child: ClipOval(child: Image.asset(avatars[i % 3], package: 'splash_kit', fit: BoxFit.cover)),
                  ),
                ),
              ],
            ]),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(22)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [face(1, 34), const SizedBox(width: 10), Text(people.first, style: bold)]),
              const SizedBox(height: 10),
              LayoutBuilder(builder: (context, c) {
                // linear-gradient(135deg, …) over the box's corners.
                final w = c.maxWidth, h = 260.0, ang = 135 * math.pi / 180;
                final dx = math.sin(ang), dy = -math.cos(ang), len = (w * dx).abs() + (h * dy).abs();
                final hx = dx * len / w, hy = dy * len / h;
                return Container(
                  height: h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(begin: Alignment(-hx, -hy), end: Alignment(hx, hy), colors: [cmix(ha, .45, hb), cmix(ha, .15, hb)]),
                  ),
                );
              }),
              const SizedBox(height: 10),
              Text(words.join(' · '), style: body.copyWith(fontSize: 13, color: cmix(hi, .6, transparent))),
            ]),
          ),
        ];
      case 'travel':
        final route = ((a['route'] as List?) ?? const ['LIS', 'NYC']).cast<String>();
        Widget end(String label, String code) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: small.copyWith(color: cmix(hi, .55, transparent))),
              Text(code, maxLines: 1, style: SplashFonts.grotesk(size: 30, weight: FontWeight.w700, color: hi, height: SplashFonts.normalHeight(SplashFace.grotesk, 30))),
            ]);
        parts = [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(22)),
            child: Row(children: [
              Expanded(child: end('From', route[0])),
              const SizedBox(width: 8),
              Container(width: 28, height: 2, color: ha),
              const SizedBox(width: 8),
              Expanded(child: end('To', route[1])),
            ]),
          ),
          for (var r = 0; r < 2; r++)
            Row(children: [
              for (var k = 0; k < 2; k++) ...[
                if (k > 0) const SizedBox(width: 12),
                Expanded(
                  child: r * 2 + k < words.length
                      ? Container(
                          height: 150,
                          padding: const EdgeInsets.all(12),
                          alignment: Alignment.bottomLeft,
                          decoration: BoxDecoration(color: cmix(ha, (18 + (r * 2 + k) * 12) / 100, hb), borderRadius: BorderRadius.circular(20)),
                          child: Text(words[r * 2 + k], maxLines: 1, style: bold),
                        )
                      : const SizedBox(),
                ),
              ],
            ]),
        ];
      case 'learning':
        const ml = [40.0, 120.0, 180.0, 110.0, 50.0];
        parts = [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (var i = 0; i < 5; i++) ...[
                if (i > 0) const SizedBox(height: 14),
                Padding(
                  padding: EdgeInsets.only(left: ml[i]),
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < 3 ? ha : cmix(hi, .08, hb),
                      boxShadow: i == 2 ? [BoxShadow(color: cmix(ha, .25, transparent), spreadRadius: 8)] : null,
                    ),
                  ),
                ),
              ],
            ]),
          ),
          card(a.sale ?? 'Day 12', words.isNotEmpty ? words.first : 'Lesson', a.tagline),
        ];
      case 'entertainment': // a hero title over the brand's colours, then a row of posters
        final heroTitle = (a['heroTitle'] as String?) ?? words.first;
        parts = [
          LayoutBuilder(builder: (context, c) {
            // .cat-hero: min-height 190, content at the bottom; linear-gradient(160deg, …).
            final size = Size(c.maxWidth, 190);
            return Container(
              height: 190,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: cssLinear(160, size, [cmix(a.accent, .55, a.bg), a.bg]),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Opacity(opacity: .75, child: Text(a.sale ?? 'New season', maxLines: 1, style: body.copyWith(fontSize: 12, color: a.ink))),
                const SizedBox(height: 4),
                Text(heroTitle, maxLines: 1, style: SplashFonts.display(size: 26, color: a.ink, height: SplashFonts.normalHeight(SplashFace.display, 26))),
                const SizedBox(height: 4),
                Opacity(opacity: .8, child: Text(a.tagline, maxLines: 1, style: body.copyWith(fontSize: 13, color: a.ink))),
              ]),
            );
          }),
          // .cat-label: font 600 15px sans (line-height normal).
          Text((a['rowTitle'] as String?) ?? 'Continue watching',
              maxLines: 1, style: SplashFonts.sans(size: 15, weight: FontWeight.w600, color: hi, height: SplashFonts.normalHeight(SplashFace.sans, 15))),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: AspectRatio(
                  aspectRatio: 2 / 3,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    alignment: Alignment.bottomLeft,
                    decoration: BoxDecoration(color: cmix(ha, (28 + i * 14) / 100, hb), borderRadius: BorderRadius.circular(14)),
                    child: Text(i + 1 < words.length ? words[i + 1] : words.first,
                        maxLines: 1, style: SplashFonts.sans(size: 13, weight: FontWeight.w600, color: hi, height: SplashFonts.normalHeight(SplashFace.sans, 13))),
                  ),
                ),
              ),
            ],
          ]),
        ];
      case 'music': // now playing, then the queue
        parts = [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: a.bg, borderRadius: BorderRadius.circular(22)),
            // .cat-player: grid 76px 1fr, gap 6 14; the cover spans both rows,
            // the progress line sits under the text (column 2).
            child: Row(children: [
              Container(width: 76, height: 76, decoration: BoxDecoration(color: cmix(ha, .7, a.bg), borderRadius: BorderRadius.circular(14))),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                  Opacity(opacity: .75, child: Text(a.sale ?? 'Now playing', maxLines: 1, style: body.copyWith(fontSize: 12, color: a.ink))),
                  const SizedBox(height: 2),
                  // `font: 600 26px display` then font-size 22: line-height normal at 22.
                  Text((a['heroTitle'] as String?) ?? words.first,
                      maxLines: 1, style: SplashFonts.display(size: 22, color: a.ink, height: SplashFonts.normalHeight(SplashFace.display, 22))),
                  const SizedBox(height: 2),
                  Opacity(opacity: .8, child: Text(a.tagline, maxLines: 1, style: body.copyWith(fontSize: 13, color: a.ink))),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      height: 4,
                      color: cmix(a.ink, .22, transparent),
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: .38,
                        heightFactor: 1,
                        child: Container(decoration: BoxDecoration(color: ha, borderRadius: BorderRadius.circular(4))),
                      ),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
          list([for (var i = 0; i < 4; i++) (i < words.length ? words[i] : 'Track', const ['3:12', '2:48', '4:05', '3:37'][i])]),
        ];
      case 'games': // today's game, then the game tiles
        parts = [
          card(a.sale ?? 'Daily', (a['heroTitle'] as String?) ?? words.first, a.tagline),
          for (var r = 0; r < 2; r++)
            Row(children: [
              for (var k = 0; k < 2; k++) ...[
                if (k > 0) const SizedBox(width: 12),
                Expanded(
                  child: r * 2 + k < words.length
                      ? Container(
                          height: 150,
                          padding: const EdgeInsets.all(12),
                          alignment: Alignment.bottomLeft,
                          decoration: BoxDecoration(color: cmix(ha, (18 + (r * 2 + k) * 12) / 100, hb), borderRadius: BorderRadius.circular(20)),
                          child: Text(words[r * 2 + k], maxLines: 1, style: bold),
                        )
                      : const SizedBox(),
                ),
              ],
            ]),
        ];
      case 'news': // section chips, the top story, then headlines
        final heads = ((a['headlines'] as List?) ??
                const ['Council backs the new tram line', 'Markets close higher on rate hopes', 'A quieter summer for the city', 'What to watch this weekend'])
            .cast<String>();
        parts = [
          // .sp-home-chips: a row that does not wrap (the screen clips it).
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            child: Row(children: [
              for (var i = 0; i < words.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 12),
                  decoration: BoxDecoration(color: i == 0 ? hi : cmix(hi, .06, transparent), borderRadius: BorderRadius.circular(999)),
                  child: Text(words[i], maxLines: 1, style: body.copyWith(fontSize: 13, color: i == 0 ? hb : hi)),
                ),
              ],
            ]),
          ),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: a.bg, borderRadius: BorderRadius.circular(22)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Opacity(opacity: .75, child: Text(a.sale ?? 'Top story', maxLines: 1, style: body.copyWith(fontSize: 12, color: a.ink))),
              const SizedBox(height: 4),
              // The top story may run to two lines (a grid cell wraps). A title
              // within a few px of the card's width can break differently from
              // Chrome (Flutter's static Fraunces sets a little wider); no fixed
              // margin predicts Chrome's break, so this wraps as Flutter measures.
              Text((a['heroTitle'] as String?) ?? a.tagline, style: SplashFonts.display(size: 26, color: a.ink, height: SplashFonts.normalHeight(SplashFace.display, 26))),
            ]),
          ),
          // .cat-heads: a 56 × 44 thumbnail, then the headline (14 / 1.3, may wrap).
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20)),
            child: Column(children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: i > 0 ? BoxDecoration(border: Border(top: BorderSide(color: cmix(hi, .07, transparent)))) : null,
                  child: Row(children: [
                    Container(width: 56, height: 44, decoration: BoxDecoration(color: cmix(ha, .25, hb), borderRadius: BorderRadius.circular(10))),
                    const SizedBox(width: 10),
                    Expanded(child: Text(heads[i % heads.length], style: bold.copyWith(height: 1.3))),
                  ]),
                ),
              ],
            ]),
          ),
        ];
      case 'photo': // the latest shot, then the camera roll
        parts = [
          card(a.sale ?? 'Today', (a['heroTitle'] as String?) ?? words.first, a.tagline),
          // .cat-grid: 3 square tiles a row, gap 4, the grid's corners rounded.
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Column(children: [
              for (var r = 0; r < 3; r++) ...[
                if (r > 0) const SizedBox(height: 4),
                Row(children: [
                  for (var k = 0; k < 3; k++) ...[
                    if (k > 0) const SizedBox(width: 4),
                    Expanded(child: AspectRatio(aspectRatio: 1, child: ColoredBox(color: cmix(ha, (14 + ((r * 3 + k) * 13) % 46) / 100, hb)))),
                  ],
                ]),
              ],
            ]),
          ),
        ];
      case 'design': // the open canvas, the palette, then projects
        parts = [
          card(a.sale ?? 'Untitled', (a['heroTitle'] as String?) ?? words.first, a.tagline),
          Row(children: [
            for (var i = 0; i < 5; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Container(width: 44, height: 44, decoration: BoxDecoration(shape: BoxShape.circle, color: cmix(ha, (100 - i * 18) / 100, hi))),
            ],
          ]),
          for (var r = 0; r < 2; r++)
            Row(children: [
              for (var k = 0; k < 2; k++) ...[
                if (k > 0) const SizedBox(width: 12),
                Expanded(
                  child: r * 2 + k < words.length
                      ? Container(
                          height: 150,
                          padding: const EdgeInsets.all(12),
                          alignment: Alignment.bottomLeft,
                          decoration: BoxDecoration(color: cmix(ha, (18 + (r * 2 + k) * 12) / 100, hb), borderRadius: BorderRadius.circular(20)),
                          child: Text(words[r * 2 + k], maxLines: 1, style: bold),
                        )
                      : const SizedBox(),
                ),
              ],
            ]),
        ];
      case 'weather': // now, the next hours, the next days
        const hours = ['Now', '13', '14', '15', '16', '17'], temps = [21, 22, 22, 21, 19, 18];
        parts = [
          LayoutBuilder(builder: (context, box) {
            // .cat-hero.cat-wx: min-height 190, content at the bottom;
            // linear-gradient(180deg, a lighter sky, the sky).
            final size = Size(box.maxWidth, 190);
            return Container(
              height: 190,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: cssLinear(180, size, [cmix(a.bg, .72, const Color(0xFFFFFFFF)), a.bg]),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Opacity(opacity: .75, child: Text((a['city'] as String?) ?? 'Lisbon', maxLines: 1, style: body.copyWith(fontSize: 12, color: a.ink))),
                const SizedBox(height: 4),
                // `font: 600 26px display` then font-size 64, line-height 1.
                Text((a['temp'] as String?) ?? '21°', maxLines: 1, style: SplashFonts.display(size: 64, color: a.ink, height: 1)),
                const SizedBox(height: 4),
                Opacity(opacity: .8, child: Text(a.sale ?? a.tagline, maxLines: 1, style: body.copyWith(fontSize: 13, color: a.ink))),
              ]),
            );
          }),
          // .cat-hours: six columns in a panel; <small> is "smaller" (10 px).
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (var i = 0; i < 6; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Column(children: [
                    Text(hours[i], maxLines: 1, style: body.copyWith(fontSize: 10, color: cmix(hi, .55, transparent))),
                    const SizedBox(height: 6),
                    Container(width: 22, height: 22, decoration: BoxDecoration(shape: BoxShape.circle, color: ha)),
                    const SizedBox(height: 6),
                    Text('${temps[i]}°', maxLines: 1, style: bold.copyWith(fontSize: 12)),
                  ]),
                ),
              ],
            ]),
          ),
          list([for (var i = 0; i < 3; i++) (const ['Tomorrow', 'Wednesday', 'Thursday'][i], const ['23° / 15°', '20° / 14°', '18° / 12°'][i])]),
        ];
      case 'assistant': // a greeting, suggestions, the composer
        final prompt = SplashFonts.sans(size: 14, weight: FontWeight.w600, color: hi, height: SplashFonts.normalHeight(SplashFace.sans, 14));
        parts = [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a.sale ?? 'New chat', strutStyle: inlineStrut, style: small.copyWith(color: cmix(hi, .55, transparent))),
            Text((a['heroTitle'] as String?) ?? 'How can I help?', maxLines: 1, style: display(30)),
          ]),
          // .cat-prompts: two columns, gap 10 both ways.
          Column(children: [
            for (var r = 0; r < (words.length + 1) ~/ 2; r++) ...[
            if (r > 0) const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (var k = 0; k < 2; k++) ...[
                if (k > 0) const SizedBox(width: 10),
                Expanded(
                  child: r * 2 + k < words.length
                      ? Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: cmix(hi, .05, hb), borderRadius: BorderRadius.circular(16)),
                          child: Text(words[r * 2 + k], maxLines: 1, style: prompt),
                        )
                      : const SizedBox(),
                ),
              ],
            ]),
            ],
          ]),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
            decoration: BoxDecoration(
              color: cmix(hi, .04, hb),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: cmix(hi, .1, transparent)),
            ),
            child: Row(children: [
              Expanded(child: Text('Ask anything', maxLines: 1, style: body.copyWith(color: cmix(hi, .55, transparent)))),
              Container(width: 36, height: 36, decoration: BoxDecoration(shape: BoxShape.circle, color: ha)),
            ]),
          ),
        ];
      case 'services': // the next booking, the services, then pros nearby
        final people = ((a['people'] as List?) ?? const ['Ana R.', 'Marco T.', 'Priya S.']).cast<String>();
        parts = [
          card((a['cardLabel'] as String?) ?? 'Next booking', a.sale ?? 'Tomorrow', a.tagline),
          actions(),
          list([for (var i = 0; i < 3; i++) (people[i % people.length], const ['4.9 ★', '4.8 ★', '5.0 ★'][i])]),
        ];
      case 'estate': // filters, the featured home, then more listings
        parts = [
          chips(),
          LayoutBuilder(builder: (context, c) {
            // .cat-hero: min-height 190, content at the bottom; linear-gradient(160deg, …).
            final size = Size(c.maxWidth, 190);
            return Container(
              height: 190,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: cssLinear(160, size, [cmix(a.accent, .45, a.bg), a.bg]),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Opacity(opacity: .75, child: Text(a.sale ?? 'New listing', maxLines: 1, style: body.copyWith(fontSize: 12, color: a.ink))),
                const SizedBox(height: 4),
                Text((a['heroTitle'] as String?) ?? 'Riverside, 2 bed', maxLines: 1, style: SplashFonts.display(size: 26, color: a.ink, height: SplashFonts.normalHeight(SplashFace.display, 26))),
                const SizedBox(height: 4),
                Opacity(opacity: .8, child: Text(a.tagline, maxLines: 1, style: body.copyWith(fontSize: 13, color: a.ink))),
              ]),
            );
          }),
          list([for (var i = 0; i < 3; i++) (const ['Oak Street', 'Harbour View', 'Mill Lane'][i], const ['2 bd', '3 bd', '1 bd'][i])]),
        ];
      case 'medical': // the next appointment, quick actions, then today
        parts = [
          card((a['cardLabel'] as String?) ?? 'Next up', a.sale ?? 'Tue 9:30', a.tagline),
          actions(),
          list([for (var i = 0; i < 3; i++) (const ['Dr. Lee', 'Lab results', 'Refill'][i], const ['Tue 9:30', 'Ready', '2 left'][i])]),
        ];
      case 'pets': // the pet, the care actions, then today's care
        parts = [
          card((a['cardLabel'] as String?) ?? 'Your pet', a.sale ?? 'Milo', a.tagline),
          actions(),
          list([for (var i = 0; i < 3; i++) (const ['Breakfast', 'Walk', 'Meds'][i], const ['8:00', '12:30', '19:00'][i])]),
        ];
      case 'auto': // the car, quick actions, then what is due
        parts = [
          card((a['cardLabel'] as String?) ?? 'Your car', a.sale ?? 'Ready to drive', a.tagline),
          actions(),
          list([for (var i = 0; i < 3; i++) (const ['Service', 'Charging', 'Last trip'][i], const ['In 600 km', '82%', 'Today'][i])]),
        ];
      case 'jobs': // filters, the top match, then more roles
        parts = [
          chips(),
          card((a['cardLabel'] as String?) ?? 'For you', a.sale ?? '12 new matches', a.tagline),
          list([for (var i = 0; i < 3; i++) (const ['Product designer', 'Line cook', 'Data analyst'][i], const ['Remote', '2 km', 'Hybrid'][i])]),
        ];
      case 'events': // the featured event, then what is on
        parts = [
          LayoutBuilder(builder: (context, c) {
            // .cat-hero: min-height 190, content at the bottom; linear-gradient(160deg, …).
            final size = Size(c.maxWidth, 190);
            return Container(
              height: 190,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: cssLinear(160, size, [cmix(a.accent, .50, a.bg), a.bg]),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Opacity(opacity: .75, child: Text(a.sale ?? 'This weekend', maxLines: 1, style: body.copyWith(fontSize: 12, color: a.ink))),
                const SizedBox(height: 4),
                Text((a['heroTitle'] as String?) ?? 'Live at the Arena', maxLines: 1, style: SplashFonts.display(size: 26, color: a.ink, height: SplashFonts.normalHeight(SplashFace.display, 26))),
                const SizedBox(height: 4),
                Opacity(opacity: .8, child: Text(a.tagline, maxLines: 1, style: body.copyWith(fontSize: 13, color: a.ink))),
              ]),
            );
          }),
          // .cat-tiles: two columns, 150 px tiles, gap 12 both ways.
          Column(children: [
            for (var r = 0; r < (words.length + 1) ~/ 2; r++) ...[
              if (r > 0) const SizedBox(height: 12),
              Row(children: [
                for (var k = 0; k < 2; k++) ...[
                  if (k > 0) const SizedBox(width: 12),
                  Expanded(
                    child: r * 2 + k < words.length
                        ? Container(
                            height: 150,
                            padding: const EdgeInsets.all(12),
                            alignment: Alignment.bottomLeft,
                            decoration: BoxDecoration(color: cmix(ha, (18 + (r * 2 + k) * 12) / 100, hb), borderRadius: BorderRadius.circular(20)),
                            child: Text(words[r * 2 + k], maxLines: 1, style: bold),
                          )
                        : const SizedBox(),
                  ),
                ],
              ]),
            ],
          ]),
        ];
      case 'sports': // the live game, the sections, then fixtures
        parts = [
          card(a.sale ?? 'Live', (a['heroTitle'] as String?) ?? '2 – 1', a.tagline),
          chips(),
          list([for (var i = 0; i < 3; i++) (const ['Rovers v City', 'United v Town', 'Athletic v Park'][i], const ['18:30', 'FT', 'Sat'][i])]),
        ];
      case 'dating': // today's pick card, the sections, then matches
        parts = [
          card(a.sale ?? 'Today', (a['heroTitle'] as String?) ?? 'Say hello', a.tagline),
          chips(),
          list([for (var i = 0; i < 3; i++) (const ['Sam', 'Alex', 'Robin'][i], const ['New', '2 h', 'Fri'][i])]),
        ];
      default: // productivity
        final tasks = ((a['tasks'] as List?) ?? words).cast<String>();
        parts = [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a.sale ?? 'Today', strutStyle: inlineStrut, style: small.copyWith(color: cmix(hi, .55, transparent))),
            Text((a['heroTitle'] as String?) ?? 'Good morning', maxLines: 1, style: display(30)),
          ]),
          list([for (var i = 0; i < 5; i++) (tasks[i % tasks.length], null)], tasks: true),
        ];
    }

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
                for (final p in parts) ...[const SizedBox(height: 14), p],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// The health home's three activity rings (track + arc, from 12 o'clock).
class _RingsPainter extends CustomPainter {
  _RingsPainter(this.accent, this.radii, this.frac);
  final Color accent;
  final List<double> radii, frac;
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    for (var i = 0; i < radii.length; i++) {
      final r = radii[i];
      canvas.drawCircle(c, r, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = cmix(accent, .22, transparent));
      final arc = Path()..addArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2, 2 * math.pi * frac[i]);
      canvas.drawPath(
          drawnPath(arc, 1),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 9
            ..strokeCap = StrokeCap.round
            ..color = accent.withValues(alpha: 1 - i * .22));
    }
  }

  @override
  bool shouldRepaint(_RingsPainter o) => o.accent != accent;
}
