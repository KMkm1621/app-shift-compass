import '../engine/model.dart';

// variants/premium.js — the layout-only premium designs whose layouts the engine has (no scene,
// no 3D hero). Ported: au-keypad (keypad). The others use the hero layouts (phase 2c).
const List<AuthDesign> layoutDesigns = [
  AuthDesign(
    id: 'au-keypad',
    family: 'keypad',
    name: 'Keypad',
    sample: 'delivery',
    stageTone: 'deep',
    line:
        "No form at all: a big number on a hairline and the screen's own keys. Digits pop in, the code ring glides from cell to cell and closes into one pill, then you set a PIN.",
    methods: ['phone'],
    axes: AuAxes(
      field: 'underline',
      label: 'above',
      h: 56,
      r: 14,
      btn: 'pill',
      loading: 'spinner',
      success: 'check',
      social: 'row',
      code: 'box',
      logo: 'top-sm',
      type: 'grotesk',
      terms: 'notice',
    ),
  ),
];
