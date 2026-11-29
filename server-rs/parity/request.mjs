export async function request(base, path, options = {}) {
  const { method = 'GET', token, body, stream, form, ip, raw, asset, requestHeaders, headers: capture } = options;
  const headers = {...requestHeaders};
  if (token) headers.authorization = 'Bearer ' + token;
  if (body !== undefined) headers['content-type'] = 'application/json';
  if (ip) headers['x-forwarded-for'] = ip;
  const url = asset ? new URL("/uploads/"+path.replace(/^\//,""),base) : base + path;
  const response = await fetch(url, {
    method, headers, body: raw ?? form ?? (body !== undefined ? JSON.stringify(body) : undefined),
    signal: AbortSignal.timeout(15000),
  });
  if (stream && response.ok) {
    const reader = response.body.getReader();
    return { status: response.status, body: { contentType: response.headers.get('content-type') }, reader };
  }
  const selected = Object.fromEntries((capture ?? []).map((key)=>[key,response.headers.get(key)]));
  const text = await response.text();
  const value = text ? JSON.parse(text) : null;
  return { status: response.status, body: value, headers: selected };
}

export async function event(reader) {
  const decoder = new TextDecoder();
  let buffer = '';
  try {
    while (!buffer.includes('\n\n') || !buffer.includes('data: ')) {
      const { value, done } = await reader.read();
      if (done) throw new Error('SSE closed before the expected event');
      buffer += decoder.decode(value, { stream: true });
    }
    const data = buffer.split('\n').find((line) => line.startsWith('data: '));
    const id = buffer.split('\n').find((line) => line.startsWith('id: '));
    return { id, data: JSON.parse(data.slice(6)) };
  } finally {
    await reader.cancel();
  }
}
