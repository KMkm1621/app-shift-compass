import 'package:flutter/widgets.dart';

/// One headline word's box in the copy column (px), on line [line].
@immutable
class AuWordBox {
  const AuWordBox(this.text, this.x, this.line, this.width);
  final String text;
  final double x, width;
  final int line;
}

/// CSS `unicode-bidi: plaintext` (the kit's words): a paragraph takes the
/// direction of its first strong character — an English headline in a
/// right-to-left app stays left to right, aligned left. [fallback] when it
/// has none.
TextDirection auPlainDir(String text, TextDirection fallback) {
  for (final r in text.runes) {
    final rtl =
        (r >= 0x0590 && r <= 0x08FF) ||
        (r >= 0xFB1D && r <= 0xFDFF) ||
        (r >= 0xFE70 && r <= 0xFEFF) ||
        (r >= 0x10800 && r <= 0x10FFF) ||
        (r >= 0x1E800 && r <= 0x1EFFF);
    if (rtl) return TextDirection.rtl;
    final ltr =
        (r >= 0x41 && r <= 0x5A) ||
        (r >= 0x61 && r <= 0x7A) ||
        (r >= 0xC0 && r <= 0x2FF && r != 0xD7 && r != 0xF7) ||
        (r >= 0x370 && r <= 0x58F) ||
        (r >= 0x0900 && r <= 0x1FFF) ||
        (r >= 0x3040 && r <= 0xD7FF);
    if (ltr) return TextDirection.ltr;
  }
  return fallback;
}

/// Lays a text out as CSS does for the kit's words.
abstract final class AuText {
  static TextPainter _tp(
    String text,
    TextStyle style,
    double width,
    TextDirection dir, {
    TextAlign align = TextAlign.start,
  }) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: dir,
    textAlign: align,
  )..layout(maxWidth: width);

  static int lines(
    String text,
    TextStyle style,
    double width,
    TextDirection dir,
  ) {
    final tp = _tp(text, style, width, dir);
    final n = tp.computeLineMetrics().length;
    tp.dispose();
    return n;
  }

  /// The widths of [words] laid out as the kit's headline lays them out:
  /// each word its own inline-block (engine.js `kineticWords`), shaped alone,
  /// one space of [style] between them.
  static (List<double> words, double space) _wordWidths(
    List<String> words,
    TextStyle style,
    TextDirection dir,
  ) {
    final ws = <double>[];
    for (final w in words) {
      final tp = _tp(w, style, double.infinity, dir);
      // the line's exact advance (TextPainter.width is ceiled to whole px)
      final m = tp.computeLineMetrics();
      ws.add(m.isEmpty ? tp.width : m.first.width);
      tp.dispose();
    }
    final sp = TextPainter(
      text: TextSpan(text: 'x x', style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final space =
        sp.getOffsetForCaret(const TextPosition(offset: 2), Rect.zero).dx -
        sp.getOffsetForCaret(const TextPosition(offset: 1), Rect.zero).dx;
    sp.dispose();
    return (ws, space);
  }

  /// Chrome's greedy line breaker over break candidates: the line starting
  /// at candidate `s` ends at the last candidate whose line still fits
  /// [width]. [lineW] (s, e) is a line's width. Returns the end candidate of
  /// each line (the last is `n`), or null past [maxLines].
  static List<int>? _greedy(
    int n,
    double Function(int s, int e) lineW,
    double width, {
    int? maxLines,
  }) {
    final ends = <int>[];
    var s = 0;
    while (s < n) {
      var e = s + 1;
      while (e < n && lineW(s, e + 1) <= width + _eps) {
        e++;
      }
      ends.add(e);
      if (maxLines != null && ends.length > maxLines) return null;
      s = e;
    }
    return ends;
  }

  /// LayoutUnit's epsilon (1/64 px): Chrome's line breaker fits a line that
  /// overflows by less.
  static const double _eps = 1 / 64;

  /// Blink's `ScoreLineBreaker` (`score_line_breaker.cc`, Chrome 120+), the
  /// Knuth–Plass search Chrome runs for `text-wrap: balance` and `pretty`.
  /// Candidates 0..n (0 the paragraph's start, n its end); [lineW] (s, e) the
  /// width of a line from s to e; [penalty] per candidate. A line wider than
  /// [width] is overfull; every line scores (width − line)² (`balance`), or
  /// every line but the last (`pretty`, where the last costs 4 × the penalty
  /// of where it starts). The break before the last candidate (an orphan)
  /// costs 10000 more. Returns each line's end candidate.
  static List<int> _score(
    int n,
    double Function(int s, int e) lineW,
    double width,
    double fontSize, {
    required bool balanced,
  }) {
    const overfull = 1e12;
    final pen = List<double>.filled(n + 1, 0);
    if (n >= 2) pen[n - 1] += 10000; // kOrphansPenalty
    final linePenalty = width * fontSize * 4; // hyphen_penalty × 2
    final score = List<double>.filled(n + 1, double.infinity),
        prev = List<int>.filled(n + 1, 0);
    score[0] = 0;
    for (var e = 1; e <= n; e++) {
      final last = e == n;
      var best = double.infinity;
      var bestPrev = 0;
      for (var s = 0; s < e; s++) {
        if (score[s] == double.infinity) continue;
        final delta = width + _eps - lineW(s, e);
        double ws = 0, add = 0;
        if (delta < 0) {
          ws = overfull;
        } else if (last && !balanced) {
          add = 4 * pen[s]; // kLastLinePenaltyMultiplier
        } else {
          ws = delta * delta;
        }
        final sc = score[s] + ws + add;
        if (sc <= best) {
          best = sc;
          bestPrev = s;
        }
      }
      score[e] = best + pen[e] + linePenalty;
      prev[e] = bestPrev;
    }
    final ends = <int>[];
    for (var e = n; e > 0; e = prev[e]) {
      ends.add(e);
    }
    return ends.reversed.toList();
  }

  /// CSS `text-wrap: balance` for the headline's words ([words] of widths,
  /// [space] apart, in a column [width] wide), as Chrome breaks them: the
  /// greedy line count first (balance gives up past 6 lines); with three or
  /// more break opportunities, Blink's score line breaker (all lines scored
  /// against the full width, the orphan penalty on the last break); with
  /// fewer, or when the scores give another line count, Blink's bisection
  /// (`ParagraphLineBreaker::AttemptParagraphBalancing`: the narrowest width,
  /// to 1 px, from .8 × the average line up, that keeps the line count, then
  /// greedy). Returns the index of the first word of each line after the first.
  static List<int> balanceBreaks(
    List<double> words,
    double space,
    double width,
    double fontSize,
  ) {
    final n = words.length;
    if (n < 2) return const [];
    final x0 = <double>[], x1 = <double>[];
    var x = 0.0;
    for (final w in words) {
      x0.add(x);
      x1.add(x + w);
      x += w + space;
    }
    // candidate i = before word i (0 = start, n = end)
    double lineW(int s, int e) => x1[e - 1] - x0[s];
    List<int> starts(List<int> ends) => [
      for (final e in ends.take(ends.length - 1)) e,
    ];
    final greedy = _greedy(n, lineW, width, maxLines: 6);
    if (greedy == null) return starts(_greedy(n, lineW, width)!);
    if (greedy.length <= 1) return const [];
    if (n + 1 >= 5) {
      final ends = _score(n, lineW, width, fontSize, balanced: true);
      if (ends.length == greedy.length) return starts(ends);
    }
    // the bisection
    var sum = 0.0, s = 0;
    for (final e in greedy) {
      sum += lineW(s, e);
      s = e;
    }
    var lower = (sum / greedy.length * .8 * 64).roundToDouble() / 64,
        upper = width;
    while (lower + 1 < upper) {
      final mid = ((upper + lower) / 2 * 64).floorToDouble() / 64;
      final g = _greedy(n, lineW, mid, maxLines: greedy.length);
      if (g == null) {
        lower = mid;
      } else {
        upper = mid;
      }
    }
    return starts(_greedy(n, lineW, upper)!);
  }

  /// The headline's lines as Chrome breaks them (`text-wrap: balance` over
  /// per-word inline-blocks): each line's words.
  static List<List<String>> balanceLines(
    String text,
    TextStyle style,
    double width,
    TextDirection dir,
  ) {
    final words = text
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return const [];
    final (ws, space) = _wordWidths(words, style, dir);
    final br = balanceBreaks(ws, space, width, style.fontSize ?? 14);
    final out = <List<String>>[];
    var s = 0;
    for (final b in [...br, words.length]) {
      out.add(words.sublist(s, b));
      s = b;
    }
    return out;
  }

  /// Line-break opportunities in a body text (UAX #14 for the kit's
  /// copy): after a run of spaces, and after a hyphen that follows a letter
  /// and comes before a letter (`drive-thru`, not `-5`). Each is (the offset
  /// the next line starts at, the end of the word before it, spaces
  /// excluded); the last is the text's end.
  static List<(int next, int end)> _opportunities(String text) {
    final out = <(int, int)>[];
    bool letter(int i) =>
        i >= 0 &&
        i < text.length &&
        RegExp(r'[\p{L}\p{M}]', unicode: true).hasMatch(text[i]);
    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      if (ch == ' ') {
        var j = i;
        while (j < text.length && text[j] == ' ') {
          j++;
        }
        if (i > 0 && j < text.length) out.add((j, i));
        i = j - 1;
      } else if ((ch == '-' || ch == '‐') && letter(i - 1) && letter(i + 1)) {
        out.add((i + 1, i + 1));
      }
    }
    var end = text.length;
    while (end > 0 && text[end - 1] == ' ') {
      end--;
    }
    out.add((text.length, end));
    return out;
  }

  /// CSS `text-wrap: pretty` (the body), as Chrome 120+ does it: the greedy
  /// lines stay unless the last line is shorter than a third of [width] and
  /// cannot break inside (one word: `drive-thru.` can, so it stays alone);
  /// then Blink's score line breaker re-breaks the last ≤ 4 lines (each line
  /// but the last scored (width − line)², the orphan penalty on the last
  /// break), keeping the line count. Returns the offsets where lines after
  /// the first start, or null when the greedy lines stand (and for a
  /// right-to-left paragraph).
  static List<int>? prettyBreaks(
    String text,
    TextStyle style,
    double width,
    TextDirection dir,
  ) {
    if (dir == TextDirection.rtl || text.trim().isEmpty) return null;
    final ops = _opportunities(text);
    final tp = _tp(text, style, double.infinity, dir);
    double pos(int o) =>
        tp.getOffsetForCaret(TextPosition(offset: o), Rect.zero).dx;
    final noBreak = [0.0, for (final (next, _) in ops) pos(next)];
    final ifBreak = [0.0, for (final (_, end) in ops) pos(end)];
    tp.dispose();
    final n = ops.length;
    // candidate 0 = start, i = after opportunity i − 1
    double lineW(int s, int e) => ifBreak[e] - noBreak[s];
    final greedy = _greedy(n, lineW, width)!;
    if (greedy.length < 2) return null;
    final lastStart = greedy[greedy.length - 2];
    final lastW = lineW(lastStart, n);
    if (!(lastW < width / 3 && n - lastStart == 1)) return null;
    // the last ≤ 4 lines (kMaxLinesForOptimal)
    final first = greedy.length > 4 ? greedy[greedy.length - 5] : 0;
    final m = n - first;
    if (m + 1 < 5) return null; // fewer than 3 break opportunities
    final ends = _score(
      m,
      (s, e) => lineW(s + first, e + first),
      width,
      style.fontSize ?? 14,
      balanced: false,
    ).map((e) => e + first).toList();
    if (ends.length != (greedy.length > 4 ? 4 : greedy.length)) return null;
    final all = [
      ...greedy.take(greedy.length > 4 ? greedy.length - 4 : 0),
      ...ends,
    ];
    if (_listEq(all, greedy)) return null;
    return [for (final e in all.take(all.length - 1)) ops[e - 1].$1];
  }

  static bool _listEq(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// The body's text with Chrome's `text-wrap: pretty` breaks made hard
  /// ([prettyBreaks]; a space at a break becomes the newline), or null when
  /// the greedy lines stand.
  static String? prettyText(
    String text,
    TextStyle style,
    double width,
    TextDirection dir,
  ) {
    final br = prettyBreaks(text, style, width, dir);
    if (br == null) return null;
    final b = StringBuffer();
    var s = 0;
    for (final o in br) {
      var e = o;
      while (e > s && text[e - 1] == ' ') {
        e--;
      }
      b
        ..write(text.substring(s, e))
        ..write('\n');
      s = o;
    }
    b.write(text.substring(s));
    return b.toString();
  }

  /// The headline's words, balanced ([balanceLines]), as boxes in a column
  /// [width] wide (start-aligned, or [center]ed per line as
  /// `text-align: center`). Each word is shaped alone, as each is its own
  /// inline-block in the HTML.
  static List<AuWordBox> headline(
    String text,
    TextStyle style,
    double width,
    TextDirection dir, {
    bool center = false,
  }) {
    final lines = balanceLines(text, style, width, dir);
    if (lines.isEmpty) return const [];
    final all = [for (final l in lines) ...l];
    final (ws, space) = _wordWidths(all, style, dir);
    final out = <AuWordBox>[];
    var k = 0;
    for (final (li, l) in lines.indexed) {
      final widths = ws.sublist(k, k + l.length);
      final lw = widths.fold(0.0, (a, b) => a + b) + space * (l.length - 1);
      // Lines sit in the full column: aligned as CSS would.
      final left = center
          ? (width - lw) / 2
          : (dir == TextDirection.rtl ? width - lw : 0.0);
      var x = dir == TextDirection.rtl ? left + lw : left;
      for (final (i, w) in l.indexed) {
        if (dir == TextDirection.rtl) {
          x -= widths[i];
          out.add(AuWordBox(w, x, li, widths[i]));
          x -= space;
        } else {
          out.add(AuWordBox(w, x, li, widths[i]));
          x += widths[i] + space;
        }
      }
      k += l.length;
    }
    return out;
  }
}
