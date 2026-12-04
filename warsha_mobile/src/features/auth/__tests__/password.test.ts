import type { TFunction } from 'i18next';
import { authErrorTarget, isValidEgyptianMobile, passwordScore, validatePassword } from '../password';
import { normalizeOtp } from '../otp';

const t = ((key: string) => key) as unknown as TFunction;

describe('validatePassword', () => {
  it.each([
    ['', 'required'],
    ['    ', 'passwordCannotBeSpaces'],
    ['Ab1!', 'passwordRequirementLength'],
    ['abcdefg1!', 'passwordRequirementUppercase'],
    ['ABCDEFG1!', 'passwordRequirementLowercase'],
    ['Abcdefgh!', 'passwordRequirementNumber'],
    ['Abcdefg12', 'passwordRequirementSpecial'],
  ])('%j -> %s', (input, expected) => {
    expect(validatePassword(input, t)).toBe(expected);
  });

  it('accepts a strong password, ignoring surrounding spaces', () => {
    expect(validatePassword(' Passw0rd! ', t)).toBeUndefined();
    expect(passwordScore('Passw0rd!')).toBe(5);
  });
});

describe('isValidEgyptianMobile', () => {
  it.each(['01012345678', '01112345678', '01212345678', '01512345678', '+20 101 234 5678', '201012345678'])('accepts %s', (v) =>
    expect(isValidEgyptianMobile(v)).toBe(true),
  );
  it.each(['01312345678', '0101234567', '1012345678', 'abc'])('rejects %s', (v) => expect(isValidEgyptianMobile(v)).toBe(false));
});

describe('authErrorTarget', () => {
  it('maps backend messages to the field they belong to', () => {
    expect(authErrorTarget('Incorrect password')).toBe('password');
    expect(authErrorTarget('User not found')).toBe('email');
    expect(authErrorTarget('Invalid input')).toBe('email');
    expect(authErrorTarget('Server exploded')).toBe('generic');
  });
});

describe('normalizeOtp', () => {
  it('converts Arabic-Indic digits and drops everything else, up to 6', () => {
    expect(normalizeOtp('١٢٣٤٥٦')).toBe('123456');
    expect(normalizeOtp('۱۲3-4 5')).toBe('12345');
    expect(normalizeOtp('12345678')).toBe('123456');
  });
});
