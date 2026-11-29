import { admin, guest } from './auth.mjs';
import { fixture } from './config.mjs';

export const file = () => {
  const form = new FormData();
  const png = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aD1sAAAAASUVORK5CYII=', 'base64');
  form.append('file',new Blob([png],{type:'image/png'}),'fixture.png');
  return form;
};

export async function content({check}) {
  await check('songs anonymous list', 'GET', '/songs');
  await check('song unauthenticated', 'GET', '/songs/' + fixture.missing, {}, 401);
  await check('song missing', 'GET', '/songs/' + fixture.missing, {token:admin}, 404);
  await check('song validation', 'POST', '/songs', {token:admin,body:{tempo:'fast',isPublic:7,extra:true}}, 400);
  await check('song create', 'POST', '/songs', {token:admin,body:{title:'Parité 찬양',artist:'Fixture',scriptureRef:'시 22-23',tempo:90,isPublic:false},save:(s,b)=>{s.song=b.id;}});
  await check('song get', 'GET', (s)=>'/songs/'+s.song, {token:admin});
  await check('song private', 'GET', (s)=>'/songs/'+s.song, {token:guest}, 403);
  await check('song update', 'PATCH', (s)=>'/songs/'+s.song, {token:admin,body:{tempo:91,artist:null,isPublic:true}});
  await check('song search', 'GET', '/songs?search='+encodeURIComponent('시 23'), {token:admin});
  await check('song sheet denied', 'POST', (s)=>'/songs/'+s.song+'/sheet', {token:guest,form:file}, 403);
  await check('song sheet', 'POST', (s)=>'/songs/'+s.song+'/sheet', {token:admin,form:file});
  await check('song sheet delete', 'DELETE', (s)=>'/songs/'+s.song+'/sheet', {token:admin});
  await check('upload missing', 'POST', '/uploads', {token:admin,form:()=>new FormData()}, 400);
  await check('upload', 'POST', '/uploads', {token:admin,form:file,save:(s,b)=>{s.upload=b.url;}});
  await check('bible random', 'GET', '/bible/random', {random:true});
  await check('bible today', 'GET', '/bible/today', {token:admin,save:(s,b)=>{s.meditation=b.meditationId;}});
  await check('bible list', 'GET', '/bible/meditations', {token:admin});
  await check('bible note', 'PATCH', (s)=>'/bible/meditations/'+s.meditation, {token:admin,body:{note:'Fixture note'}});
  await check('bible search', 'GET', '/bible/search?ref='+encodeURIComponent('시 23:1-2, 빌 4:13'), {token:admin});
  await check('music blank search', 'GET', '/spotify/search?q=%20', {token:admin});
  await check('music provider search', 'GET', '/spotify/search?q=Amazing%20Grace', {token:admin},null);
}

export async function posts({check}) {
  await check('post validation', 'POST', '/posts', {token:admin,body:{category:5,fileUrl:'ftp://host',isAnonymous:2,unknown:3}}, 400);
  await check('create post', 'POST', '/posts', {token:admin,body:(s)=>({title:'Fixture',content:'Post',category:'free',meditationId:s.meditation,fileUrl:s.upload}),save:(s,b)=>{s.post=b.id;}});
  await check('post anonymous list', 'GET', '/posts?category=free');
  await check('post own list', 'GET', '/posts', {token:admin});
  await check('post cursor', 'GET', (s)=>'/posts?cursor='+s.post, {token:admin});
  await check('create comment', 'POST', (s)=>'/posts/'+s.post+'/comments', {token:admin,body:{content:'Comment'},save:(s,b)=>{s.comment=b.id;}});
  await check('comments anonymous view', 'GET', (s)=>'/posts/'+s.post+'/comments');
  await check('delete foreign comment', 'DELETE', (s)=>'/posts/'+s.post+'/comments/'+s.comment, {token:guest}, 403);
  await check('delete comment', 'DELETE', (s)=>'/posts/'+s.post+'/comments/'+s.comment, {token:admin});
  await check('delete post', 'DELETE', (s)=>'/posts/'+s.post, {token:admin});
}
