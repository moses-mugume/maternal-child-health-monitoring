-- 02. STAGING DATA PROFILING AND QUALITY CHECKS
-- Run after importing the Kobo CSV into public.stg_kobo_maternal_data.

-- 2.1 Confirm row count
SELECT COUNT(*) AS total_rows
FROM public.stg_kobo_maternal_data;

-- 2.2 Preview imported records
SELECT *
FROM public.stg_kobo_maternal_data
LIMIT 10;

-- 2.3 Inspect staging-table structure
SELECT ordinal_position, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'stg_kobo_maternal_data'
ORDER BY ordinal_position;

-- 2.4 Check record IDs and submission UUIDs
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT record_id) AS unique_record_ids,
    COUNT(*) FILTER (WHERE record_id IS NULL OR TRIM(record_id) = '') AS missing_record_ids,
    COUNT(DISTINCT _uuid) AS unique_submission_uuids,
    COUNT(*) FILTER (WHERE _uuid IS NULL OR TRIM(_uuid) = '') AS missing_submission_uuids
FROM public.stg_kobo_maternal_data;

-- 2.5 Find duplicate submission UUIDs
SELECT _uuid, COUNT(*) AS occurrences
FROM public.stg_kobo_maternal_data
WHERE _uuid IS NOT NULL AND TRIM(_uuid) <> ''
GROUP BY _uuid
HAVING COUNT(*) > 1;

-- 2.6 Find duplicate record IDs
SELECT record_id, COUNT(*) AS occurrences
FROM public.stg_kobo_maternal_data
GROUP BY record_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;

-- 2.7 Check non-numeric maternal ages
SELECT record_id, mothers_age_years
FROM public.stg_kobo_maternal_data
WHERE NULLIF(TRIM(mothers_age_years), '') IS NOT NULL
  AND TRIM(mothers_age_years) !~ '^[0-9]+$';

-- 2.8 Check ages outside the project's selected range
SELECT record_id, mothers_age_years
FROM public.stg_kobo_maternal_data
WHERE TRIM(mothers_age_years) ~ '^[0-9]+$'
  AND (
      TRIM(mothers_age_years)::INTEGER < 10
      OR TRIM(mothers_age_years)::INTEGER > 55
  );

-- 2.9 Inspect numeric birth weights outside the broad validation bounds
SELECT record_id, delivery_outcome, birth_weight_kg
FROM public.stg_kobo_maternal_data
WHERE TRIM(birth_weight_kg) ~ '^[0-9]+([.][0-9]+)?$'
  AND (
      TRIM(birth_weight_kg)::NUMERIC < 0.3
      OR TRIM(birth_weight_kg)::NUMERIC > 6.5
  );

-- 2.10 Distribution of records by district
SELECT district, COUNT(*) AS record_count
FROM public.stg_kobo_maternal_data
GROUP BY district
ORDER BY record_count DESC;

-- 2.11 Distribution by delivery outcome
SELECT delivery_outcome, COUNT(*) AS record_count
FROM public.stg_kobo_maternal_data
GROUP BY delivery_outcome
ORDER BY record_count DESC;

-- 2.12 Distribution by referral response
SELECT referral_required, COUNT(*) AS record_count
FROM public.stg_kobo_maternal_data
GROUP BY referral_required
ORDER BY record_count DESC;

-- 2.13 Inspect condition flags
SELECT
    pre_existing_conditions,
    pre_existing_conditions_malaria,
    pre_existing_conditions_anaemia,
    pre_existing_conditions_hypertension,
    pre_existing_conditions_diabetes,
    pre_existing_conditions_none_reported
FROM public.stg_kobo_maternal_data
LIMIT 15;

-- 2.14 Preview selected maternal-health fields
SELECT
    record_id, start_time, end_time, submission_date, district,
    health_facility, mothers_age_years, antenatal_care_visits,
    delivery_outcome, birth_weight_kg
FROM public.stg_kobo_maternal_data
LIMIT 10;
