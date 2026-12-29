


CREATE TABLE stg_kobo_maternal_data (
    start_time TEXT,
    end_time TEXT,
    submission_date TEXT,
    record_id TEXT,
    district TEXT,
    health_facility TEXT,
    mothers_age_years TEXT,
    antenatal_care_visits TEXT,
    delivery_outcome TEXT,
    birth_weight_kg TEXT,
    pre_existing_conditions TEXT,
    pre_existing_conditions_malaria TEXT,
    pre_existing_conditions_anaemia TEXT,
    pre_existing_conditions_hypertension TEXT,
    pre_existing_conditions_diabetes TEXT,
    pre_existing_conditions_none_reported TEXT,
    referral_required TEXT,
    data_quality_note TEXT,
    _id TEXT,
    _uuid TEXT,
    _submission_time TEXT,
    _validation_status TEXT,
    _status TEXT,
    _submitted_by TEXT,
    __version__ TEXT,
    meta_root_uuid TEXT,
    _index TEXT
);

SELECT COUNT(*) AS total_rows
FROM public.stg_kobo_maternal_data;

SELECT *
FROM public.stg_kobo_maternal_data
LIMIT 10;

SELECT
    ordinal_position,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'stg_kobo_maternal_data'
ORDER BY ordinal_position;


SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT record_id) AS unique_record_ids,
    COUNT(*) FILTER (
        WHERE record_id IS NULL OR TRIM(record_id) = ''
    ) AS missing_record_ids,
    COUNT(DISTINCT _uuid) AS unique_submission_uuids,
    COUNT(*) FILTER (
        WHERE _uuid IS NULL OR TRIM(_uuid) = ''
    ) AS missing_submission_uuids
FROM public.stg_kobo_maternal_data;


SELECT
    _uuid,
    COUNT(*) AS occurrences
FROM public.stg_kobo_maternal_data
WHERE _uuid IS NOT NULL
  AND TRIM(_uuid) <> ''
GROUP BY _uuid
HAVING COUNT(*) > 1;


SELECT
    record_id,
    COUNT(*) AS occurrences
FROM public.stg_kobo_maternal_data
GROUP BY record_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;


SELECT
    _uuid,
    COUNT(*) AS occurrences
FROM public.stg_kobo_maternal_data
WHERE _uuid IS NOT NULL
  AND TRIM(_uuid) <> ''
GROUP BY _uuid
HAVING COUNT(*) > 1;


SELECT
    record_id,
    mothers_age_years
FROM public.stg_kobo_maternal_data
WHERE NULLIF(TRIM(mothers_age_years), '') IS NOT NULL
  AND TRIM(mothers_age_years) !~ '^[0-9]+$';


SELECT
    record_id,
    mothers_age_years
FROM public.stg_kobo_maternal_data
WHERE TRIM(mothers_age_years) ~ '^[0-9]+$'
  AND (
      TRIM(mothers_age_years)::INTEGER < 10
      OR TRIM(mothers_age_years)::INTEGER > 55
  );


SELECT
    record_id,
    delivery_outcome,
    birth_weight_kg
FROM public.stg_kobo_maternal_data
WHERE TRIM(birth_weight_kg)
      ~ '^[0-9]+([.][0-9]+)?$'
  AND (
      TRIM(birth_weight_kg)::NUMERIC < 0.3
      OR TRIM(birth_weight_kg)::NUMERIC > 6.5
  );

SELECT
    district,
    COUNT(*) AS record_count
FROM public.stg_kobo_maternal_data
GROUP BY district
ORDER BY record_count DESC;

SELECT
    delivery_outcome,
    COUNT(*) AS record_count
FROM public.stg_kobo_maternal_data
GROUP BY delivery_outcome
ORDER BY record_count DESC;

SELECT
    referral_required,
    COUNT(*) AS record_count
FROM public.stg_kobo_maternal_data
GROUP BY referral_required
ORDER BY record_count DESC;

SELECT
    pre_existing_conditions,
    pre_existing_conditions_malaria,
    pre_existing_conditions_anaemia,
    pre_existing_conditions_hypertension,
    pre_existing_conditions_diabetes,
    pre_existing_conditions_none_reported
FROM public.stg_kobo_maternal_data
LIMIT 15;

SELECT
    record_id,
    "start_time",
    "end_time",
    submission_date,
    district,
    health_facility,
    mothers_age_years,
    antenatal_care_visits,
    delivery_outcome,
    birth_weight_kg
FROM public.stg_kobo_maternal_data
LIMIT 10;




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
            WHEN TRIM(birth_weight_kg)
                 ~ '^[0-9]+([.][0-9]+)?$'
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
  AND antenatal_care_visits BETWEEN 0 AND 20


SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'fct_maternal_health'
ORDER BY ordinal_position;

SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (
        WHERE record_id IS NULL
    ) AS missing_record_ids,
    COUNT(*) FILTER (
        WHERE district IS NULL
    ) AS missing_districts,
    COUNT(*) FILTER (
        WHERE health_facility IS NULL
    ) AS missing_facilities,
    COUNT(*) FILTER (
        WHERE mothers_age_years IS NULL
    ) AS missing_ages,
    COUNT(*) FILTER (
        WHERE antenatal_care_visits IS NULL
    ) AS missing_anc_visits
FROM public.fct_maternal_health;


CREATE TABLE public.dim_district AS
SELECT DISTINCT
    district
FROM public.fct_maternal_health
WHERE district IS NOT NULL;


SELECT *
FROM public.dim_district
ORDER BY district;

ALTER TABLE public.dim_district
ADD COLUMN district_id INTEGER GENERATED ALWAYS AS IDENTITY;

ALTER TABLE public.dim_district
ADD CONSTRAINT dim_district_pk
PRIMARY KEY (district_id);

ALTER TABLE public.dim_district
ADD CONSTRAINT dim_district_name_unique
UNIQUE (district);

SELECT district_id, district
FROM public.dim_district
ORDER BY district_id;

ALTER TABLE public.fct_maternal_health
ADD COLUMN district_id INTEGER;

UPDATE public.fct_maternal_health AS f
SET district_id = d.district_id
FROM public.dim_district AS d
WHERE TRIM(f.district) = TRIM(d.district);

SELECT
    f.district,
    f.district_id,
    COUNT(*) AS maternal_health_records
FROM public.fct_maternal_health AS f
GROUP BY f.district, f.district_id
ORDER BY f.district;

SELECT COUNT(*) AS records_without_district_id
FROM public.fct_maternal_health
WHERE district_id IS NULL;

ALTER TABLE public.fct_maternal_health
ADD CONSTRAINT fk_maternal_health_district
FOREIGN KEY (district_id)
REFERENCES public.dim_district (district_id);

SELECT
    COUNT(*) AS total_records,
    COUNT(district_id) AS records_with_district_id,
    COUNT(*) FILTER (
        WHERE district_id IS NULL
    ) AS records_without_district_id
FROM public.fct_maternal_health;



SELECT
    conname AS constraint_name
FROM pg_constraint
WHERE conrelid = 'public.fct_maternal_health'::regclass
  AND contype = 'f';


SELECT
    d.district,
    COUNT(*) AS total_records,
    ROUND(AVG(f.antenatal_care_visits), 2)
        AS average_antenatal_visits
FROM public.fct_maternal_health AS f
JOIN public.dim_district AS d
    ON f.district_id = d.district_id
GROUP BY d.district
ORDER BY total_records DESC;

SELECT
    d.district,
    COUNT(*) AS total_records,
    COUNT(*) FILTER (
        WHERE LOWER(TRIM(f.referral_required))
            IN ('yes', 'true', '1')
    ) AS referrals_required,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE LOWER(TRIM(f.referral_required))
                IN ('yes', 'true', '1')
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS referral_required_pct
FROM public.fct_maternal_health AS f
JOIN public.dim_district AS d
    ON f.district_id = d.district_id
GROUP BY d.district
ORDER BY referral_required_pct DESC;


SELECT
    d.district,
    COUNT(*) AS total_records,
    COUNT(f.birth_weight_kg) AS records_with_birth_weight,
    COUNT(*) FILTER (
        WHERE f.birth_weight_kg < 2.5
    ) AS low_birth_weight_records,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.birth_weight_kg < 2.5
        ) / NULLIF(COUNT(f.birth_weight_kg), 0),
        2
    ) AS low_birth_weight_pct
FROM public.fct_maternal_health AS f
JOIN public.dim_district AS d
    ON f.district_id = d.district_id
GROUP BY d.district
ORDER BY low_birth_weight_pct DESC NULLS LAST;


SELECT
    district,
    MIN(birth_weight_kg) AS minimum_weight_kg,
    ROUND(AVG(birth_weight_kg), 2) AS average_weight_kg,
    MAX(birth_weight_kg) AS maximum_weight_kg,
    COUNT(*) FILTER (
        WHERE birth_weight_kg IS NULL
    ) AS missing_weights,
    COUNT(*) FILTER (
        WHERE birth_weight_kg < 2.5
    ) AS low_birth_weights
FROM public.fct_maternal_health
GROUP BY district
ORDER BY district;

SELECT
    record_id,
    district,
    health_facility,
    delivery_outcome,
    birth_weight_kg
FROM public.fct_maternal_health
ORDER BY birth_weight_kg DESC NULLS LAST;


SELECT
    delivery_outcome,
    COUNT(*) AS total_records,
    COUNT(birth_weight_kg) AS records_with_weight,
    COUNT(*) FILTER (
        WHERE birth_weight_kg IS NULL
    ) AS records_without_weight,
    COUNT(*) FILTER (
        WHERE birth_weight_kg < 2.5
    ) AS low_birth_weight_records
FROM public.fct_maternal_health
GROUP BY delivery_outcome
ORDER BY total_records DESC;



CREATE OR REPLACE VIEW public.vw_maternal_health_summary AS
SELECT
    d.district,
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE LOWER(TRIM(f.referral_required))
            IN ('yes', 'true', '1')
    ) AS referrals_required,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE LOWER(TRIM(f.referral_required))
                IN ('yes', 'true', '1')
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS referral_required_pct,

    COUNT(*) FILTER (
        WHERE f.delivery_outcome = 'Live birth'
    ) AS live_births,

    COUNT(*) FILTER (
        WHERE f.delivery_outcome = 'Stillbirth'
    ) AS stillbirths,

    COUNT(*) FILTER (
        WHERE f.delivery_outcome = 'Other outcome'
    ) AS other_outcomes,

    COUNT(f.birth_weight_kg) AS records_with_birth_weight,

    COUNT(*) FILTER (
        WHERE f.delivery_outcome = 'Live birth'
          AND f.birth_weight_kg < 2.5
    ) AS low_birth_weight_records,

    ROUND(
        AVG(f.antenatal_care_visits),
        2
    ) AS average_antenatal_care_visits

FROM public.fct_maternal_health AS f
JOIN public.dim_district AS d
    ON f.district_id = d.district_id
GROUP BY d.district;


SELECT *
FROM public.vw_maternal_health_summary
ORDER BY district;

SELECT
    record_id,
    district,
    pre_existing_conditions,
    pre_existing_conditions_malaria,
    pre_existing_conditions_anaemia,
    pre_existing_conditions_hypertension,
    pre_existing_conditions_diabetes,
    pre_existing_conditions_none_reported
FROM public.stg_kobo_maternal_data
LIMIT 15;

SELECT
    'Malaria' AS condition_name,
    pre_existing_conditions_malaria AS response,
    COUNT(*) AS records
FROM public.stg_kobo_maternal_data
GROUP BY pre_existing_conditions_malaria

UNION ALL

SELECT
    'Anaemia',
    pre_existing_conditions_anaemia,
    COUNT(*)
FROM public.stg_kobo_maternal_data
GROUP BY pre_existing_conditions_anaemia

UNION ALL

SELECT
    'Hypertension',
    pre_existing_conditions_hypertension,
    COUNT(*)
FROM public.stg_kobo_maternal_data
GROUP BY pre_existing_conditions_hypertension

UNION ALL

SELECT
    'Diabetes',
    pre_existing_conditions_diabetes,
    COUNT(*)
FROM public.stg_kobo_maternal_data
GROUP BY pre_existing_conditions_diabetes

UNION ALL

SELECT
    'None reported',
    pre_existing_conditions_none_reported,
    COUNT(*)
FROM public.stg_kobo_maternal_data
GROUP BY pre_existing_conditions_none_reported

ORDER BY condition_name, response;

CREATE OR REPLACE VIEW public.vw_maternal_conditions AS

SELECT f.record_id, f.district, 'Malaria' AS condition_name
FROM public.fct_maternal_health f
JOIN public.stg_kobo_maternal_data s
    ON f.record_id = s.record_id
WHERE TRIM(s.pre_existing_conditions_malaria) = '1'

UNION ALL

SELECT f.record_id, f.district, 'Anaemia'
FROM public.fct_maternal_health f
JOIN public.stg_kobo_maternal_data s
    ON f.record_id = s.record_id
WHERE TRIM(s.pre_existing_conditions_anaemia) = '1'

UNION ALL

SELECT f.record_id, f.district, 'Hypertension'
FROM public.fct_maternal_health f
JOIN public.stg_kobo_maternal_data s
    ON f.record_id = s.record_id
WHERE TRIM(s.pre_existing_conditions_hypertension) = '1'

UNION ALL

SELECT f.record_id, f.district, 'Diabetes'
FROM public.fct_maternal_health f
JOIN public.stg_kobo_maternal_data s
    ON f.record_id = s.record_id
WHERE TRIM(s.pre_existing_conditions_diabetes) = '1';

SELECT
    condition_name,
    COUNT(*) AS condition_records,
    COUNT(DISTINCT record_id) AS unique_mothers
FROM public.vw_maternal_conditions
GROUP BY condition_name
ORDER BY condition_records DESC;


SELECT
    district,
    condition_name,
    COUNT(DISTINCT record_id) AS affected_records
FROM public.vw_maternal_conditions
GROUP BY district, condition_name
ORDER BY district, affected_records DESC;


CREATE OR REPLACE VIEW public.vw_maternal_condition_summary AS
SELECT
    d.district,
    c.condition_name,
    COUNT(DISTINCT c.record_id) AS affected_records,
    COUNT(DISTINCT f.record_id) AS total_records,
    ROUND(
        100.0 * COUNT(DISTINCT c.record_id)
        / NULLIF(COUNT(DISTINCT f.record_id), 0),
        2
    ) AS affected_pct
FROM public.fct_maternal_health f
JOIN public.dim_district d
    ON f.district_id = d.district_id
JOIN public.vw_maternal_conditions c
    ON f.record_id = c.record_id
GROUP BY d.district, c.condition_name;


SELECT *
FROM public.vw_maternal_condition_summary
ORDER BY district, affected_pct DESC;


CREATE OR REPLACE VIEW public.vw_maternal_condition_summary AS
WITH district_totals AS (
    SELECT
        district,
        COUNT(DISTINCT record_id) AS total_records
    FROM public.fct_maternal_health
    GROUP BY district
),
condition_counts AS (
    SELECT
        district,
        condition_name,
        COUNT(DISTINCT record_id) AS affected_records
    FROM public.vw_maternal_conditions
    GROUP BY district, condition_name
)
SELECT
    c.district,
    c.condition_name,
    c.affected_records,
    t.total_records,
    ROUND(
        100.0 * c.affected_records
        / NULLIF(t.total_records, 0),
        2
    ) AS affected_pct
FROM condition_counts c
JOIN district_totals t
    ON c.district = t.district;



SELECT *
FROM public.vw_maternal_condition_summary
ORDER BY district, affected_pct DESC;