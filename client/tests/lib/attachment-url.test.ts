import { describe, expect, it } from 'vitest';
import { safeAttachmentUrl } from '@/lib/attachment-url';

describe('첨부파일 URL 검증', () => {
  it.each([
    ['http://cdn.example.com/file.pdf', 'http://cdn.example.com/file.pdf'],
    ['https://CDN.EXAMPLE.COM:443/my file.pdf?download=1', 'https://cdn.example.com/my%20file.pdf?download=1'],
  ])('HTTP(S) 주소를 정규화한다 (%s)', (input, expected) => {
    expect(safeAttachmentUrl(input)).toBe(expected);
  });

  it.each([
    undefined, null, '', '/file.pdf', '//cdn.example.com/file.pdf', 'https://',
    'file:///file.pdf', 'data:text/plain,hello',
    'https://user@cdn.example.com/file.pdf', 'https://:pass@cdn.example.com/file.pdf',
  ])('누락되거나 허용되지 않는 주소를 거부한다 (%s)', (input) => {
    expect(safeAttachmentUrl(input)).toBeNull();
  });
});
