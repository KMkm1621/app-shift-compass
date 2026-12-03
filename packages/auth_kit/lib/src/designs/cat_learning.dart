import '../engine/model.dart';

// variants/cat-learning.js and variants/cat-learning-2.js: the learning designs on the `scene`
// layout, ported one for one in the HTML order. au-learning-steps (steps) and au-learning-letter
// (letter) wait for their layouts.

const AuthDesign _blocks = AuthDesign(
  id: 'au-learning-blocks',
  cat: 'learning',
  family: 'scene',
  motif: 'learning-blocks',
  name: 'Block tower',
  sample: 'kids',
  palette: {'primary': '#d63a72'},
  line:
      'Wooden toy blocks with shapes cut in their faces: each field drops one more onto the pile until a pyramid stands, a star hovers while it sends and lands on top when you are in. An error knocks the top block off.',
  methods: ['apple', 'google', 'email'],
  copy: {
    'welcome': (
      'Hello, grown-up!',
      'Sign in to set up play time for your child.',
    ),
    'signin': ('Welcome back', 'Grown-ups only: sign in to {brand}.'),
    'signup': ('Family account', 'Kids play, you stay in charge.'),
    'forgot': (
      'Forgot your password?',
      "If there's an account for that email, we'll send a code.",
    ),
    'verify': ('Grown-up check', 'Enter the 6-digit code we emailed you.'),
    'reset': (
      'Make a new password',
      'At least 8 characters. Keep it from little fingers.',
    ),
    'done': ('Ready to play', 'Set play time, then hand it over.'),
  },
  axes: AuAxes(
    field: 'filled',
    label: 'float',
    h: 54,
    r: 18,
    btn: 'pill',
    loading: 'spinner',
    success: 'check',
    social: 'stack',
    logo: 'none',
    type: 'grotesk',
    strength: 'bar',
    terms: 'box',
    errfx: 'grow',
  ),
);

const AuthDesign _leitner = AuthDesign(
  id: 'au-learning-leitner',
  cat: 'learning',
  family: 'scene',
  motif: 'learning-leitner',
  name: 'Leitner box',
  sample: 'flashcards',
  palette: {'primary': '#a85400'},
  line:
      'A wooden Leitner box with three compartments: your card is lifted, flipped from question to tick and moved one box on with each step, hangs over the last while it sends, and drops into "known" in a gold glow when you are in.',
  methods: ['apple', 'google', 'email'],
  copy: {
    'welcome': (
      'Your cards are due',
      'A few minutes of review keeps them in your head.',
    ),
    'signin': ('Welcome back', 'Your decks at {brand} have cards waiting.'),
    'signup': (
      'Start remembering',
      'Make decks and review them right on time.',
    ),
    'forgot': ('Forgot your password?', "It happens. We'll email you a code."),
    'verify': ('Check your email', 'Enter the code so we can save your decks.'),
    'reset': ('New password', "At least 8 characters. Pick one you'll recall."),
    'done': ('Card remembered', 'Your first review at {brand} is ready.'),
  },
  axes: AuAxes(
    stage: 'card',
    field: 'outlined',
    label: 'float',
    h: 52,
    r: 12,
    btn: 'solid',
    social: 'row',
    logo: 'none',
    type: 'grotesk',
    strength: 'rules',
    terms: 'box',
    errfx: 'grow',
  ),
);

const AuthDesign _sheet = AuthDesign(
  id: 'au-learning-sheet',
  cat: 'learning',
  family: 'scene',
  motif: 'learning-sheet',
  name: 'Answer sheet',
  sample: 'exam',
  line:
      'A practice answer sheet and a pencil: each step shades the next bubble in graphite, the pencil lifts while it sends, and when you are in ticks run down the margin and a seal in the brand colour stamps the corner.',
  methods: ['google', 'apple', 'email'],
  copy: {
    'welcome': (
      'Ready for exam day',
      'Practice tests and mocks, marked as you go.',
    ),
    'signin': ('Welcome back', 'Your practice scores at {brand} are saved.'),
    'signup': ('Start revising', 'Daily practice, timed mocks, clear scores.'),
    'forgot': (
      'Forgot your password?',
      "We'll email a code. Your scores stay put.",
    ),
    'verify': ('Check your email', 'Enter the code to unlock your first mock.'),
    'reset': ('New password', 'At least 8 characters.'),
    'done': ('Passed', 'Your study plan at {brand} is ready.'),
  },
  axes: AuAxes(
    stage: 'card',
    field: 'outlined',
    label: 'float',
    h: 48,
    r: 6,
    btn: 'solid',
    social: 'row',
    logo: 'none',
    type: 'sans',
    strength: 'bar',
    terms: 'box',
    errfx: 'nudge',
  ),
);

const AuthDesign _code = AuthDesign(
  id: 'au-learning-code',
  cat: 'learning',
  family: 'scene',
  motif: 'learning-code',
  name: 'First program',
  sample: 'coding',
  stageTone: 'deep',
  line:
      'A code editor over a terminal: each field you fill types one more line of a small function, the run bar fills while it sends, and every line gets a green tick when you are in. An error underlines a line in red.',
  methods: ['email', 'apple', 'google'],
  copy: {
    'welcome': (
      'Ready to code?',
      'Sign in and your lessons and streak come with you.',
    ),
    'signin': ('Welcome back', 'Your next lesson at {brand} is ready.'),
    'signup': ('Start coding', 'Your progress, saved on every device.'),
    'forgot': (
      'Lost your password?',
      "If that email has an account, we'll send a code.",
    ),
    'verify': (
      'Check your email',
      'Enter the 6-digit code we sent to save your streak.',
    ),
    'reset': (
      'Set a new password',
      'At least 8 characters. Your lessons and streak are safe.',
    ),
    'done': ('Hello, world', 'Your next lesson is ready. One line at a time.'),
  },
  axes: AuAxes(
    field: 'outlined',
    label: 'float',
    h: 50,
    r: 8,
    btn: 'solid',
    loading: 'spinner',
    success: 'check',
    social: 'stack',
    logo: 'none',
    type: 'grotesk',
    strength: 'rules',
    terms: 'box',
    errfx: 'grow',
  ),
);

const AuthDesign _keys = AuthDesign(
  id: 'au-learning-keys',
  cat: 'learning',
  family: 'scene',
  motif: 'learning-keys',
  name: 'Falling notes',
  sample: 'music',
  stageTone: 'deep',
  line:
      'A piano under a lane of light: notes in the brand colour fall onto their keys as you sign in and every key they reach stays lit, the final chord hangs over the keys while it sends and lands in a glow when you are in.',
  methods: ['apple', 'google', 'email'],
  copy: {
    'welcome': (
      'Play your first song',
      'Short lessons for piano, guitar and voice.',
    ),
    'signin': ('Welcome back', 'Your next lesson at {brand} is warmed up.'),
    'signup': ('Start playing', 'Lessons that listen while you play.'),
    'forgot': (
      'Reset your password',
      "We'll email a code. Your progress is safe.",
    ),
    'verify': ('Check your email', 'Enter the code, then on to lesson one.'),
    'reset': ('New password', 'At least 8 characters.'),
    'done': ('Nailed the first chord', 'Lesson one at {brand} is ready.'),
  },
  axes: AuAxes(
    stage: 'sheet',
    field: 'filled',
    label: 'float',
    h: 54,
    r: 999,
    btn: 'pill',
    social: 'stack',
    logo: 'none',
    type: 'sans',
    strength: 'bar',
    terms: 'box',
    errfx: 'grow',
  ),
);

const AuthDesign _page = AuthDesign(
  id: 'au-learning-page',
  cat: 'learning',
  family: 'scene',
  motif: 'learning-page',
  name: 'Page turn',
  sample: 'reading',
  stageTone: 'deep',
  line:
      'An open book on a reading stand at night: each step turns a page over the spine, the next page stands on its edge while it sends, and it falls open on chapter one with light rising off the pages when you are in.',
  methods: ['apple', 'google', 'email'],
  copy: {
    'welcome': (
      'Read tonight',
      'Books and audiobooks, right where you stopped.',
    ),
    'signin': (
      'Welcome back',
      'Your bookmark at {brand} is where you left it.',
    ),
    'signup': ('Start your library', 'Books and audiobooks on every device.'),
    'forgot': (
      'Lost your place?',
      "Only your password. We'll email you a code.",
    ),
    'verify': ('Check your email', 'Enter the code and your shelf opens.'),
    'reset': ('A new password', 'At least 8 characters.'),
    'done': ('Chapter one', 'Your library at {brand} is open.'),
  },
  axes: AuAxes(
    stage: 'float',
    field: 'underline',
    label: 'float',
    h: 52,
    r: 0,
    btn: 'solid',
    social: 'stack',
    logo: 'none',
    type: 'serif',
    strength: 'rules',
    terms: 'box',
    errfx: 'grow',
  ),
);

/// The learning designs on the scene layout, in the HTML order (variants/cat-learning.js, then
/// cat-learning-2.js).
const List<AuthDesign> learningDesigns = [
  _code,
  _blocks,
  _leitner,
  _keys,
  _page,
  _sheet,
];
