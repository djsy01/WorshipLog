import { describe, expect, it } from 'vitest';
import { getPasswordValidationError } from '@/lib/password-validation';

describe('비밀번호 검증', () => {
  it.each(['Abcdef1!', 'A1!' + '한'.repeat(23)])('유효한 비밀번호를 허용한다 (%s)', (password) => {
    expect(getPasswordValidationError(password)).toBeNull();
  });

  it.each(['', 'Abcd1!x', 'Abcd1!🔒', 'Abcd1!✌️'])('8자 미만을 거부한다 (%s)', (password) => {
    expect(getPasswordValidationError(password)).toBe('비밀번호는 8자 이상이어야 합니다.');
  });

  it.each(['1234567!', 'Abcdefg!', 'Abcdefg1'])('필수 문자 종류가 빠지면 거부한다 (%s)', (password) => {
    expect(getPasswordValidationError(password)).toBe('비밀번호는 영문, 숫자, 특수문자를 각각 1개 이상 포함해야 합니다.');
  });

  it('멀티바이트 문자로 72바이트를 넘기면 거부한다', () => {
    expect(getPasswordValidationError('A1!' + '한'.repeat(24))).toBe('비밀번호는 72바이트 이하여야 합니다.');
  });
});
