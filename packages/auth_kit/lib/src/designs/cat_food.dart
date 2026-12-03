import '../engine/model.dart';

// variants/cat-food.js and cat-food-2.js — Food & delivery. Samples come from the splash kit presets.
// Ported (scene / scenePhone, HTML order): au-food-bowl, au-food-latte, au-food-oven, au-food-proof,
// au-food-board, au-food-seal. au-food-table (editorial) and au-food-latenight (keypad) wait for
// their layouts.
const List<AuthDesign> foodDesigns = [
  AuthDesign(
    id: 'au-food-bowl',
    cat: 'food',
    family: 'scene',
    motif: 'food-bowl',
    name: 'Ramen bowl',
    sample: 'healthy',
    stageTone: 'light',
    line:
        'A bowl in the brand colour fills as you sign in: an egg, greens and nori land one by one, the steam thickens while it sends, and a Ready tag pops when you are in.',
    methods: ['apple', 'google', 'email'],
    copy: {
      'welcome': ('Feeling hungry?', 'Sign in and your usual is one tap away.'),
      'signin': ('Welcome back', 'Your favourites at {brand} are waiting.'),
      'signup': (
        'Make it your usual',
        'Save your bowls and reorder in one tap.',
      ),
      'forgot': (
        "Can't sign in?",
        "If that email has an account, we'll send a code.",
      ),
      'verify': (
        'Check your email',
        'Enter the 6-digit code we sent. Lunch is close.',
      ),
      'reset': (
        'Pick a new password',
        'At least 8 characters. Your saved bowls stay put.',
      ),
      'done': ("Let's eat", 'Order your usual or build a new bowl.'),
    },
    axes: AuAxes(
      field: 'filled',
      label: 'float',
      h: 54,
      r: 16,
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
    id: 'au-food-latte',
    cat: 'food',
    family: 'scene',
    motif: 'food-latte',
    name: 'The pour',
    sample: 'coffee',
    stageTone: 'deep',
    line:
        'A cup in the brand glaze on its saucer: a steel jug tips and pours as you fill the form, the cup turns from espresso to caramel, a thin thread runs while it sends, and a heart blooms on top when you are in.',
    methods: ['apple', 'google', 'email'],
    copy: {
      'welcome': ('Your usual?', "Order ahead. It's ready when you walk in."),
      'signin': ('Welcome back', 'Your order at {brand} is a tap away.'),
      'signup': ('Save your usual', 'Order ahead and skip the queue.'),
      'forgot': (
        'Lost your password?',
        "If there's an account for that email, we'll send a code.",
      ),
      'verify': (
        'Check your inbox',
        'Enter the 6-digit code we sent, then order ahead.',
      ),
      'reset': (
        'A new password',
        'At least 8 characters. Your usual order stays saved.',
      ),
      'done': ("What'll it be?", 'Order now and pick it up at the counter.'),
    },
    axes: AuAxes(
      field: 'outlined',
      label: 'float',
      h: 52,
      r: 10,
      btn: 'solid',
      loading: 'spinner',
      success: 'check',
      social: 'row',
      logo: 'none',
      type: 'serif',
      strength: 'bar',
      terms: 'notice',
      errfx: 'grow',
    ),
  ),
  AuthDesign(
    id: 'au-food-oven',
    cat: 'food',
    family: 'scene',
    motif: 'food-oven',
    name: 'Wood oven',
    sample: 'pizza',
    stageTone: 'deep',
    line:
        'A dome oven tiled in the brand colour with a raw pizza waiting on the peel: the fire catches and climbs as you fill the form, the peel slides the pizza in, it bakes while it sends, and when you are in it comes out blistered and steaming.',
    methods: ['apple', 'google', 'email'],
    copy: {
      'welcome': (
        'The oven is lit',
        'Sign in and your usual is one tap from the fire.',
      ),
      'signin': ('Welcome back', 'Your usual at {brand} is ready to fire.'),
      'signup': (
        'Join the table',
        'Save your pizzas, your address and your tip.',
      ),
      'forgot': (
        'Forgot your password?',
        "Enter your email and we'll send a code.",
      ),
      'verify': (
        'Check your email',
        'Enter the code we sent. The dough can wait.',
      ),
      'reset': (
        'A new password',
        'At least 8 characters, then back to the menu.',
      ),
      'done': (
        'Straight from the fire',
        'You are in. Ninety seconds at 450 degrees.',
      ),
    },
    axes: AuAxes(
      stage: 'sheet',
      field: 'filled',
      label: 'float',
      h: 54,
      r: 12,
      btn: 'solid',
      social: 'stack',
      logo: 'none',
      type: 'serif',
      strength: 'bar',
      terms: 'box',
      errfx: 'grow',
    ),
  ),
  AuthDesign(
    id: 'au-food-proof',
    cat: 'food',
    family: 'scene',
    motif: 'food-dough',
    name: 'The proof',
    sample: 'bakery',
    stageTone: 'deep',
    palette: {'band': '#6b3a1f'},
    line:
        'A ball of dough in a wicker proving basket, floating large on a warm night page: it rises in two breaths and a blade scores it as you fill the form, the oven glow comes up while it sends, and when you are in it is a golden loaf with steam.',
    methods: ['apple', 'google', 'email'],
    copy: {
      'welcome': (
        'Baked this morning',
        'Sign in to hold a loaf before the shelves empty.',
      ),
      'signin': (
        'Morning, again',
        'Your standing order at {brand} is waiting.',
      ),
      'signup': (
        'Save me a loaf',
        'Reserve tomorrow’s bake and collect it warm.',
      ),
      'forgot': (
        'Forgot your password?',
        "Enter your email and we'll send a code.",
      ),
      'verify': (
        'Check your email',
        'The code is in your inbox. The bread is in the oven.',
      ),
      'reset': (
        'A new password',
        'At least 8 characters. Your order stays held.',
      ),
      'done': ('Out of the oven', 'You are in. Today’s bake is on the shelf.'),
    },
    axes: AuAxes(
      stage: 'float',
      field: 'outlined',
      label: 'above',
      h: 50,
      r: 999,
      btn: 'pill',
      social: 'row',
      logo: 'none',
      type: 'serif',
      strength: 'rules',
      terms: 'notice',
      errfx: 'nudge',
    ),
  ),
  AuthDesign(
    id: 'au-food-board',
    cat: 'food',
    family: 'scene',
    motif: 'food-board',
    name: 'Chopping board',
    sample: 'recipes',
    stageTone: 'light',
    line:
        'In a rounded card, a carrot on a wooden board, a knife with a handle in the brand colour and a pan beside it: each step of the form is a few more cuts, the knife sweeps the coins over while it sends, and when you are in they tip into the pan and sizzle.',
    methods: ['email', 'apple', 'google'],
    copy: {
      'welcome': (
        'What’s for dinner?',
        'Sign in to pick up where your recipes left off.',
      ),
      'signin': (
        'Welcome back',
        'Your saved recipes at {brand} are on the board.',
      ),
      'signup': (
        'Start a cookbook',
        'Save recipes, plan the week, get one shopping list.',
      ),
      'forgot': (
        'Forgot your password?',
        "Enter your email and we'll send a code.",
      ),
      'verify': ('Check your email', 'Enter the six digits we sent you.'),
      'reset': (
        'A new password',
        'At least 8 characters. Your cookbook stays as it is.',
      ),
      'done': (
        'Dinner is on',
        'Your {brand} kitchen is ready. Tonight’s pick is waiting.',
      ),
    },
    axes: AuAxes(
      stage: 'card',
      field: 'underline',
      label: 'float',
      h: 48,
      r: 0,
      btn: 'solid',
      social: 'stack',
      logo: 'none',
      type: 'grotesk',
      strength: 'bar',
      terms: 'box',
      errfx: 'grow',
    ),
  ),
  AuthDesign(
    id: 'au-food-seal',
    cat: 'food',
    family: 'scenePhone',
    motif: 'food-bubbletea',
    name: 'The seal',
    sample: 'drinks',
    stageTone: 'light',
    palette: {'primary': '#c2456a'},
    line:
        'A tall clear cup under a sealing press: pearls drop in and the milk tea pours as you type your number, each digit of the code brings the press down, it seals while it sends, and when you are in a straw in the brand colour punches through.',
    methods: ['phone', 'apple', 'google'],
    copy: {
      'phone': (
        'Your number, please',
        "We'll text a code. Your order is called by name.",
      ),
      'verify': (
        'Enter the code',
        'Six digits by text, then your cup is sealed.',
      ),
      'done': (
        'Shake it up',
        'You are in. Order ahead at {brand}, skip the queue.',
      ),
    },
    axes: AuAxes(
      stage: 'sheet',
      field: 'shadow',
      label: 'above',
      h: 56,
      r: 16,
      btn: 'pill',
      social: 'row',
      code: 'box',
      logo: 'none',
      type: 'sans',
      terms: 'notice',
    ),
  ),
];

/// Kept for callers of the phase-2b split; scenePhone has landed, so it is empty.
const List<AuthDesign> foodDesignsPending = [];
