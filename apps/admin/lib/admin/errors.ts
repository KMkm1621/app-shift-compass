/**
 * FlutterGo admin kit (managed). Database and sign-in errors in plain words.
 * The panel never shows raw database text, codes or table names.
 */

interface ErrorLike {
  code?: unknown;
  message?: unknown;
  details?: unknown;
  status?: unknown;
}

function fieldFromDetails(details: string): string | null {
  // "Key (email)=(a@b.c) already exists."
  const match = /Key \(([^)]+)\)=/.exec(details);
  if (!match?.[1]) return null;
  return match[1].replace(/_/g, ' ');
}

export function friendlyError(error: unknown): string {
  const e = (error && typeof error === 'object' ? error : { message: String(error ?? '') }) as ErrorLike;
  const code = String(e.code ?? '');
  const message = String(e.message ?? '');
  const details = String(e.details ?? '');
  const status = typeof e.status === 'number' ? e.status : 0;

  if (/Failed to fetch|NetworkError|Load failed|fetch failed|network/i.test(message)) {
    return "Can't reach the server. Check your connection and try again.";
  }
  if (/Invalid login credentials/i.test(message)) return 'Wrong email or password.';
  if (/Email not confirmed/i.test(message)) return 'Confirm your email first: open the link we sent you, then sign in.';
  if (/rate limit|too many requests/i.test(message) || status === 429) return 'Too many tries. Wait a minute and try again.';
  if (/Password should be at least|weak password/i.test(message)) return 'Choose a longer password (at least 6 characters).';
  if (/should be different|same password/i.test(message)) return 'Choose a password different from the current one.';
  if (/JWT expired|refresh token|session.*(expired|missing|not found)/i.test(message)) return 'Your session ended. Sign in again.';
  if (/Bucket not found/i.test(message)) return 'The image folder is not set up yet. Ask FlutterGo to create it.';
  if (/maximum allowed size|payload too large|too large/i.test(message)) return 'That file is too big.';
  if (/mime type|not allowed.*type/i.test(message)) return 'That kind of file is not allowed here.';

  switch (code) {
    case '42501':
    case 'PGRST301':
      return 'This account is not allowed to do that.';
    case '23505': {
      const field = fieldFromDetails(details);
      return field ? `That ${field} is already used. Pick a different one.` : 'That is already used. Pick a different value.';
    }
    case '23503':
      return /delete|update/i.test(message) && /still referenced|is still referenced/i.test(details + message)
        ? 'Other records still use this one. Change or remove them first.'
        : 'Pick an existing item for every link.';
    case '23502':
      return 'Fill in every required field.';
    case '23514':
      return 'One of the values is not allowed.';
    case '22P02':
    case '22007':
    case '22008':
    case '22003':
      return 'One of the values is not in the right format.';
    case '22001':
      return 'One of the values is too long.';
    case 'PGRST116':
      return 'That item no longer exists.';
    case 'PGRST204':
    case '42703':
      return 'This page and the database disagree on a field. Ask FlutterGo to fix this page.';
    case '42P01':
    case 'PGRST205':
      return 'This part of the database is not set up yet. Ask FlutterGo to finish setting it up.';
    case 'PGRST202':
    case '42883':
      return 'Admin access is not set up yet. Ask FlutterGo to finish the admin setup.';
    default:
      break;
  }
  if (/row-level security|permission denied|not allowed/i.test(message)) return 'This account is not allowed to do that.';
  if (/duplicate key/i.test(message)) return 'That is already used. Pick a different value.';
  return 'Something went wrong. Try again.';
}

/** True when the error means "this table or function does not exist yet". */
export function isMissingSetup(error: unknown): boolean {
  const code = String((error as ErrorLike | null)?.code ?? '');
  return ['42P01', 'PGRST205', 'PGRST202', '42883'].includes(code);
}
