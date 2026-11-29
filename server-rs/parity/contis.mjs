import { admin, member, guest } from './auth.mjs';
import { file } from './content.mjs';

const conti = (s) => '/contis/' + s.conti;
const song = (s) => conti(s) + '/songs/' + s.contiSong;
const sheet = (s) => song(s) + '/sheet';
const history = (s) => '/history/' + s.history;

export async function contis({check}) {
  await check('conti create', 'POST', '/contis', {token:admin,body:{title:'Parity set',worshipDate:'2026-07-05'},save:(s,b)=>{s.conti=b.id;}});
  await check('conti list', 'GET', '/contis', {token:admin});
  await check('conti get', 'GET', conti, {token:admin});
  await check('conti update', 'PATCH', conti, {token:admin,body:{title:'Updated set',description:'Fixture'}});
  await check('conti add song', 'POST', (s)=>conti(s)+'/songs', {token:admin,body:(s)=>({songId:s.song,key:'D'}),save:(s,b)=>{s.contiSong=b.id;}});
  await check('conti update song', 'PATCH', song, {token:admin,body:{tempo:'120',note:'Bridge'}});
  await check('conti reorder invalid', 'PUT', (s)=>conti(s)+'/songs/reorder', {token:admin,body:{ids:[]}}, 400);
  await check('conti reorder', 'PUT', (s)=>conti(s)+'/songs/reorder', {token:admin,body:(s)=>({ids:[s.contiSong]})});
  await check('conti upload sheet', 'POST', sheet, {token:admin,form:file,save:(s,b)=>{s.sheet=b.sheets[0]?.id;}});
  await check('conti delete sheet', 'DELETE', (s)=>sheet(s)+'/'+s.sheet, {token:admin});
  await check('conti share', 'POST', (s)=>conti(s)+'/share', {token:admin,body:(s)=>({roomId:s.room})});
  await check('room contis', 'GET', (s)=>'/rooms/'+s.room+'/contis', {token:member});
  await check('shared conti read', 'GET', conti, {token:member});
  await check('conti clone', 'POST', (s)=>conti(s)+'/clone', {token:member,save:(s,b)=>{s.clone=b.id;}});
  await check('create history', 'POST', '/history', {token:member,body:(s)=>({contiId:s.conti,worshipDate:'2026-07-05'}),save:(s,b)=>{s.history=b.id;}});
  await check('list history', 'GET', '/history', {token:member});
  await check('get history', 'GET', history, {token:member});
  await check('history private', 'GET', history, {token:guest}, 403);
  await check('conti unshare', 'DELETE', (s)=>conti(s)+'/share/'+s.room, {token:admin});
  await check('history after unshare', 'GET', history, {token:member});
  await check('delete history', 'DELETE', history, {token:member});
  await check('conti delete song', 'DELETE', song, {token:admin});
  await check('conti delete', 'DELETE', conti, {token:admin});
  await check('conti clone delete', 'DELETE', (s)=>'/contis/'+s.clone, {token:member});
  await check('song delete', 'DELETE', (s)=>'/songs/'+s.song, {token:admin});
}
