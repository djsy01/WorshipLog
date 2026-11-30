import { afterEach, beforeEach, expect, it, vi } from 'vitest';
import { API_URL, authHeaders, request } from '@/lib/api/request';

const path = '/example';
const fetchMock = vi.fn<typeof fetch>();
const refreshPath = `${API_URL}/auth/refresh`;

function accessToken(expiresIn: number) {
  const claims = { sub: 'member-1', exp: Math.floor(Date.now() / 1000) + expiresIn };
  return `header.${Buffer.from(JSON.stringify(claims)).toString('base64url')}.signature`;
}

function saveSession(access: string) {
  localStorage.setItem('accessToken', access);
  localStorage.setItem('refreshToken', 'old-refresh');
  localStorage.setItem('user', '{"id":"member-1","name":"홍길동"}');
}

beforeEach(() => {
  localStorage.clear();
  fetchMock.mockReset();
  vi.stubGlobal('fetch', fetchMock);
});
afterEach(() => {
  vi.unstubAllGlobals();
  window.history.replaceState(null, '', '/');
});

it.each([false, true])('토큰을 갱신해 보호된 요청을 보낸다 (이미 만료됨: %s)', async (expired) => {
  const prior = accessToken(expired ? -60 : 60);
  const next = accessToken(120);
  saveSession(prior);
  const calls: [string, string | null][] = [];
  fetchMock.mockImplementation(async (url, options) => {
    const authorization = new Headers(options?.headers).get('Authorization');
    calls.push([String(url), authorization]);
    if (url === refreshPath) return Response.json({ accessToken: next, refreshToken: 'new-refresh' });
    if (authorization === `Bearer ${next}`) return Response.json({ ok: true });
    return Response.json({}, { status: 401 });
  });

  await expect(request(path, { headers: authHeaders(prior) })).resolves.toEqual({ ok: true });

  const priorRequest = expired ? [] : [[`${API_URL}${path}`, `Bearer ${prior}`]];
  expect(calls).toEqual([...priorRequest, [refreshPath, 'Bearer old-refresh'], [`${API_URL}${path}`, `Bearer ${next}`]]);
  expect(localStorage.getItem('accessToken')).toBe(next);
  expect(localStorage.getItem('refreshToken')).toBe('new-refresh');
});

it('갱신이 거부되면 세션을 지우고 원래 요청을 다시 보내지 않는다', async () => {
  window.history.replaceState(null, '', '/login');
  const prior = accessToken(60);
  saveSession(prior);
  fetchMock.mockImplementation(async () => Response.json({}, { status: 401 }));

  await expect(request(path, { headers: authHeaders(prior) })).rejects.toThrow('세션이 만료되었습니다.');
  expect(fetchMock).toHaveBeenCalledTimes(2);
  expect(fetchMock.mock.calls[1][0]).toBe(refreshPath);
  expect(localStorage.length).toBe(0);
});
