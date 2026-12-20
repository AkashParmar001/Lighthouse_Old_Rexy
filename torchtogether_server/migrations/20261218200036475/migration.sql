BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "torch_match_seat" (
    "id" bigserial PRIMARY KEY,
    "roundId" bigint NOT NULL,
    "playerId" bigint NOT NULL,
    "ticketDigest" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "torch_seat_ticket" ON "torch_match_seat" USING btree ("ticketDigest");
CREATE UNIQUE INDEX "torch_seat_player" ON "torch_match_seat" USING btree ("playerId", "roundId");
CREATE INDEX "torch_seat_round" ON "torch_match_seat" USING btree ("roundId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "torch_member" (
    "id" bigserial PRIMARY KEY,
    "roomId" bigint NOT NULL,
    "playerId" bigint NOT NULL,
    "ticketDigest" text NOT NULL,
    "nickname" text NOT NULL,
    "foldedName" text NOT NULL,
    "color" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "torch_member_ticket" ON "torch_member" USING btree ("ticketDigest");
CREATE UNIQUE INDEX "torch_member_player" ON "torch_member" USING btree ("roomId", "playerId");
CREATE UNIQUE INDEX "torch_member_name" ON "torch_member" USING btree ("roomId", "foldedName");
CREATE UNIQUE INDEX "torch_member_color" ON "torch_member" USING btree ("roomId", "color");
CREATE INDEX "torch_member_profile" ON "torch_member" USING btree ("playerId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "torch_player" (
    "id" bigserial PRIMARY KEY,
    "subject" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "torch_player_subject" ON "torch_player" USING btree ("subject");

--
-- ACTION ALTER TABLE
--
CREATE INDEX "torch_round_deadline" ON "torch_round" USING btree ("deadline");
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "torch_match_seat"
    ADD CONSTRAINT "torch_match_seat_fk_0"
    FOREIGN KEY("roundId")
    REFERENCES "torch_round"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "torch_match_seat"
    ADD CONSTRAINT "torch_match_seat_fk_1"
    FOREIGN KEY("playerId")
    REFERENCES "torch_player"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "torch_member"
    ADD CONSTRAINT "torch_member_fk_0"
    FOREIGN KEY("roomId")
    REFERENCES "torch_room"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "torch_member"
    ADD CONSTRAINT "torch_member_fk_1"
    FOREIGN KEY("playerId")
    REFERENCES "torch_player"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;


-- Application data migration. The old roster was ordered [digest,name,color].
-- The first access digest on a round belongs to its host, never a player.
INSERT INTO torch_player (subject,"createdAt")
SELECT 'guest:' || ticket, CURRENT_TIMESTAMP AT TIME ZONE 'UTC'
FROM (
 SELECT seat->>0 AS ticket FROM torch_room r CROSS JOIN LATERAL jsonb_array_elements(r.members::jsonb) seat
 UNION
 SELECT ticket FROM torch_round r CROSS JOIN LATERAL json_array_elements_text(r."accessDigests") WITH ORDINALITY AS a(ticket,pos) WHERE pos > 1
) AS known;

INSERT INTO torch_member ("roomId","playerId","ticketDigest",nickname,"foldedName",color)
SELECT r.id,p.id,seat->>0,seat->>1,lower(seat->>1),seat->>2
FROM torch_room r CROSS JOIN LATERAL jsonb_array_elements(r.members::jsonb) WITH ORDINALITY AS a(seat,pos)
JOIN torch_player p ON p.subject='guest:' || (seat->>0)
ORDER BY r.id,pos;

INSERT INTO torch_match_seat ("roundId","playerId","ticketDigest")
SELECT r.id,p.id,ticket FROM torch_round r
CROSS JOIN LATERAL json_array_elements_text(r."accessDigests") WITH ORDINALITY AS a(ticket,pos)
JOIN torch_player p ON p.subject='guest:' || ticket WHERE pos > 1;

-- Abort the whole transaction if an existing participant was missed.
DO $$
BEGIN
 IF (SELECT count(*) FROM torch_member) <> (SELECT coalesce(sum(jsonb_array_length(members::jsonb)),0) FROM torch_room)
 OR (SELECT count(*) FROM torch_match_seat) <> (SELECT coalesce(sum(json_array_length("accessDigests")-1),0) FROM torch_round)
 THEN RAISE EXCEPTION 'Roster backfill mismatch'; END IF;
END $$;

UPDATE torch_room SET members='[]';
ALTER TABLE torch_room ADD CONSTRAINT torch_room_roster_moved CHECK (members='[]');
ALTER TABLE torch_member ADD CONSTRAINT torch_member_valid CHECK (
 char_length(nickname) BETWEEN 1 AND 24 AND color ~ '^#[0-9A-F]{6}$' AND "ticketDigest" ~ '^[0-9a-f]{64}$');
ALTER TABLE torch_match_seat ADD CONSTRAINT torch_match_valid CHECK ("ticketDigest" ~ '^[0-9a-f]{64}$');
ALTER TABLE torch_round ADD CONSTRAINT torch_round_duration CHECK ("durationMs" BETWEEN 1000 AND 90000);

--
-- MIGRATION VERSION FOR torchtogether
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('torchtogether', '20261218200036475', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261218200036475', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
