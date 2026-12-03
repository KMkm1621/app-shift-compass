import '../engine/model.dart';

// variants/cat-finance.js and variants/cat-finance-2.js: the finance designs, ported one for one (PORTING.md).
// Ported: the scene and scenePhone designs, in the HTML order. Waiting for their layouts (phase 2):
// au-finance-crypto (shield), au-finance-cover (card).
const List<AuthDesign> financeDesigns = [
  AuthDesign(
    id: 'au-finance-envelopes',
    cat: 'finance',
    family: 'scene',
    motif: 'finance-envelopes',
    name: 'Envelopes',
    sample: 'budget',
    stageTone: 'light',
    palette: {'primary': '#d4561f'},
    line:
        'Three cash envelopes for home, food and trips, tinted from the brand colour: a note slides into each as you fill the form, the flaps close one after another when you are in and a seal lands.',
    methods: ['apple', 'google', 'email'],
    copy: {
      'welcome': (
        'Every penny, planned',
        'Sign in to see where this month is going.',
      ),
      'signin': ('Welcome back', 'Your budget at {brand} is up to date.'),
      'signup': (
        'Start your budget',
        "Plan this month's money in a few minutes.",
      ),
      'forgot': (
        'Forgot your password?',
        "If that email has an account, we'll send a code.",
      ),
      'verify': (
        'Check your email',
        'Enter the 6-digit code we sent. It keeps your budget private.',
      ),
      'reset': (
        'Create a new password',
        "At least 8 characters. Don't reuse one from another app.",
      ),
      'done': ('Your budget is ready', "See what's left to spend this month."),
    },
    axes: AuAxes(
      field: 'filled',
      label: 'float',
      h: 54,
      r: 14,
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
  ),
  AuthDesign(
    id: 'au-finance-sendhome',
    cat: 'finance',
    family: 'scenePhone',
    motif: 'finance-sendhome',
    name: 'Send home',
    sample: 'remit',
    stageTone: 'light',
    line:
        'A banknote in the city and a small house over the curve of the world: the note folds into a paper plane as you type your number, the code flies it along the route, and it lands at the door as the window lights up.',
    methods: ['phone', 'apple', 'google'],
    copy: {
      'phone': (
        "What's your number?",
        "We'll text a code. Your recipients are saved.",
      ),
      'verify': (
        'Check your texts',
        'Enter the 6-digit code we texted. Never share it with anyone.',
      ),
      'done': ('Ready to send', 'Pick a recipient or check a past transfer.'),
    },
    axes: AuAxes(
      field: 'outlined',
      label: 'above',
      h: 56,
      r: 12,
      btn: 'solid',
      loading: 'spinner',
      success: 'check',
      social: 'row',
      code: 'box',
      logo: 'none',
      type: 'sans',
      terms: 'notice',
    ),
  ),
  AuthDesign(
    id: 'au-finance-lighthouse',
    cat: 'finance',
    family: 'scene',
    motif: 'finance-lighthouse',
    name: 'Lighthouse',
    sample: 'bank',
    stageTone: 'deep',
    line:
        'A lighthouse striped in the brand colour on the rocks at dusk, a small boat out on the water: its windows light floor by floor as you fill the form, the lamp turns while it sends, and when you are in the beam reaches the boat and its lantern answers.',
    methods: ['apple', 'google', 'email'],
    copy: {
      'welcome': (
        'Steady as ever',
        'Sign in to your accounts, cards and savings.',
      ),
      'signin': (
        'Welcome back',
        'Sign in to {brand}. Your balances are up to date.',
      ),
      'signup': (
        'Open an account',
        'A current account in minutes. Your first card is free.',
      ),
      'forgot': (
        'Forgot your password?',
        "Enter your email and we'll send a code.",
      ),
      'verify': (
        'Confirm it’s you',
        'Enter the six-digit code from your email.',
      ),
      'reset': (
        'A new password',
        'At least 8 characters. We never ask for it by phone.',
      ),
      'done': (
        'You’re ashore',
        'Signed in to {brand}. Everything is where you left it.',
      ),
    },
    axes: AuAxes(
      stage: 'sheet',
      field: 'outlined',
      label: 'float',
      h: 52,
      r: 8,
      btn: 'solid',
      social: 'stack',
      logo: 'none',
      type: 'sans',
      strength: 'rules',
      terms: 'box',
      errfx: 'grow',
    ),
  ),
  AuthDesign(
    id: 'au-finance-breakout',
    cat: 'finance',
    family: 'scene',
    motif: 'finance-candles',
    name: 'Breakout',
    sample: 'investing',
    stageTone: 'deep',
    line:
        'A frosted glass chart in a rounded card: each step of the form adds two candles climbing toward a dashed target, a hollow candle grows while it sends, and when you are in a trend line breaks through the target and a flag plants.',
    methods: ['apple', 'google', 'email'],
    copy: {
      'welcome': (
        'Time in the market',
        'Sign in to see how your portfolio did today.',
      ),
      'signin': ('Welcome back', 'Your portfolio at {brand} is waiting.'),
      'signup': (
        'Start with \$1',
        'Open an account, set a monthly amount, let it grow.',
      ),
      'forgot': (
        'Forgot your password?',
        "Enter your email and we'll send a code.",
      ),
      'verify': (
        'Check your email',
        'Enter the code we sent to keep your account safe.',
      ),
      'reset': (
        'A new password',
        'At least 8 characters. Your investments stay put.',
      ),
      'done': ('Up and to the right', 'You are in. Markets are open.'),
    },
    axes: AuAxes(
      stage: 'card',
      field: 'filled',
      label: 'float',
      h: 54,
      r: 14,
      btn: 'pill',
      social: 'row',
      logo: 'none',
      type: 'grotesk',
      strength: 'bar',
      terms: 'notice',
      errfx: 'nudge',
    ),
  ),
  AuthDesign(
    id: 'au-finance-tap',
    cat: 'finance',
    family: 'scenePhone',
    motif: 'finance-tap',
    name: 'Tap to pay',
    sample: 'payments',
    stageTone: 'light',
    line:
        'A card reader on the counter with its four contactless lights dark: your phone comes in with your card in the brand colour as you type your number, each digit of the code lights the reader further, and when you are in all four go green over a check.',
    methods: ['phone', 'apple', 'google'],
    copy: {
      'phone': (
        'Pay with your number',
        "We'll text a code. Your cards stay on this phone.",
      ),
      'verify': (
        'Enter the code',
        'Six digits, then you can pay anyone in a tap.',
      ),
      'done': ('Ready to tap', 'You are in. Your {brand} wallet is set up.'),
    },
    axes: AuAxes(
      stage: 'sheet',
      field: 'outlined',
      label: 'above',
      h: 56,
      r: 999,
      btn: 'pill',
      social: 'row',
      code: 'box',
      logo: 'none',
      type: 'sans',
      terms: 'notice',
    ),
  ),
  AuthDesign(
    id: 'au-finance-invoice',
    cat: 'finance',
    family: 'scene',
    motif: 'finance-invoice',
    name: 'Paid stamp',
    sample: 'bizfin',
    stageTone: 'light',
    line:
        'An invoice on the desk beside a pen, with a rubber stamp in the brand colour floating large on the page: its lines write in and then the total as you fill the form, the stamp hovers while it sends, and when you are in it comes down and leaves PAID.',
    methods: ['email', 'google', 'apple'],
    copy: {
      'welcome': (
        'Get paid on time',
        'Sign in to send invoices and chase nothing.',
      ),
      'signin': (
        'Welcome back',
        'Your invoices and payouts at {brand} are up to date.',
      ),
      'signup': (
        'Set up your business',
        'Invoices, cards and books in one account.',
      ),
      'forgot': (
        'Forgot your password?',
        "Enter your work email and we'll send a code.",
      ),
      'verify': (
        'Check your inbox',
        'Enter the code we sent to your work email.',
      ),
      'reset': (
        'A new password',
        'At least 8 characters. Your team keeps their access.',
      ),
      'done': ('All settled', 'You are in. Your books are up to date.'),
    },
    axes: AuAxes(
      stage: 'float',
      field: 'underline',
      label: 'float',
      h: 50,
      r: 0,
      btn: 'solid',
      social: 'stack',
      logo: 'none',
      type: 'serif',
      strength: 'rules',
      terms: 'box',
      errfx: 'grow',
    ),
  ),
];
