const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const date = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z$/;
const jwt = /^[\w-]+\.[\w-]+\.[\w-]+$/;
const generatedDates = new Set([
  'timestamp', 'createdAt', 'updatedAt', 'joinedAt', 'sharedAt',
  'expiresAt', 'usedAt', 'emailVerifiedAt',
]);

export function normalize(value, key = '', random = false, generated = true) {
  if (Array.isArray(value)) return value.map((item) => normalize(item, key, random, generated));
  if (value !== null && typeof value === 'object') {
    return Object.fromEntries(Object.entries(value).map(([k, v]) => [k, normalize(v, k, random, generated)]));
  }
  if (random && ['book', 'chapter', 'verse', 'content'].includes(key)) return typeof value;
  if (typeof value !== 'string') return value;
  if (generated && (key === 'id' || key.endsWith('Id') || key === 'createdBy') && uuid.test(value)) return '<uuid>';
  if (generatedDates.has(key) && date.test(value)) return '<ISO timestamp>';
  if (['accessToken', 'refreshToken'].includes(key) && jwt.test(value)) {
    const [header, payload] = value.split('.');
    const parse = (segment) => JSON.parse(Buffer.from(segment, 'base64url'));
    const claims = Object.fromEntries(Object.entries(parse(payload)).map(([k,v]) => [
      k, ['iat', 'exp'].includes(k) ? typeof v : normalize(v, k === 'sub' || k === 'jti' ? 'id' : k),
    ]));
    return { header: parse(header), claims };
  }
  if (generated && key === 'token' && /^[0-9a-f]{40}$/.test(value)) return '<invite token>';
  if (generated && (key === 'url' || ['sheetMusicUrl', 'fileUrl'].includes(key))) {
    return value.replace(/^(https?:\/\/[^/]+\/uploads\/)(.*)$/i, (_, _base, path) => '/uploads/' + path
      .split('/').map((part) => {
        if (uuid.test(part)) return '<uuid>';
        return part.replace(/^(\d{10,}|song|conti)-([a-f\d-]{36})(\.[a-z]+)$/i, (all, prefix, id, ext) =>
          uuid.test(id) ? (Number.isNaN(Number(prefix)) ? prefix : '<timestamp>') + '-<uuid>' + ext : all);
      }).join('/'));
  }
  return value;
}
