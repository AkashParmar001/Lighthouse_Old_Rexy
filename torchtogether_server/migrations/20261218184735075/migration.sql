BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "torch_round" (
    "id" bigserial PRIMARY KEY,
    "roomId" bigint NOT NULL,
    "code" text NOT NULL,
    "accessDigests" json NOT NULL,
    "deadline" timestamp without time zone NOT NULL,
    "layout" text NOT NULL,
    "foundIds" json NOT NULL,
    "durationMs" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "torch_round_room" ON "torch_round" USING btree ("roomId");
CREATE INDEX "torch_round_code" ON "torch_round" USING btree ("code");


--
-- MIGRATION VERSION FOR torchtogether
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('torchtogether', '20261218184735075', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261218184735075', "timestamp" = now();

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
