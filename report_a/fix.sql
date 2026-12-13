-- Report A: "Your Top Songs This Year"
-- Problem: index idx_plays_played_at was not being used. Parallel Seq Scan on plays read 3 million rows and
--          threw away 2.99 million to keep ~10000 plays of user 1 in 2025.
-- Fix: added a composite index (user_id, played_at). user_id comes first because it is compared with =, and
--          played_at second because it is a range, so, the index went straight to user 1 and reads only the 2025 part.
--          Bitmap Index Scan on idx_plays_user_played_at with no rows removed by filter.

CREATE INDEX IF NOT EXISTS idx_plays_user_played_at ON plays (user_id, played_at);
ANALYZE plays;

SELECT s.song_id, s.title, COUNT(*) AS play_count
FROM   plays p
JOIN   songs s ON s.song_id = p.track_id
WHERE  p.user_id = 1
  AND  p.played_at >= '2025-01-01'
  AND  p.played_at <  '2026-01-01'
GROUP  BY s.song_id, s.title
ORDER  BY play_count DESC, s.song_id ASC
LIMIT  20;