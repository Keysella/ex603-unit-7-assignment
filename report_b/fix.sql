-- Report B: "Top Listeners This Month"
-- Problem: The WHERE wraps played_at in DATE(), so it compares DATE(played_at). There is no such value in the index, so
--          the database evaluates the function for each of the 3 million rows (Seq Scan). The planner expected 6.5 times
--          fewer rows than what actually resulted (6,250 versus 40,977 per thread),because it is unable to estimate the function.
--          After the rewrite, the index started working, but `Heap Blocks: exact=21906` - essentially the entire table
--          - because the rows from December are scattered across all the pages. There was almost no improvement in speed (~159 ms).
-- Fix: Changed WHERE clause to open the played_at to include both date and time in between 2025-12-01 and 2026-01-01.
--          Added covering index with an INCLUDE clause, to prevent the database from having to access the table (Index Only Scan).
--          Removed idx_plays_played_at, because it overlaps with the new one.
--

CREATE INDEX IF NOT EXISTS idx_plays_played_at_cov
    ON plays (played_at) INCLUDE (user_id, play_duration_seconds);
DROP INDEX IF EXISTS idx_plays_played_at;
VACUUM ANALYZE plays;

-- Fixed query:
SELECT a.account_id, a.name,
       ROUND(SUM(p.play_duration_seconds) / 60.0, 1) AS minutes
FROM accounts a
JOIN plays p ON p.user_id = a.account_id
WHERE p.played_at >= '2025-12-01' AND p.played_at < '2026-01-01'
GROUP BY a.account_id, a.name
ORDER BY minutes DESC NULLS LAST, a.account_id ASC
LIMIT 20;