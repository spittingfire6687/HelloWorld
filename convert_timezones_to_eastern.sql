-- ============================================================
-- Preview: Show converted START_MOMENT and STOP_MOMENT values
-- Run this first to verify before applying the UPDATE
-- ============================================================
SELECT
    EMP_ID,
    TIME_ZONE,
    START_MOMENT AS original_start,
    STOP_MOMENT  AS original_stop,

    -- Convert START_MOMENT to Eastern
    CAST(
        CASE TIME_ZONE
            WHEN '(UTC-05:00) Eastern Time (US & Canada)'  THEN START_MOMENT AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-08:00) Pacific Time (US & Canada)'  THEN START_MOMENT AT TIME ZONE 'Pacific Standard Time'   AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-04:00) Atlantic Time (Canada)'      THEN START_MOMENT AT TIME ZONE 'Atlantic Standard Time'  AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-06:00) Central Time (US & Canada)'  THEN START_MOMENT AT TIME ZONE 'Central Standard Time'   AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-07:00) Mountain Time (US & Canada)' THEN START_MOMENT AT TIME ZONE 'Mountain Standard Time'  AT TIME ZONE 'Eastern Standard Time'
            ELSE START_MOMENT AT TIME ZONE 'Eastern Standard Time'  -- default: treat unknown as Eastern
        END
    AS datetime2) AS start_moment_eastern,

    -- Convert STOP_MOMENT to Eastern
    CAST(
        CASE TIME_ZONE
            WHEN '(UTC-05:00) Eastern Time (US & Canada)'  THEN STOP_MOMENT AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-08:00) Pacific Time (US & Canada)'  THEN STOP_MOMENT AT TIME ZONE 'Pacific Standard Time'   AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-04:00) Atlantic Time (Canada)'      THEN STOP_MOMENT AT TIME ZONE 'Atlantic Standard Time'  AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-06:00) Central Time (US & Canada)'  THEN STOP_MOMENT AT TIME ZONE 'Central Standard Time'   AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-07:00) Mountain Time (US & Canada)' THEN STOP_MOMENT AT TIME ZONE 'Mountain Standard Time'  AT TIME ZONE 'Eastern Standard Time'
            ELSE STOP_MOMENT AT TIME ZONE 'Eastern Standard Time'   -- default: treat unknown as Eastern
        END
    AS datetime2) AS stop_moment_eastern

FROM [SP100_ALL CONSUMER_IN_EST_DATA]
WHERE TIME_ZONE <> '(UTC-05:00) Eastern Time (US & Canada)'  -- only show non-Eastern rows in preview
ORDER BY TIME_ZONE, EMP_ID;


-- ============================================================
-- UPDATE: Apply the conversion in-place
-- Uncomment and run AFTER verifying the preview above
-- ============================================================
/*
UPDATE [SP100_ALL CONSUMER_IN_EST_DATA]
SET
    START_MOMENT = CAST(
        CASE TIME_ZONE
            WHEN '(UTC-05:00) Eastern Time (US & Canada)'  THEN START_MOMENT AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-08:00) Pacific Time (US & Canada)'  THEN START_MOMENT AT TIME ZONE 'Pacific Standard Time'   AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-04:00) Atlantic Time (Canada)'      THEN START_MOMENT AT TIME ZONE 'Atlantic Standard Time'  AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-06:00) Central Time (US & Canada)'  THEN START_MOMENT AT TIME ZONE 'Central Standard Time'   AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-07:00) Mountain Time (US & Canada)' THEN START_MOMENT AT TIME ZONE 'Mountain Standard Time'  AT TIME ZONE 'Eastern Standard Time'
            ELSE START_MOMENT AT TIME ZONE 'Eastern Standard Time'
        END
    AS datetime2),

    STOP_MOMENT = CAST(
        CASE TIME_ZONE
            WHEN '(UTC-05:00) Eastern Time (US & Canada)'  THEN STOP_MOMENT AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-08:00) Pacific Time (US & Canada)'  THEN STOP_MOMENT AT TIME ZONE 'Pacific Standard Time'   AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-04:00) Atlantic Time (Canada)'      THEN STOP_MOMENT AT TIME ZONE 'Atlantic Standard Time'  AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-06:00) Central Time (US & Canada)'  THEN STOP_MOMENT AT TIME ZONE 'Central Standard Time'   AT TIME ZONE 'Eastern Standard Time'
            WHEN '(UTC-07:00) Mountain Time (US & Canada)' THEN STOP_MOMENT AT TIME ZONE 'Mountain Standard Time'  AT TIME ZONE 'Eastern Standard Time'
            ELSE STOP_MOMENT AT TIME ZONE 'Eastern Standard Time'
        END
    AS datetime2),

    TIME_ZONE = '(UTC-05:00) Eastern Time (US & Canada)'

WHERE TIME_ZONE <> '(UTC-05:00) Eastern Time (US & Canada)';
*/
