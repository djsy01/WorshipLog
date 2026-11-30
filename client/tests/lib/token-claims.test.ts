import { describe, expect, it } from 'vitest';
import { readTokenClaims } from '@/lib/token-claims';

function tokenFor(claims: unknown) {
  return `header.${Buffer.from(JSON.stringify(claims)).toString('base64url')}.signature`;
}

describe('토큰 클레임 읽기', () => {
  it('Base64URL 페이로드에서 관리자 ID와 밀리초 만료 시각을 읽는다', () => {
    const token = tokenFor({ sub: '>?', role: 'admin', exp: 1700000000 });

    expect(token.split('.')[1]).toContain('-');
    expect(readTokenClaims(token)).toEqual({ userId: '>?', role: 'admin', expiresAt: 1700000000000 });
  });

  it.each([undefined, 'owner'])('관리자가 아닌 역할은 일반 사용자로 처리한다 (%s)', (role) => {
    expect(readTokenClaims(tokenFor({ sub: 'member-1', role, exp: '1700000000' })))
      .toEqual({ userId: 'member-1', role: 'user', expiresAt: undefined });
  });

  it.each(['', 'header..signature', 'header.%%%.signature', 'header.eA.signature'])
    ('페이로드가 없거나 손상된 토큰을 거부한다 (%s)', (token) => {
      expect(readTokenClaims(token)).toBeNull();
    });

  it.each([{}, { sub: 42 }, null])('문자열 사용자 ID가 없으면 거부한다 (%j)', (claims) => {
    expect(readTokenClaims(tokenFor(claims))).toBeNull();
  });
});
