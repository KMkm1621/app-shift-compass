import '../engine/model.dart';

// variants/clean.js — clean designs (CLEAN.md): a white page, one main button,
// nothing extra. The same flow and screens, four looks. Only two use a
// gradient (Violet: the button; Sky: a soft wash at the top).
const _axes = AuAxes(
  field: 'outlined',
  label: 'above',
  h: 52,
  r: 12,
  btn: 'solid',
  loading: 'spinner',
  success: 'check',
  social: 'stack',
  logo: 'top-sm',
  type: 'sans',
  strength: 'bar',
  terms: 'box',
  errfx: 'grow',
  reveal: 'eye',
  focusfx: 'ring',
);
const _line =
    'A white page and nothing extra: logo, headline, fields, one main button. Sign in, create account with a verified email, and a full forgot-password flow.';

final List<AuthDesign> cleanDesigns = [
  const AuthDesign(
    id: 'au-clean',
    family: 'clean',
    name: 'Clean · Indigo',
    sample: 'retail',
    palette: {'primary': '#4f46e5'},
    axes: _axes,
    line: _line,
  ),
  AuthDesign(
    id: 'au-clean-violet',
    family: 'clean',
    name: 'Clean · Violet gradient',
    sample: 'resale',
    palette: const {'primary': '#6d28d9', 'grad': '#b832c9'},
    look: 'grad',
    axes: _axes.copyWith(r: 14),
    line: '$_line The main button is a soft violet-to-fuchsia gradient.',
  ),
  AuthDesign(
    id: 'au-clean-mono',
    family: 'clean',
    name: 'Clean · Mono',
    sample: 'luxury',
    palette: const {'primary': '#111114'},
    axes: _axes.copyWith(r: 10),
    line: '$_line Black and white only.',
  ),
  AuthDesign(
    id: 'au-clean-sky',
    family: 'clean',
    name: 'Clean · Sky',
    sample: 'investing',
    palette: const {'primary': '#0062d6', 'wash': '#e6f0ff'},
    look: 'wash',
    axes: _axes.copyWith(btn: 'pill', r: 26),
    line:
        '$_line Pill fields and buttons; a soft sky wash at the top of the page.',
  ),
];
