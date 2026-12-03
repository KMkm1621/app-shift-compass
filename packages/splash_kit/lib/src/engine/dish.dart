import 'package:flutter/widgets.dart';

import 'css.dart';
import 'splash.dart';

// Food photos cropped to a round plate — the HTML food files' `plate()` /
// `dish()` helpers, in one place. The HTML has three ways of saying where
// the plate sits in a photo, and each splash keeps the one its file uses
// (they place the photo differently, so they are not interchangeable):
//
// * the `DISH` table (food-a.js `plate(src, B, k)`): the default;
// * a pixel circle in the source photo (food-d.js `plate(src, size, CROP.x)`):
//   [PlateCrop.px];
// * `object-fit: cover` + `object-position` + `scale(z)` from the `POS` table
//   (food-e.js `dish(src, size)`): [PlateCrop.zoomed].

/// Where the plate sits in a food photo, for [SplashDish.plate].
@immutable
sealed class PlateCrop {
  const PlateCrop();

  /// A plate's circle in its source photo: the photo is [w] × [h] px, the
  /// circle's centre [cx], [cy] and radius [r] (food-d.js `CROP`). The photo
  /// is scaled so that circle fills the plate.
  const factory PlateCrop.px(double w, double h, double cx, double cy, double r) = PlateCropPx;

  /// `object-fit: cover; object-position: x y; transform: scale(zoom)`
  /// ([pos] as fractions, 50 % 50 % = (.5, .5)).
  const factory PlateCrop.cover({Offset pos, double zoom}) = PlateCropCover;

  /// The plate from the `DISH` table (food-a.js): centre and diameter as
  /// fractions of the photo's width / height, plus height / width. [k] > 1
  /// crops inside the rim. Photos not in the table are cover-fit.
  static const PlateCrop table = PlateCropTable._();

  /// The photo's own entry of the `POS` table (food-e.js): cover-fit at its
  /// object-position, zoomed by its factor (50 % 50 %, 1 when absent).
  static const PlateCrop zoomed = PlateCropZoomed._();
}

/// See [PlateCrop.px].
class PlateCropPx extends PlateCrop {
  const PlateCropPx(this.w, this.h, this.cx, this.cy, this.r);
  final double w, h, cx, cy, r;
}

/// See [PlateCrop.cover].
class PlateCropCover extends PlateCrop {
  const PlateCropCover({this.pos = const Offset(.5, .5), this.zoom = 1});
  final Offset pos;
  final double zoom;
}

/// See [PlateCrop.table].
class PlateCropTable extends PlateCrop {
  const PlateCropTable._();
}

/// See [PlateCrop.zoomed].
class PlateCropZoomed extends PlateCrop {
  const PlateCropZoomed._();
}

/// food-a.js `DISH`: where the plate sits in each photo — centre x, centre
/// y, plate diameter (fractions of the image width / height), image height /
/// width.
const Map<String, List<double>> dishTable = {
  'pizza': [.47, .49, .89, 1],
  'ramen': [.52, .49, .8, 1.5],
  'salad': [.51, .49, .71, 1],
  'poke_bowl': [.5, .5, .75, 1.4975],
  'latte': [.37, .5, .42, .6667],
  'noodles': [.34, .52, .69, .6667],
  'pasta': [.5, .5, .98, 1.424],
  'curry': [.48, .5, .56, .6667],
  'dumplings': [.43, .42, .4, .6667],
};

/// food-e.js `POS`: each photo's dish centre (object-position) and how far
/// to zoom so the plate fills a circle.
const Map<String, PlateCropCover> dishZoom = {
  'pasta': PlateCropCover(pos: Offset(.5, .16), zoom: 1.15),
  'ramen': PlateCropCover(pos: Offset(.5, .35), zoom: 1.35),
  'curry': PlateCropCover(pos: Offset(.5, .5), zoom: 1.35),
  'salad': PlateCropCover(pos: Offset(.5, .5), zoom: 1.4),
  'tacos': PlateCropCover(pos: Offset(.5, .55), zoom: 1.05),
  'noodles': PlateCropCover(pos: Offset(.11, .5), zoom: 1.1),
  'poke_bowl': PlateCropCover(pos: Offset(.5, .65), zoom: 1.3),
  'burrito': PlateCropCover(pos: Offset(.8, .5), zoom: 1.1),
  'croissant': PlateCropCover(pos: Offset(.5, .5), zoom: 1.15),
  'cake': PlateCropCover(pos: Offset(.5, .5), zoom: 1.5),
  'sushi': PlateCropCover(pos: Offset(.8, .5), zoom: 1.25),
  'pizza': PlateCropCover(pos: Offset(.5, .5), zoom: 1.1),
  'dumplings': PlateCropCover(pos: Offset(.95, .5), zoom: 1.45),
  'donut': PlateCropCover(pos: Offset(.5, .35), zoom: 1.6),
  'cookies': PlateCropCover(pos: Offset(.5, .5), zoom: 1.25),
  'pancakes': PlateCropCover(pos: Offset(.5, .5), zoom: 1.15),
};

/// The plate helpers on the splash context.
extension SplashDish on SplashCtx {
  /// Food photo [i] cropped to a round plate [size] px across (the HTML's
  /// `plate()` / `dish()`), with an optional [shadow] (`box-shadow` on the
  /// circle). [crop] says where the plate sits in the photo (default: the
  /// `DISH` table); [k] is the table's rim crop (food-a.js `k`, 1.04).
  Widget plate(int i, double size, {PlateCrop crop = PlateCrop.table, double k = 1.04, BoxShadow? shadow}) {
    final path = a.img(i);
    // The crop tables are for the kit's own photos; the app's photos are
    // centred, cover-fit.
    final Widget photo = a.hasAppImages && crop is! PlateCropPx ? _cover(i, const PlateCropCover()) : switch (crop) {
      PlateCropTable() => _table(i, path, size, k),
      PlateCropPx() => _px(i, size, crop),
      PlateCropCover() => _cover(i, crop),
      PlateCropZoomed() => _cover(i, dishZoom[RegExp(r'([a-z_]+)\.webp$').firstMatch(path)?.group(1)] ?? const PlateCropCover()),
    };
    final Widget w = ClipOval(child: SizedBox.square(dimension: size, child: photo));
    if (shadow == null) return w;
    return DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [shadow]), child: w);
  }

  // food-a.js: `background: url() x y / W H no-repeat`, every number toFixed(1).
  Widget _table(int i, String path, double b, double k) {
    final d = dishTable[RegExp(r'food/([a-z_]+)\.').firstMatch(path)?.group(1)];
    if (d == null) return img(i, width: b, height: b, fit: BoxFit.cover);
    final w = b * k / d[2], h = w * d[3], x = b / 2 - d[0] * w, y = b / 2 - d[1] * h;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(left: toFixed(x), top: toFixed(y), width: toFixed(w), height: toFixed(h), child: img(i, fit: BoxFit.fill)),
    ]);
  }

  // food-d.js: an absolutely placed <img>, every number toFixed(1).
  Widget _px(int i, double size, PlateCropPx k) {
    final s = size / (2 * k.r);
    final w = toFixed(k.w * s), h = toFixed(k.h * s);
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(left: toFixed(-(k.cx - k.r) * s), top: toFixed(-(k.cy - k.r) * s), width: w, height: h, child: img(i, width: w, height: h, fit: BoxFit.fill)),
    ]);
  }

  // food-e.js: cover + object-position, then scale(z) about the centre.
  Widget _cover(int i, PlateCropCover k) {
    final photo = img(i, fit: BoxFit.cover, alignment: objectPosition(k.pos.dx, k.pos.dy));
    return k.zoom == 1 ? photo : Transform.scale(scale: k.zoom, child: photo);
  }
}
