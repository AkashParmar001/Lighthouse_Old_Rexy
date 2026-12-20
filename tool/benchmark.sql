-- psql -X -v ON_ERROR_STOP=1 -f tool/benchmark.sql on an isolated test DB.
-- Temporary tables copy production indexes without advancing live sequences.
BEGIN;
CREATE TEMP TABLE bench_round (LIKE torch_round INCLUDING INDEXES);
CREATE TEMP TABLE bench_seat (LIKE torch_match_seat INCLUDING INDEXES);
INSERT INTO bench_round(id,"roomId",code,"accessDigests",deadline,layout,"foundIds","durationMs")
 SELECT n,n,'ABCDEF','[]',now()-n*interval '1 minute','[]','[1,2]',90000
 FROM generate_series(1,20000) n;
INSERT INTO bench_seat(id,"roundId","playerId","ticketDigest")
 SELECT n,n,1+(n%40),lpad(n::text,64,'0') FROM generate_series(1,20000) n;
ANALYZE bench_round;
ANALYZE bench_seat;
EXPLAIN (ANALYZE,BUFFERS)
 SELECT r.id,r.deadline FROM bench_seat s JOIN bench_round r ON r.id=s."roundId"
 WHERE s."playerId"=5 AND s."roundId"<19000 AND r.deadline>now()-interval '30 days'
 AND r.deadline<=now() ORDER BY s."roundId" DESC LIMIT 20;
EXPLAIN (ANALYZE,BUFFERS)
 SELECT id FROM bench_round WHERE deadline<now()-interval '7 days'
 ORDER BY deadline,id LIMIT 500 FOR UPDATE SKIP LOCKED;
ROLLBACK;
