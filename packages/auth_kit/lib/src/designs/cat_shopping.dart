import '../engine/model.dart';

// variants/cat-shopping.js and variants/cat-shopping-2.js: the shopping designs, ported one for one (PORTING.md).
// Ported: the scene and scenePhone designs (storefront, giftbox, pendant, locker, ring light, flat-pack) in the HTML order.
// Waiting for their layouts: au-shopping-drop (gate), au-shopping-basket (session);
// au-shopping-locker is the scenePhone layout.
const List<AuthDesign> shoppingDesigns = [
  AuthDesign(
    id: 'au-shopping-storefront',
    cat: 'shopping',
    family: 'scene',
    motif: 'shopping-storefront',
    name: 'Shop window',
    sample: 'marketplace',
    stageTone: 'light',
    line:
        'A little shop at dusk under an awning in the brand colour: the window lights come on one by one as you fill the form, the door sign turns while it sends and flips to Open when you are in.',
    methods: ['apple', 'google', 'email'],
    copy: {
      'welcome': ('Come on in', "Sign in and we'll light up your picks."),
      'signin': ('Welcome back', 'Your saved finds at {brand} are waiting.'),
      'signup': (
        'Start shopping',
        'Save finds, follow sellers and check out faster.',
      ),
      'forgot': (
        "Can't sign in?",
        "If that email has an account, we'll send a code.",
      ),
      'verify': (
        'Check your inbox',
        'Enter the 6-digit code we sent. Order updates go here too.',
      ),
      'reset': (
        'New password',
        'At least 8 characters. Your cart and orders are kept.',
      ),
      'done': (
        'Happy shopping',
        "See today's deals or pick up your saved finds.",
      ),
    },
    axes: AuAxes(
      field: 'outlined',
      label: 'float',
      h: 52,
      r: 12,
      btn: 'solid',
      loading: 'spinner',
      success: 'check',
      social: 'row',
      logo: 'none',
      type: 'grotesk',
      strength: 'bar',
      terms: 'box',
      errfx: 'grow',
    ),
  ),
  AuthDesign(
    id: 'au-shopping-giftbox',
    cat: 'shopping',
    family: 'scene',
    motif: 'shopping-giftbox',
    name: 'Gift box',
    sample: 'beauty',
    stageTone: 'light',
    palette: {'primary': '#b5526a'},
    line:
        'An open gift box in the brand colour: a sweater, a bottle and a card drop in as you fill the form, the lid hovers while it sends, then lands, a satin ribbon wraps it and the bow pops.',
    methods: ['apple', 'google', 'email'],
    copy: {
      'welcome': (
        'Something for you',
        'Sign in to see your orders and saved picks.',
      ),
      'signin': ('Welcome back', 'Your bag at {brand} is just as you left it.'),
      'signup': (
        'Join {brand}',
        'Save your shades and keep your routine in one place.',
      ),
      'forgot': (
        'Need a new password?',
        "If there's an account for that email, we'll send a code.",
      ),
      'verify': (
        'One quick check',
        'Enter the 6-digit code we sent. Your bag is safe.',
      ),
      'reset': (
        'A new password',
        'At least 8 characters. Your bag and orders are kept.',
      ),
      'done': (
        'Your routine, ready',
        'See new arrivals or reorder what you love.',
      ),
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
      type: 'serif',
      strength: 'bar',
      terms: 'notice',
      errfx: 'grow',
    ),
  ),
  AuthDesign(
    id: 'au-shopping-pendant',
    cat: 'shopping',
    family: 'scene',
    motif: 'shopping-pendant',
    name: 'Pendant',
    sample: 'luxury',
    stageTone: 'deep',
    line:
        'A dome pendant in the brand colour over a stone plinth and a bud vase, in a dark gallery: the filament catches, a halo forms and a cone of light finds the vase as you fill the form; when you are in the light floods the plinth and the branch blossoms.',
    methods: ['apple', 'google', 'email'],
    copy: {
      'welcome': (
        'Objects, made slowly',
        'Sign in to see new pieces before anyone else.',
      ),
      'signin': (
        'Welcome back',
        'Your saved pieces at {brand} are where you left them.',
      ),
      'signup': (
        'Join the house',
        'Early access to each collection, and a wish list.',
      ),
      'forgot': (
        'Forgot your password?',
        "Enter your email and we'll send a code.",
      ),
      'verify': ('Check your email', 'Enter the six-digit code we just sent.'),
      'reset': (
        'Set a new password',
        'At least 8 characters. Your wish list stays as it was.',
      ),
      'done': (
        'The lights are on',
        'Welcome in. The new collection is waiting.',
      ),
    },
    axes: AuAxes(
      stage: 'sheet',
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
  ),
  AuthDesign(
    id: 'au-shopping-locker',
    cat: 'shopping',
    family: 'scenePhone',
    motif: 'shopping-locker',
    name: 'Parcel locker',
    sample: 'retail',
    stageTone: 'light',
    line:
        'A wall of parcel lockers in the brand colour on its stage: your number appears on the little screen digit by digit, each digit of the code lights a segment of the ring on your door, and when you are in the door swings open on your parcel.',
    methods: ['phone', 'apple', 'google'],
    copy: {
      'phone': (
        'Collect from a locker',
        "Your number opens it. We'll text you a code.",
      ),
      'verify': (
        'Enter the code',
        'Six digits, sent by text. Then the parcel is yours.',
      ),
      'done': ('Your locker is open', 'Your {brand} order is waiting inside.'),
    },
    axes: AuAxes(
      stage: 'sheet',
      field: 'filled',
      label: 'above',
      h: 56,
      r: 14,
      btn: 'pill',
      social: 'row',
      code: 'box',
      logo: 'none',
      type: 'grotesk',
      terms: 'notice',
    ),
  ),
  AuthDesign(
    id: 'au-shopping-live',
    cat: 'shopping',
    family: 'scene',
    motif: 'shopping-ringlight',
    name: 'Ring light',
    sample: 'live',
    stageTone: 'deep',
    line:
        'A phone in a ring light on a tripod, floating on the night page: the ring lights up arc by arc and the stream sharpens as you fill the form, it burns full while it sends, and when you are in the LIVE chip lights and hearts float up.',
    methods: ['apple', 'google', 'email'],
    copy: {
      'welcome': (
        'Live at 8 tonight',
        "Save your seat and buy the moment it's on screen.",
      ),
      'signin': (
        'Back for the show?',
        'Sign in to chat with hosts and check out in one tap.',
      ),
      'signup': (
        'Get a front-row seat',
        'Follow hosts and hear when they go live.',
      ),
      'forgot': (
        'Forgot your password?',
        "We'll email you a code. The show can wait a minute.",
      ),
      'verify': (
        'Check your email',
        'Type the code we sent and take your seat.',
      ),
      'reset': (
        'A new password',
        'At least 8 characters, then straight back to the stream.',
      ),
      'done': ("You're in the room", 'The next show on {brand} starts soon.'),
    },
    axes: AuAxes(
      stage: 'float',
      field: 'shadow',
      label: 'above',
      h: 50,
      r: 999,
      btn: 'pill',
      social: 'row',
      logo: 'none',
      type: 'sans',
      strength: 'bar',
      terms: 'notice',
      errfx: 'nudge',
    ),
  ),
  AuthDesign(
    id: 'au-shopping-flatpack',
    cat: 'shopping',
    family: 'scene',
    motif: 'shopping-flatpack',
    name: 'Flat-pack',
    sample: 'home',
    stageTone: 'light',
    line:
        'In a rounded card, an opened kraft box and an Allen key in the brand colour: as you fill the form a chair builds itself, legs, seat, then back, the key turning at each joint; when you are in the key drops, a rug rolls out and a cushion lands on the seat.',
    methods: ['email', 'apple', 'google'],
    copy: {
      'welcome': (
        'Ready to build?',
        'Your orders, room plans and delivery slots in one place.',
      ),
      'signin': (
        'Welcome back',
        'Your room plans at {brand} are as you left them.',
      ),
      'signup': (
        'Start a room',
        'Save pieces, plan the space, book a delivery slot.',
      ),
      'forgot': (
        'Lost the password?',
        "Easier to find than a lost screw. We'll email a code.",
      ),
      'verify': ('Check your email', 'Enter the six digits we sent you.'),
      'reset': (
        'Pick a new password',
        'At least 8 characters. No tools needed.',
      ),
      'done': (
        'All put together',
        'Your {brand} account is ready for its first room.',
      ),
    },
    axes: AuAxes(
      stage: 'card',
      field: 'outlined',
      label: 'float',
      h: 48,
      r: 6,
      btn: 'solid',
      social: 'stack',
      logo: 'none',
      type: 'sans',
      strength: 'bar',
      terms: 'box',
      errfx: 'grow',
    ),
  ),
];
