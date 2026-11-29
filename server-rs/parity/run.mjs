import { verifyFixtures } from './guard.mjs';
import { suite } from './compare.mjs';
import { authentication } from './auth.mjs';
import { content, posts } from './content.mjs';
import { teams, removeTeams } from './teams.mjs';
import { contis } from './contis.mjs';

import { http } from './http.mjs';

const local = process.argv.includes('--local-fixtures');
const test = suite(local);

if (local) {
  await verifyFixtures();
  await authentication(test);
  await content(test);
  await http(test);
  await teams(test);
  await contis(test);
  await posts(test);
  await removeTeams(test);
} else {
  await test.check('health','GET','/health');
  await test.check('random Bible verse','GET','/bible/random',{random:true});
  await test.check('public songs','GET','/songs');
  await test.check('public posts','GET','/posts');
  const token = process.env.PARITY_ACCESS_TOKEN;
  if (token) {
    for (const path of ['/contis','/history','/organizations','/organizations/invites','/bible/meditations','/bible/search?ref=%EC%8B%9C%2023:1','/spotify/search']) {
      await test.check(path,'GET',path,{token});
    }
  }
}

process.exitCode = test.result() ? 0 : 1;
