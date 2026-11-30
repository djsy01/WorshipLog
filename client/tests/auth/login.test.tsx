import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { beforeEach, expect, it, vi } from 'vitest';
import LoginPage from '@/app/(auth)/login/page';
import { authApi } from '@/lib/api';

const push = vi.fn();
vi.mock('next/navigation', () => ({
  useRouter: () => ({ push }),
  useSearchParams: () => new URLSearchParams(),
}));
vi.mock('@/lib/api', () => ({ authApi: { login: vi.fn() } }));

const login = vi.mocked(authApi.login);
const emailAddress = 'member@example.com';

beforeEach(() => {
  vi.resetAllMocks();
  localStorage.clear();
});

function renderLogin() {
  const user = userEvent.setup();
  render(<LoginPage />);
  const email = screen.getByRole<HTMLInputElement>('textbox', { name: '이메일' });
  const password = screen.getByLabelText<HTMLInputElement>('비밀번호', { exact: true });
  return { user, email, password, submit: screen.getByRole('button', { name: '로그인' }) };
}

async function submitLogin(address: string, secret: string) {
  const { user, email, password, submit } = renderLogin();
  if (address) await user.type(email, address);
  if (secret) await user.type(password, secret);
  await user.click(submit);
  return { email, password };
}

it.each(['', 'invalid-email'])('빈 필드 또는 잘못된 이메일로 로그인할 수 없다 (%s)', async (value) => {
  const { email, password } = await submitLogin(value, value ? 'password' : '');
  expect(email.validationMessage).not.toBe('');
  expect(value ? email.validity.typeMismatch : password.validity.valueMissing).toBe(true);
  expect(login).not.toHaveBeenCalled();
});

it('로그인 정보를 전송하고 성공 시 대시보드로 이동한다', async () => {
  login.mockResolvedValueOnce({
    accessToken: 'access', refreshToken: 'refresh', user: { id: 'member-1', email: emailAddress, name: '홍길동' },
  });
  await submitLogin(emailAddress, 'previous-password');

  expect(login).toHaveBeenCalledExactlyOnceWith({ email: emailAddress, password: 'previous-password' });
  expect(push).toHaveBeenCalledWith('/dashboard');
});

it('로그인에 실패하면 API 오류를 표시한다', async () => {
  login.mockRejectedValueOnce(new Error('이메일 또는 비밀번호가 올바르지 않습니다.'));
  await submitLogin(emailAddress, 'wrong-password');

  expect(await screen.findByText('이메일 또는 비밀번호가 올바르지 않습니다.')).toBeVisible();
  expect(push).not.toHaveBeenCalled();
});
