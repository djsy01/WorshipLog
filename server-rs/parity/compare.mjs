import { isDeepStrictEqual } from 'node:util';
import { normalize } from './normalize.mjs';
import { request } from './request.mjs';
import { targets } from './config.mjs';

export function suite(local) {
  const sides = targets.map((base) => ({ base, state: {} }));
  let pass = 0;
  let fail = 0;
  function compare(label, actual, expected, hint = '') {
    if (isDeepStrictEqual(actual, expected)) {
      pass += 1;
      console.log('PASS ' + label);
      return;
    }
    fail += 1;
    console.error('FAIL ' + label + ' ' + hint);
    console.error(JSON.stringify({ nest: expected, rust: actual }));
  }
  async function check(label, method, path, options = {}, expectedStatus = method === 'POST' ? 201 : 200) {
    const results = await Promise.all(sides.map(async ({base,state}, index) => {
      const resolve = (value) => typeof value === 'function' ? value(state) : value;
      try {
        return await request(base, resolve(path), {
          method, token: options.cross ? options.token(sides[1-index].state) : resolve(options.token), body: resolve(options.body),
          form: resolve(options.form), stream: options.stream, ip: options.ip,
          raw:options.raw, asset:options.asset, headers: options.headers, requestHeaders: options.requestHeaders,
        });
      } catch (error) {
        return { status: 0, body: { failure: error.name, code: error.cause?.code } };
      }
    }));
    const normalized = results.map(({status,body,headers}) => ({status,body:normalize(body,'',options.random,local),headers}));
    if (results.some((r) => r.status === 0 || (expectedStatus !== null && r.status !== expectedStatus))) {
      compare(label, normalized, { expectedStatus });
    } else {
      compare(label, normalized[1], normalized[0]);
    }
    if (options.save) results.forEach((r, i) => {
      if (r.status >= 200 && r.status < 300) options.save(sides[i].state, r.body);
    });
    return results;
  }
  return { check, compare, result() {
    console.log(pass + '/' + (pass + fail) + ' parity cases passed');
    return fail === 0;
  }};
}
