INSERT INTO users (id,email,password_hash,name,role,email_verified,updated_at) VALUES
 ('061592db-3f3a-4353-bb2a-cdb85403997d','parity-admin@example.test',:'hash','Admin','admin',true,now()),
 ('3d906f6b-a183-4631-b984-5ea10edfe4ac','parity-member@example.test',:'hash','Member','user',true,now()),
 ('228e3b60-1198-4682-ade3-724761562c3e','parity-guest@example.test',:'hash','Guest','user',true,now()),
 ('36f3a5d5-9d94-4708-b7c3-b115150a49fa','parity-verify@example.test',:'hash','Verification','user',false,now());

INSERT INTO meditations (id,user_id,book,chapter,verse,content)
VALUES ('757e34f1-d230-4790-a012-12af620cc9a8','061592db-3f3a-4353-bb2a-cdb85403997d','시',23,1,'Fixture meditation');

INSERT INTO songs (id,title,is_public,updated_at)
VALUES ('e3efbdcf-d0e1-49e6-84cd-f8b3045ff749',:'marker',true,now());
