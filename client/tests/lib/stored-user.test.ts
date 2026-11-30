import { act, renderHook } from '@testing-library/react';
import { afterEach, beforeEach, expect, it, vi } from 'vitest';
import { useAccessToken, useStoredUser } from '@/lib/stored-user';

beforeEach(() => localStorage.clear());
afterEach(() => vi.restoreAllMocks());

it('저장된 사용자에서 이름과 ID를 읽는다', () => {
  localStorage.setItem('user', JSON.stringify({ id: 'member-1', name: '홍길동', email: 'member@example.com' }));

  expect(renderHook(useStoredUser).result.current).toEqual({ id: 'member-1', name: '홍길동' });
});

it.each(['', '{', 'null', '{"name":"홍길동"}', '{"id":"member-1","name":42}'])
  ('손상되거나 불완전한 사용자 정보를 무시한다 (%s)', (value) => {
    localStorage.setItem('user', value);

    expect(renderHook(useStoredUser).result.current).toBeNull();
  });

it('저장소에 접근할 수 없으면 사용자와 토큰을 비어 있는 것으로 처리한다', () => {
  vi.spyOn(Storage.prototype, 'getItem').mockImplementation(() => {
    throw new DOMException('Storage blocked', 'SecurityError');
  });

  expect(renderHook(useStoredUser).result.current).toBeNull();
  expect(renderHook(useAccessToken).result.current).toBeNull();
});

it('스토리지 변경 이벤트가 발생하면 사용자와 토큰을 다시 읽는다', () => {
  const user = renderHook(useStoredUser);
  const access = renderHook(useAccessToken);
  expect(user.result.current).toBeNull();
  expect(access.result.current).toBeNull();

  act(() => {
    localStorage.setItem('user', '{"id":"member-2","name":"김찬양"}');
    localStorage.setItem('accessToken', 'new-access');
    window.dispatchEvent(new StorageEvent('storage', { key: 'accessToken' }));
  });

  expect(user.result.current).toEqual({ id: 'member-2', name: '김찬양' });
  expect(access.result.current).toBe('new-access');
});
