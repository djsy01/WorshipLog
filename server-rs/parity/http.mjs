import { gzipSync } from 'node:zlib';
import { admin } from './auth.mjs';

export async function http({check}) {
  const helmet = [
    'content-security-policy','cross-origin-opener-policy','cross-origin-resource-policy',
    'origin-agent-cluster','referrer-policy','strict-transport-security','x-content-type-options',
    'x-dns-prefetch-control','x-download-options','x-frame-options','x-permitted-cross-domain-policies','x-xss-protection',
  ];
  await check('Helmet security headers','GET','/health',{headers:helmet});
  await check('trailing slash','GET','/health/');
  await check('case insensitive API path','GET','/HeAltH');
  await check('health HEAD','HEAD','/health');
  await check('CORS preflight','OPTIONS','/health',{
    requestHeaders:{
      origin:'http://localhost:3001',
      'access-control-request-method':'GET',
      'access-control-request-headers':'authorization',
    },
    headers:['access-control-allow-origin','access-control-allow-methods','access-control-allow-headers','access-control-allow-credentials'],
  },204);
  await check('malformed JSON before auth','POST','/songs',{
    requestHeaders:{'content-type':'application/json'},raw:'{"title":',
  },400);
  await check('gzip JSON validation','POST','/songs',{
    token:admin, requestHeaders:{'content-type':'application/json','content-encoding':'gzip'},
    raw:gzipSync(JSON.stringify({title:false})),
  },400);
  await check('gzip JSON body exceeds 100 KiB','POST','/songs',{
    token:admin, requestHeaders:{'content-type':'application/json','content-encoding':'gzip'},
    raw:gzipSync(JSON.stringify({title:'x'.repeat(102400)})),
  },413);
  await check('JSON body exceeds 100 KiB','POST','/songs',{
    token:admin,body:{title:'x'.repeat(102400)},
  },413);
  await check('wrong multipart field','POST','/uploads',{
    token:admin,form:()=> {
      const form = new FormData();
      form.append('wrong',new Blob(['text'],{type:'image/png'}),'wrong.png');
      return form;
    },
  },400);
  await check('declared PNG with non-image payload','POST','/uploads',{
    token:admin,form:()=> {
      const form = new FormData();
      form.append('file',new Blob(['text'],{type:'image/png'}),'wrong.png');
      return form;
    },
  },400);
  await check('static upload HEAD','HEAD',(s)=>s.upload?.split('/uploads/').at(-1),{
    asset:true,headers:['x-content-type-options','content-type','content-length'],
  });
  await check('static dotfile denial','GET','/.incoming/missing',{asset:true},404);
}
