-- Report B: use the `played_at` key for a monthly range, and include two additional columns to enable an "Index Only Scan"
--                  (avoiding a lookup in the actual table); this replaces `idx_plays_played_at`.
CREATE INDEX IF NOT EXISTS idx_plays_played_at_cov
    ON plays (played_at) INCLUDE (user_id, play_duration_seconds);
-- Reports A and C: `user_id` first (for the equality condition), `played_at` second (for the range condition and sorting),
--                  and `track_id` in the `INCLUDE` clause; replaces `idx_plays_user_played_at`.
CREATE INDEX IF NOT EXISTS idx_plays_user_played_at_track
    ON plays (user_id, played_at) INCLUDE (track_id);
