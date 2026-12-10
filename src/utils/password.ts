import crypto from 'crypto';

/**
 * Reusable strong-password policy shared by every endpoint that accepts or
 * generates a password (user creation, password reset and password change).
 * NEVER apply this rule to the login flow: legacy accounts may still hold
 * passwords created before this policy existed.
 */
export const STRONG_PASSWORD_MIN_LENGTH = 8;

export const STRONG_PASSWORD_RULES = {
  minLength: (password: string) => password.length >= STRONG_PASSWORD_MIN_LENGTH,
  uppercase: (password: string) => /[A-Z]/.test(password),
  lowercase: (password: string) => /[a-z]/.test(password),
  number: (password: string) => /[0-9]/.test(password),
  special: (password: string) => /[^A-Za-z0-9]/.test(password),
} as const;

/** User-facing (pt-BR) message returned when the policy is violated. */
export const STRONG_PASSWORD_MESSAGE =
  'A senha deve ter no mínimo 8 caracteres, incluindo pelo menos 1 letra maiúscula, ' +
  '1 letra minúscula, 1 número e 1 caractere especial.';

/** Returns true when the password satisfies every rule of the policy. */
export function isStrongPassword(password: string): boolean {
  return Object.values(STRONG_PASSWORD_RULES).every((rule) => rule(password));
}

// Character sets without visually ambiguous characters
// (no '0', 'O', 'o', '1', 'l' or 'I') so generated credentials can be
// read aloud or transcribed from an e-mail without confusion.
const UPPERCASE_CHARS = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
const LOWERCASE_CHARS = 'abcdefghijkmnpqrstuvwxyz';
const NUMBER_CHARS = '23456789';
const SPECIAL_CHARS = '!@#$%&*-_';
const ALL_CHARS = UPPERCASE_CHARS + LOWERCASE_CHARS + NUMBER_CHARS + SPECIAL_CHARS;

const randomChar = (chars: string): string => chars.charAt(crypto.randomInt(chars.length));

/**
 * Generates a random password that is guaranteed to satisfy the strong
 * password policy: at least one character of each group, filled up to
 * `length` from the union of all groups and shuffled with Fisher-Yates
 * (using crypto.randomInt) so group positions are not predictable.
 */
export function generateStrongPassword(length = 12): string {
  const safeLength = Math.max(length, STRONG_PASSWORD_MIN_LENGTH);
  const chars: string[] = [
    randomChar(UPPERCASE_CHARS),
    randomChar(LOWERCASE_CHARS),
    randomChar(NUMBER_CHARS),
    randomChar(SPECIAL_CHARS),
  ];

  for (let i = chars.length; i < safeLength; i++) {
    chars.push(randomChar(ALL_CHARS));
  }

  // Fisher-Yates shuffle with a cryptographically secure random source.
  for (let i = chars.length - 1; i > 0; i--) {
    const j = crypto.randomInt(i + 1);
    const temp = chars[i]!;
    chars[i] = chars[j]!;
    chars[j] = temp;
  }

  return chars.join('');
}
