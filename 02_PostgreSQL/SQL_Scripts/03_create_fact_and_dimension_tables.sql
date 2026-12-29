-- 03. CREATE CLEANED FACT TABLE AND DISTRICT DIMENSION
-- Run after staging data has been imported and profiled.

-- 3.1 Create the cleaned maternal-health fact table.
-- Blank strings are converted to NULL; selected fields are type-converted.
CREATE TABLE public.fct_maternal_health AS
WITH cleaned AS (
    SELECT
        NULLIF(TRIM(record_id), '') AS record_id,
        NULLIF(TRIM(district), '') AS district,
        NULLIF(TRIM(health_facility), '') AS health_facility,
        CASE
            WHEN TRIM(mothers_age_years) ~ '^[0-9]+$'
            THEN TRIM(mothers_age_years)::INTEGER
        END AS mothers_age_years,
        CASE
            WHEN TRIM(antenatal_care_visits) ~ '^[0-9]+$'
            THEN TRIM(antenatal_care_visits)::INTEGER
        END AS antenatal_care_visits,
        NULLIF(TRIM(delivery_outcome), '') AS delivery_outcome,
        CASE
            WHEN TRIM(birth_weight_kg) ~ '^[0-9]+([.][0-9]+)?$'
            THEN TRIM(birth_weight_kg)::NUMERIC
        END AS birth_weight_kg,
        NULLIF(TRIM(referral_required), '') AS referral_required,
        NULLIF(TRIM(_uuid), '') AS submission_uuid,
        CASE
            WHEN NULLIF(TRIM(_submission_time), '') IS NOT NULL
            THEN TRIM(_submission_time)::TIMESTAMP
        END AS submission_time
    FROM public.stg_kobo_maternal_data
)
SELECT *
FROM cleaned
WHERE record_id IS NOT NULL
  AND district IS NOT NULL
  AND health_facility IS NOT NULL
  AND mothers_age_years BETWEEN 10 AND 55
  AND antenatal_care_visits BETWEEN 0 AND 20;

-- 3.2 Inspect fact-table structure
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'fct_maternal_health'
ORDER BY ordinal_position;

-- 3.3 Check key fields after transformation
SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (WHERE record_id IS NULL) AS missing_record_ids,
    COUNT(*) FILTER (WHERE district IS NULL) AS missing_districts,
    COUNT(*) FILTER (WHERE health_facility IS NULL) AS missing_facilities,
    COUNT(*) FILTER (WHERE mothers_age_years IS NULL) AS missing_ages,
    COUNT(*) FILTER (WHERE antenatal_care_visits IS NULL) AS missing_anc_visits
FROM public.fct_maternal_health;

-- 3.4 Create district dimension
CREATE TABLE public.dim_district AS
SELECT DISTINCT district
FROM public.fct_maternal_health
WHERE district IS NOT NULL;

-- 3.5 Inspect district dimension before adding its key
SELECT *
FROM public.dim_district
ORDER BY district;
