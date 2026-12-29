-- 05. CREATE ANALYTICAL VIEWS
-- Run after fact/dimension tables and the district relationship are ready.

-- 5.1 District-level maternal-health summary
CREATE OR REPLACE VIEW public.vw_maternal_health_summary AS
SELECT
    d.district,
    COUNT(*) AS total_records,
    COUNT(*) FILTER (
        WHERE LOWER(TRIM(f.referral_required)) IN ('yes', 'true', '1')
    ) AS referrals_required,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE LOWER(TRIM(f.referral_required)) IN ('yes', 'true', '1')
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS referral_required_pct,
    COUNT(*) FILTER (WHERE f.delivery_outcome = 'Live birth') AS live_births,
    COUNT(*) FILTER (WHERE f.delivery_outcome = 'Stillbirth') AS stillbirths,
    COUNT(*) FILTER (WHERE f.delivery_outcome = 'Other outcome') AS other_outcomes,
    COUNT(f.birth_weight_kg) AS records_with_birth_weight,
    COUNT(*) FILTER (
        WHERE f.delivery_outcome = 'Live birth'
          AND f.birth_weight_kg < 2.5
    ) AS low_birth_weight_records,
    ROUND(AVG(f.antenatal_care_visits), 2) AS average_antenatal_care_visits
FROM public.fct_maternal_health AS f
JOIN public.dim_district AS d
    ON f.district_id = d.district_id
GROUP BY d.district;

-- 5.2 Normalize selected maternal conditions into one row per mother-condition
-- "None reported" is not included as a medical condition.
CREATE OR REPLACE VIEW public.vw_maternal_conditions AS
SELECT f.record_id, f.district, 'Malaria' AS condition_name
FROM public.fct_maternal_health f
JOIN public.stg_kobo_maternal_data s ON f.record_id = s.record_id
WHERE TRIM(s.pre_existing_conditions_malaria) = '1'

UNION ALL

SELECT f.record_id, f.district, 'Anaemia'
FROM public.fct_maternal_health f
JOIN public.stg_kobo_maternal_data s ON f.record_id = s.record_id
WHERE TRIM(s.pre_existing_conditions_anaemia) = '1'

UNION ALL

SELECT f.record_id, f.district, 'Hypertension'
FROM public.fct_maternal_health f
JOIN public.stg_kobo_maternal_data s ON f.record_id = s.record_id
WHERE TRIM(s.pre_existing_conditions_hypertension) = '1'

UNION ALL

SELECT f.record_id, f.district, 'Diabetes'
FROM public.fct_maternal_health f
JOIN public.stg_kobo_maternal_data s ON f.record_id = s.record_id
WHERE TRIM(s.pre_existing_conditions_diabetes) = '1';

-- 5.3 Condition summary using all district records as denominator.
-- Note: district-condition pairs with zero affected records are not emitted.
CREATE OR REPLACE VIEW public.vw_maternal_condition_summary AS
WITH district_totals AS (
    SELECT district, COUNT(DISTINCT record_id) AS total_records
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
        100.0 * c.affected_records / NULLIF(t.total_records, 0),
        2
    ) AS affected_pct
FROM condition_counts c
JOIN district_totals t ON c.district = t.district;
