-- Report C: "Your Recent Listening"
-- Problem: Index Scan Backward using idx_plays_user_played_at. This is not an Index Only Scan: for each of the 50 rows,
--          the database accesses the table to retrieve the `track_id`, which is not present in the index. That’s 93 buffers for 50 rows.
-- Fix: The index from Report A has been extended via an INCLUDE (track_id) clause, so all three required columns are now included in the index.
--          The old index has been removed because it contained the same key columns (i.e., it was redundant/overlapping).

CREATE INDEX IF NOT EXISTS idx_plays_user_played_at_track
    ON plays (user_id, played_at) INCLUDE (track_id);
DROP INDEX IF EXISTS idx_plays_user_played_at;
VACUUM ANALYZE plays;

-- Fixed query:
SELECT p.played_at, s.title
FROM   plays p
JOIN   songs s ON s.song_id = p.track_id
WHERE  p.user_id = 1
ORDER  BY p.played_at DESC
LIMIT  50;
