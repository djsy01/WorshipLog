import { fixture } from './config.mjs';

const login = (email) => ({ email, password: fixture.password });
export const admin = (s) => s.admin?.accessToken;
export const member = (s) => s.member?.accessToken;
export const guest = (s) => s.guest?.accessToken;

export async function authentication({check}) {
  await check('health', 'GET', '/health');
  await check('register validation', 'POST', '/auth/register', {body:{email:'invalid',password:7,name:'a',extra:true}}, 400);
  await check('register', 'POST', '/auth/register', {body:{...login(fixture.register), name:'Registration'}});
  await check('register duplicate', 'POST', '/auth/register', {body:{...login(fixture.register), name:'Registration'}}, 409);
  await check('login unverified', 'POST', '/auth/login', {body:login(fixture.register),ip:'198.51.100.1'}, 403);
  await check('login wrong password', 'POST', '/auth/login', {body:{...login(fixture.admin),password:'wrong'},ip:'198.51.100.1'}, 401);
  await check('email verification malformed', 'POST', '/auth/verify-email?token=bad', {}, 400);
  await check('email verification', 'POST', '/auth/verify-email?token=' + '1'.repeat(64), {save:(s,b)=>{s.verified=b;}});
  await check('resend missing', 'POST', '/auth/resend-verification', {body:{email:'parity-missing@example.test'}}, 404);
  await check('resend already verified', 'POST', '/auth/resend-verification', {body:{email:fixture.admin}}, 400);
  for (const role of ['admin','member','guest']) {
    await check('login ' + role, 'POST', '/auth/login', {body:login(fixture[role]),save:(s,b)=>{s[role]=b;}});
  }
  await check('cross-server access tokens', 'GET', '/contis', {token:admin,cross:true});
  await check('resend unverified with dummy Resend key', 'POST', '/auth/resend-verification', {body:{email:fixture.register}}, 400);
  await check('refresh', 'POST', '/auth/refresh', {token:(s)=>s.verified?.refreshToken, save:(s,b)=>{s.rotated=b;}});
  await check('refresh replay', 'POST', '/auth/refresh', {token:(s)=>s.verified?.refreshToken}, 401);
  await check('fcm token', 'PATCH', '/auth/fcm-token', {token:member,body:{token:'parity-fake-fcm'}});
  await check('logout', 'POST', '/auth/logout', {token:(s)=>s.rotated?.accessToken});
  await check('refresh after logout', 'POST', '/auth/refresh', {token:(s)=>s.rotated?.refreshToken}, 401);
  for (let i = 1; i <= 6; i += 1) {
    await check('register throttle ' + i, 'POST', '/auth/register', {ip:'198.51.100.2',body:{},headers:i <= 5 ? ['x-ratelimit-limit','x-ratelimit-remaining','x-ratelimit-reset'] : ['retry-after']}, i <= 5 ? 400 : 429);
  }
  await check('unknown route', 'GET', '/__parity_missing', {}, 404);
}
