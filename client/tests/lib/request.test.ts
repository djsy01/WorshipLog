import { afterEach, beforeEach, expect, it, vi } from 'vitest';
import { API_URL, authHeaders, request, uploadFile } from '@/lib/api/request';

const fetchMock = vi.fn<typeof fetch>();
const path = '/example';

beforeEach(() => {
  localStorage.clear();
  fetchMock.mockReset();
  vi.stubGlobal('fetch', fetchMock);
});
afterEach(() => vi.unstubAllGlobals());

it('JSON 요청에 기본 Content-Type과 사용자 헤더 및 저장된 인증 토큰을 함께 보낸다', async () => {
  localStorage.setItem('accessToken', 'stored-access');
  const headers = new Headers(authHeaders(localStorage.getItem('accessToken') ?? ''));
  headers.set('X-Request-Id', 'request-1');
  const body = JSON.stringify({ name: '홍길동' });
  fetchMock.mockResolvedValueOnce(Response.json({ id: 'member-1' }));

  await expect(request(path, { method: 'POST', headers, body })).resolves.toEqual({ id: 'member-1' });

  expect(fetchMock).toHaveBeenCalledExactlyOnceWith(`${API_URL}${path}`, {
    method: 'POST', body, headers: new Headers({
      'Content-Type': 'application/json', 'X-Request-Id': 'request-1', Authorization: 'Bearer stored-access',
    }),
  });
});

it('호출자가 지정한 Content-Type을 유지한다', async () => {
  fetchMock.mockResolvedValueOnce(Response.json({}));
  await request(path, { method: 'POST', headers: [['content-type', 'text/plain']], body: 'plain text' });

  expect(new Headers(fetchMock.mock.calls[0][1]?.headers).get('Content-Type')).toBe('text/plain');
});

it('파일 업로드의 multipart Content-Type은 브라우저에 맡긴다', async () => {
  fetchMock.mockResolvedValueOnce(Response.json({}));
  const file = new File(['notes'], 'notes.txt');
  await uploadFile(path, 'access', file);

  const [, options] = fetchMock.mock.calls[0];
  expect(new Headers(options?.headers).has('Content-Type')).toBe(false);
  expect((options?.body as FormData).get('file')).toBe(file);
});

it.each([
  ['400 JSON', Response.json({ message: '잘못된 요청입니다.' }, { status: 400 }), '잘못된 요청입니다.'],
  ['500 JSON', Response.json({}, { status: 500 }), '요청에 실패했습니다.'],
  ['401 JSON', Response.json({ message: '로그인이 필요합니다.' }, { status: 401 }), '로그인이 필요합니다.'],
  ['502 HTML', new Response('<h1>Bad Gateway</h1>', { status: 502 }), '요청에 실패했습니다.'],
])('인증 헤더가 없는 HTTP %s 응답의 오류를 전달한다', async (_label, response, message) => {
  fetchMock.mockResolvedValueOnce(response);
  await expect(request(path)).rejects.toThrow(message);
  expect(fetchMock).toHaveBeenCalledTimes(1);
});
it('네트워크 오류를 호출자에게 전달한다', async () => {
  fetchMock.mockRejectedValueOnce(new TypeError('Failed to fetch'));
  await expect(request(path)).rejects.toThrow('Failed to fetch');
});
