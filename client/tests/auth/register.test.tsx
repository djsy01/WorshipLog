import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { beforeEach, expect, it, vi } from 'vitest';
import RegisterPage from '@/app/(auth)/register/page';
import { authApi } from '@/lib/api';
import { TEST_PASSWORD, TEST_PASSWORD_MISMATCH } from '../fixtures';

const push = vi.fn();
vi.mock('next/navigation', () => ({ useRouter: () => ({ push }) }));
vi.mock('@/lib/api', () => ({ authApi: { register: vi.fn() } }));

const register = vi.mocked(authApi.register);
const emailAddress = 'member+team@example.com';
beforeEach(() => vi.resetAllMocks());

async function submitRegistration(name: string, email: string, password: string, confirm = password) {
  const user = userEvent.setup();
  render(<RegisterPage />);
  const nameField = screen.getByRole<HTMLInputElement>('textbox', { name: '이름' });
  const emailField = screen.getByRole<HTMLInputElement>('textbox', { name: '이메일' });
  if (name) await user.type(nameField, name);
  if (email) await user.type(emailField, email);
  await user.type(screen.getByLabelText('비밀번호', { exact: true }), password);
  await user.type(screen.getByLabelText('비밀번호 확인', { exact: true }), confirm);
  await user.click(screen.getByRole('button', { name: '회원가입' }));
  return { nameField, emailField };
}

it.each([['', emailAddress, 'valueMissing'], ['홍길동', 'invalid-email', 'typeMismatch']] as const)
  ('필수 입력 또는 이메일 형식이 잘못되면 제출을 막는다 (%s, %s)', async (name, email, reason) => {
    const { nameField, emailField } = await submitRegistration(name, email, TEST_PASSWORD);
    const invalidField = name ? emailField : nameField;
    expect(invalidField.validity[reason]).toBe(true);
    expect(invalidField.validationMessage).not.toBe('');
    expect(register).not.toHaveBeenCalled();
  });

it.each([
  ['Short1!', 'Short1!', '비밀번호는 8자 이상이어야 합니다.'],
  ['Abcdef12', 'Abcdef12', '비밀번호는 영문, 숫자, 특수문자를 각각 1개 이상 포함해야 합니다.'],
  [TEST_PASSWORD, TEST_PASSWORD_MISMATCH, '비밀번호가 일치하지 않습니다.'],
])('유효하지 않은 비밀번호의 안내를 표시한다 (%s, %s)', async (password, confirm, message) => {
  await submitRegistration('홍길동', emailAddress, password, confirm);
  expect(screen.getByText(message)).toBeVisible();
  expect(register).not.toHaveBeenCalled();
});

it('회원가입 정보를 전송하고 이메일 인증으로 이동한다', async () => {
  register.mockResolvedValueOnce({ message: '인증 이메일을 발송했습니다.' });
  await submitRegistration('홍길동', emailAddress, TEST_PASSWORD);
  expect(register).toHaveBeenCalledExactlyOnceWith({ name: '홍길동', email: emailAddress, password: TEST_PASSWORD });
  expect(push).toHaveBeenCalledWith('/verify-email?email=member%2Bteam%40example.com');
});

it('회원가입에 실패하면 API 오류를 표시한다', async () => {
  register.mockRejectedValueOnce(new Error('이미 가입된 이메일입니다.'));
  await submitRegistration('홍길동', emailAddress, TEST_PASSWORD);

  expect(await screen.findByText('이미 가입된 이메일입니다.')).toBeVisible();
  expect(push).not.toHaveBeenCalled();
});
