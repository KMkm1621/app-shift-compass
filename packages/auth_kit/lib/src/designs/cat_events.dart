import '../engine/model.dart';

// variants/cat-events.js and variants/cat-events-2.js: the events designs, ported one for one (PORTING.md).
// Ported (scene / scenePhone, HTML order): au-events-seats, au-events-neon, au-events-mainstage,
// au-events-table, au-events-counter, au-events-rope. au-events-gatepass (ticket) and
// au-events-badge (letter) wait for their layouts.
const List<AuthDesign> eventsDesigns = [
  _seats,
  _neon,
  _mainstage,
  _table,
  _counter,
  _rope,
];

const _seats = AuthDesign(
  id: 'au-events-seats',
  cat: 'events',
  family: 'scene',
  motif: 'events-seats',
  name: 'Seat map',
  sample: 'theatre',
  stageTone: 'light',
  palette: {'primary': '#9e1830'},
  line:
      'The plan of a little theatre from above: a fan of seats facing a stage edged in velvet. The rows light up front to back as you fill the form; sending, the house dims and only your seat glows gold; when you are in, a beam finds it and a pin drops on it.',
  methods: ['apple', 'google', 'email'],
  copy: {
    'welcome': (
      "Tonight's best seats",
      'Sign in to book, swap and keep your tickets.',
    ),
    'signin': ('Welcome back', 'Your seats for tonight are saved.'),
    'signup': ('Take your seat', 'Create an account to book in a few taps.'),
    'forgot': (
      'Lost your password?',
      "If there's an account for that email, we'll send a code.",
    ),
    'verify': ('Check your inbox', 'Enter the 6-digit code we emailed you.'),
    'reset': (
      'Choose a new password',
      "At least 8 characters. Your tickets won't change.",
    ),
    'done': ('Curtain up', "See tonight's shows and pick your seats."),
  },
  axes: AuAxes(
    field: 'outlined',
    label: 'float',
    h: 52,
    r: 8,
    btn: 'solid',
    loading: 'spinner',
    success: 'check',
    social: 'stack',
    logo: 'none',
    type: 'serif',
    strength: 'bar',
    terms: 'box',
    errfx: 'grow',
  ),
);

const _neon = AuthDesign(
  id: 'au-events-neon',
  cat: 'events',
  family: 'scenePhone',
  motif: 'events-neon',
  name: 'Neon sign',
  sample: 'nightlife',
  stageTone: 'deep',
  line:
      'A neon sign on a dark brick wall. Tubes ignite one by one with a flicker as you type your number and the code: a moon, stars, a cocktail glass and an arrow to the door. When you are in it blooms full bright.',
  methods: ['phone', 'apple', 'google'],
  copy: {
    'phone': (
      'Get on the list',
      "Your number gets you in. We'll text you a code.",
    ),
    'verify': (
      'Check your texts',
      'Enter the 6-digit code we just texted you.',
    ),
    'done': ("You're on the list", "See what's on near you tonight."),
  },
  axes: AuAxes(
    field: 'filled',
    label: 'above',
    h: 56,
    r: 999,
    btn: 'pill',
    loading: 'spinner',
    success: 'check',
    social: 'row',
    code: 'box',
    logo: 'none',
    type: 'grotesk',
    terms: 'notice',
  ),
);

const _mainstage = AuthDesign(
  id: 'au-events-mainstage',
  cat: 'events',
  family: 'scene',
  motif: 'events-mainstage',
  name: 'Main stage',
  sample: 'festivals',
  stageTone: 'light',
  line:
      "A festival stage on the hill at dusk, its round backdrop in the brand colour and the crowd's heads in front. The truss lamps come on one by one as you fill the form and more hands go up; sending, the rig drops to one spot; when you are in every beam fans out and confetti falls.",
  methods: ['apple', 'google', 'email'],
  copy: {
    'welcome': (
      'Every stage, every set',
      'Build your plan for the whole weekend.',
    ),
    'signin': ('Welcome back', 'Your plan for Saturday is saved.'),
    'signup': (
      'Make your plan',
      'Star the sets you love. We flag every clash.',
    ),
    'forgot': (
      'Lost your password?',
      "We'll email you a code. Your plan is safe.",
    ),
    'verify': ('Check your email', 'Enter the code and the line-up is yours.'),
    'reset': ('New password', 'At least 8 characters. Then back to the music.'),
    'done': ('Gates at 12:00', 'Your first set starts on the Main Stage at 2.'),
  },
  axes: AuAxes(
    stage: 'card',
    field: 'filled',
    label: 'float',
    h: 54,
    r: 18,
    btn: 'pill',
    social: 'row',
    logo: 'none',
    type: 'grotesk',
    strength: 'bar',
    terms: 'box',
    errfx: 'grow',
  ),
);

const _table = AuthDesign(
  id: 'au-events-table',
  cat: 'events',
  family: 'scene',
  motif: 'events-table',
  name: 'Long table',
  sample: 'eventplan',
  stageTone: 'light',
  palette: {'primary': '#a33f67'},
  line:
      'A long party table under a cloth in the brand colour. It is laid as you fill the form: plates and cutlery, then glasses, then flowers and candles; sending, the candles are lit; when you are in a string of lights above it comes on bulb by bulb: All set.',
  methods: ['google', 'apple', 'email'],
  copy: {
    'welcome': (
      'Plan it together',
      'Guests, budget and vendors, all on one table.',
    ),
    'signin': ('Welcome back', '42 guests have replied so far.'),
    'signup': ('Start planning', 'Name your event and invite a co-host.'),
    'forgot': (
      'Forgot your password?',
      "Enter your email and we'll send a code.",
    ),
    'verify': ('Check your email', 'Enter the code to open your plans.'),
    'reset': (
      'Choose a new password',
      'At least 8 characters. Your guest list is safe.',
    ),
    'done': ('Everything is set', 'Three vendors are waiting on your answer.'),
  },
  axes: AuAxes(
    stage: 'float',
    field: 'shadow',
    label: 'float',
    h: 52,
    r: 12,
    btn: 'solid',
    social: 'stack',
    logo: 'none',
    type: 'serif',
    strength: 'bar',
    terms: 'box',
    errfx: 'grow',
  ),
);

const _counter = AuthDesign(
  id: 'au-events-counter',
  cat: 'events',
  family: 'scene',
  motif: 'events-counter',
  name: 'Door count',
  sample: 'eventhost',
  stageTone: 'light',
  line:
      "The host's chrome tally counter at 0315 beside a ticket stub. Its thumb button clicks and the wheels roll on one guest per field; sending, a scan line runs over the ticket's code; when you are in it clicks once more and its window rings green: Checked in.",
  methods: ['email', 'google', 'apple'],
  copy: {
    'welcome': ('Run the door', 'Scan tickets, count heads, see sales live.'),
    'signin': ('Welcome back', '318 guests checked in at your last event.'),
    'signup': (
      'Set up your door',
      'Add your event, then invite your door staff.',
    ),
    'forgot': ('Forgot your password?', "Enter your email. We'll send a code."),
    'verify': ('Enter the code', 'Then your scanner is ready for doors.'),
    'reset': ('New password', 'At least 8 characters. Share it with no one.'),
    'done': (
      'Doors are ready',
      'Scanning is on for tonight. Guest list synced.',
    ),
  },
  axes: AuAxes(
    stage: 'sheet',
    field: 'outlined',
    label: 'above',
    h: 48,
    r: 6,
    btn: 'solid',
    social: 'stack',
    logo: 'none',
    type: 'sans',
    strength: 'rules',
    terms: 'notice',
    errfx: 'nudge',
  ),
);

const _rope = AuthDesign(
  id: 'au-events-rope',
  cat: 'events',
  family: 'scenePhone',
  motif: 'events-rope',
  name: 'The rope',
  sample: 'tickets',
  stageTone: 'deep',
  line:
      "The venue's doors under a marquee of bulbs, a velvet rope in the brand colour between brass posts. The marquee lights up bulb by bulb as you type your number; light shows between the doors with the code; when you are in the rope is unhooked and the doors open: Admit one.",
  methods: ['phone', 'apple', 'google'],
  copy: {
    'phone': (
      'Your tickets, one number',
      "We'll text you a code. Your tickets come with it.",
    ),
    'verify': ('Code sent', "Enter it and you're on the door list."),
    'done': ('Doors at 19:30', 'Two tickets for Saturday are in your wallet.'),
  },
  axes: AuAxes(
    stage: 'sheet',
    field: 'filled',
    label: 'float',
    h: 56,
    r: 999,
    btn: 'pill',
    social: 'row',
    code: 'box',
    logo: 'none',
    type: 'grotesk',
    terms: 'notice',
  ),
);
