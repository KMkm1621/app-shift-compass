import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A column at least [minHeight] tall whose [AuGrowSlot]s take the room left
/// (each at least its own minimum) — `.au-screen { min-height: 100%; display:
/// flex; flex-direction: column }` with `.au-grow { flex: 1; min-height: 16px }`.
/// Children are stretched to the column's width. Unlike `IntrinsicHeight`, it
/// never asks its children for intrinsic sizes, so blocks may use LayoutBuilder.
class AuMinColumn extends MultiChildRenderObjectWidget {
  const AuMinColumn({super.key, required this.minHeight, super.children});
  final double minHeight;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMinColumn(minHeight);
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderMinColumn).minHeight = minHeight;
}

/// A spacer in an [AuMinColumn] (`.au-grow`).
class AuGrowSlot extends ParentDataWidget<_MinColumnData> {
  const AuGrowSlot({
    super.key,
    this.min = 16,
    super.child = const SizedBox.shrink(),
  });
  final double min;
  @override
  void applyParentData(RenderObject r) {
    final d = r.parentData! as _MinColumnData;
    if (d.grow != min) {
      d.grow = min;
      r.parent?.markNeedsLayout();
    }
  }

  @override
  Type get debugTypicalAncestorWidgetClass => AuMinColumn;
}

class _MinColumnData extends ContainerBoxParentData<RenderBox> {
  /// The spacer's minimum, or null for a block.
  double? grow;
}

class _RenderMinColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _MinColumnData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _MinColumnData> {
  _RenderMinColumn(this._minHeight);
  double _minHeight;
  set minHeight(double v) {
    if (v == _minHeight) return;
    _minHeight = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _MinColumnData) {
      child.parentData = _MinColumnData();
    }
  }

  @override
  void performLayout() {
    final w = constraints.maxWidth;
    var fixed = 0.0;
    var nGrow = 0;
    for (var ch = firstChild; ch != null; ch = childAfter(ch)) {
      final d = ch.parentData! as _MinColumnData;
      if (d.grow != null) {
        nGrow++;
        continue;
      }
      ch.layout(BoxConstraints(minWidth: w, maxWidth: w), parentUsesSize: true);
      fixed += ch.size.height;
    }
    final room = math.max(0.0, _minHeight - fixed);
    var y = 0.0;
    for (var ch = firstChild; ch != null; ch = childAfter(ch)) {
      final d = ch.parentData! as _MinColumnData;
      if (d.grow != null) {
        final h = math.max(d.grow!, nGrow == 0 ? 0.0 : room / nGrow);
        ch.layout(
          BoxConstraints.tightFor(width: w, height: h),
          parentUsesSize: true,
        );
      }
      d.offset = Offset(0, y);
      y += ch.size.height;
    }
    size = constraints.constrain(Size(w, math.max(_minHeight, y)));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
