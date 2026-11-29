import { request } from './request.mjs';
import { targets } from './config.mjs';

export async function verifyFixtures() {
  if (targets.some((base) => !['localhost','127.0.0.1','[::1]'].includes(new URL(base).hostname))) {
    throw new Error('Fixture mode requires local loopback servers and disposable databases.');
  }
  const marker = process.env.PARITY_FIXTURE_MARKER;
  if (!/^worshiplog-fixture-[a-f0-9-]{36}$/.test(marker ?? '')) {
    throw new Error('Run parity/local.sh to provision fixture databases.');
  }
  const found = await Promise.all(targets.map(async (base) => {
    const result = await request(base,'/songs?search='+encodeURIComponent(marker));
    return result.status === 200 && result.body.some((song) => song.title === marker);
  }));
  if (found.some((ready) => !ready)) {
    throw new Error('Fixture marker missing. No write requests were sent.');
  }
}
