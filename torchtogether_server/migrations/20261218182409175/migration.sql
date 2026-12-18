BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "torch_room" (
    "id" bigserial PRIMARY KEY,
    "code" text NOT NULL,
    "hostDigest" text NOT NULL,
    "members" text NOT NULL,
    "started" boolean NOT NULL,
    "expiresAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "torch_room_code" ON "torch_room" USING btree ("code");
CREATE INDEX "torch_room_expiry" ON "torch_room" USING btree ("expiresAt");


--
-- MIGRATION VERSION FOR torchtogether
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('torchtogether', '20261218182409175', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261218182409175', "timestamp" = now();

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
