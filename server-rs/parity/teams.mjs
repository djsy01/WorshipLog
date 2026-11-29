import { admin, member, guest } from './auth.mjs';
import { fixture } from './config.mjs';
import { event } from './request.mjs';
import { normalize } from './normalize.mjs';

const org = (s) => '/organizations/' + s.org;
const room = (s) => '/rooms/' + s.room;

export async function teams({check,compare}) {
  await check('create organization', 'POST', '/organizations', {token:admin,body:{name:'Parity team'},save:(s,b)=>{s.org=b.id;}});
  await check('list organizations', 'GET', '/organizations', {token:admin});
  await check('get organization', 'GET', org, {token:admin});
  await check('organization forbidden', 'GET', org, {token:guest}, 403);
  await check('organization link invite', 'POST', (s)=>org(s)+'/invite', {token:admin,save:(s,b)=>{s.invitation=b.token;}});
  await check('organization join link', 'POST', (s)=>'/organizations/join/'+s.invitation, {token:guest});
  await check('organization leave', 'DELETE', (s)=>org(s)+'/leave', {token:guest});
  await check('organization invite validation', 'POST', (s)=>org(s)+'/invite-email', {token:admin,body:{email:'invalid'}}, 400);
  await check('organization invite member', 'POST', (s)=>org(s)+'/invite-email', {token:admin,body:{email:fixture.member}});
  await check('organization invites list', 'GET', '/organizations/invites', {token:member,save:(s,b)=>{s.memberInvite=b[0]?.id;}});
  await check('organization invite accept', 'POST', (s)=>'/organizations/invites/'+s.memberInvite+'/accept', {token:member});
  await check('organization invite guest', 'POST', (s)=>org(s)+'/invite-email', {token:admin,body:{email:fixture.guest}});
  await check('organization guest invites list', 'GET', '/organizations/invites', {token:guest,save:(s,b)=>{s.guestInvite=b[0]?.id;}});
  await check('organization invite reject', 'POST', (s)=>'/organizations/invites/'+s.guestInvite+'/reject', {token:guest});
  await check('organization sub leader', 'PATCH', (s)=>org(s)+'/members/'+s.member?.user.id+'/sub-leader', {token:admin,body:{isSubLeader:true}});
  await check('room create forbidden', 'POST', '/rooms', {token:guest,body:(s)=>({orgId:s.org,name:'No access'})}, 403);
  await check('create room', 'POST', '/rooms', {token:member,body:(s)=>({orgId:s.org,name:'Parity room'}),save:(s,b)=>{s.room=b.id;}});
  await check('list rooms', 'GET', (s)=>'/rooms?orgId='+s.org, {token:admin});
  await check('room org stream forbidden', 'GET', (s)=>'/rooms/stream/org?orgId='+s.org, {token:guest}, 403);
  const orgStreams = await check('organization SSE with query token', 'GET', (s)=>'/rooms/stream/org?orgId='+s.org+'&token='+admin(s), {stream:true});
  const roomStreams = await check('room SSE', 'GET', (s)=>room(s)+'/stream', {token:admin,stream:true});
  await check('create message', 'POST', (s)=>room(s)+'/messages', {token:admin,body:{content:'SSE parity'},save:(s,b)=>{s.message=b.id;}});
  for (const [label, streams] of [['organization',orgStreams],['room',roomStreams]]) {
    const results = await Promise.all(streams.map(async ({reader}) => {
      try { return reader ? normalize(await event(reader)) : null; }
      catch (error) { return { failure: error.name }; }
    }));
    const [nest, rust] = results;
    compare(label+' SSE event',rust,nest?.data ? nest : { data: 'message event' });
  }
  await check('list messages', 'GET', (s)=>room(s)+'/messages', {token:member});
  await check('delete message', 'DELETE', (s)=>room(s)+'/messages/'+s.message, {token:admin});
}

export async function removeTeams({check}) {
  await check('delete room', 'DELETE', room, {token:member});
  await check('organization join again', 'POST', (s)=>'/organizations/join/'+s.invitation, {token:guest});
  await check('organization kick', 'DELETE', (s)=>org(s)+'/members/'+s.guest?.user.id, {token:member});
  await check('organization transfer', 'PATCH', (s)=>org(s)+'/members/'+s.member?.user.id+'/transfer', {token:admin});
  await check('organization delete', 'DELETE', org, {token:member});
}
