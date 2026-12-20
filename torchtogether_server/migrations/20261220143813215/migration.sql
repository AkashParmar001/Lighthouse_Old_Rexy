BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "torch_clue_contributor" (
    "id" bigserial PRIMARY KEY,
    "discoveryId" bigint NOT NULL,
    "seatId" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "torch_contributor_pair" ON "torch_clue_contributor" USING btree ("discoveryId", "seatId");
CREATE INDEX "torch_contributor_seat" ON "torch_clue_contributor" USING btree ("seatId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "torch_clue_discovery" (
    "id" bigserial PRIMARY KEY,
    "roundId" bigint NOT NULL,
    "clue" bigint NOT NULL,
    "elapsedMs" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "torch_discovery_round" ON "torch_clue_discovery" USING btree ("roundId", "clue");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "torch_player_session" (
    "id" bigserial PRIMARY KEY,
    "seatId" bigint NOT NULL,
    "opened" timestamp without time zone NOT NULL,
    "closed" timestamp without time zone,
    "reason" text NOT NULL
);

-- Indexes
CREATE INDEX "torch_session_seat" ON "torch_player_session" USING btree ("seatId");
CREATE INDEX "torch_session_open" ON "torch_player_session" USING btree ("closed", "opened");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "torch_player_stats" (
    "id" bigserial PRIMARY KEY,
    "playerId" bigint NOT NULL,
    "matches" bigint NOT NULL,
    "wins" bigint NOT NULL,
    "totalPoints" bigint NOT NULL,
    "cluesFound" bigint NOT NULL,
    "bestTimeMs" bigint,
    "contributions" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "torch_stats_person" ON "torch_player_stats" USING btree ("playerId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "torch_security_event" (
    "id" bigserial PRIMARY KEY,
    "occurred" timestamp without time zone NOT NULL,
    "kind" text NOT NULL,
    "operation" text NOT NULL
);

-- Indexes
CREATE INDEX "torch_audit_time" ON "torch_security_event" USING btree ("occurred");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "torch_clue_contributor"
    ADD CONSTRAINT "torch_clue_contributor_fk_0"
    FOREIGN KEY("discoveryId")
    REFERENCES "torch_clue_discovery"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "torch_clue_contributor"
    ADD CONSTRAINT "torch_clue_contributor_fk_1"
    FOREIGN KEY("seatId")
    REFERENCES "torch_match_seat"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "torch_clue_discovery"
    ADD CONSTRAINT "torch_clue_discovery_fk_0"
    FOREIGN KEY("roundId")
    REFERENCES "torch_round"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "torch_player_session"
    ADD CONSTRAINT "torch_player_session_fk_0"
    FOREIGN KEY("seatId")
    REFERENCES "torch_match_seat"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "torch_player_stats"
    ADD CONSTRAINT "torch_player_stats_fk_0"
    FOREIGN KEY("playerId")
    REFERENCES "torch_player"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
ALTER TABLE torch_clue_discovery ADD CONSTRAINT discovery_valid CHECK
 (clue BETWEEN 0 AND 4 AND "elapsedMs" BETWEEN 1000 AND 90000);
ALTER TABLE torch_player_stats ADD CONSTRAINT stats_valid CHECK
 (matches>=wins AND wins>=0 AND "cluesFound" BETWEEN 0 AND matches*5
 AND "totalPoints"="cluesFound"*100 AND contributions BETWEEN 0 AND "cluesFound"
 AND ("bestTimeMs" IS NULL OR "bestTimeMs" BETWEEN 1000 AND 90000));
ALTER TABLE torch_player_session ADD CONSTRAINT session_valid CHECK
 ((closed IS NULL) = (reason='active') AND (closed IS NULL OR closed>=opened));
CREATE INDEX torch_round_expiry_id ON torch_round(deadline,id);
-- MIGRATION VERSION FOR torchtogether
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('torchtogether', '20261220143813215', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261220143813215', "timestamp" = now();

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
