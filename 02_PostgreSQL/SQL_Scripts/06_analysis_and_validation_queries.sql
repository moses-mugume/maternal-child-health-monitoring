-- 06. ANALYSIS AND POST-MODELLING VALIDATION QUERIES
-- Run after the fact table, district dimension, and views have been created.

-- 6.1 Total records and average ANC visits by district
SELECT
    d.district,
    COUNT(*) AS total_records,
    ROUND(AVG(f.antenatal_care_visits), 2) AS average_antenatal_visits
FROM public.fct_maternal_health AS f
JOIN public.dim_district AS d ON f.district_id = d.district_id
GROUP BY d.district
ORDER BY total_records DESC;

-- 6.2 Referral counts and rates by district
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
    ) AS referral_required_pct
FROM public.fct_maternal_health AS f
JOIN public.dim_district AS d ON f.district_id = d.district_id
GROUP BY d.district
ORDER BY referral_required_pct DESC;

-- 6.3 Low birth-weight counts and rates among records with a recorded weight
SELECT
    d.district,
    COUNT(*) AS total_records,
    COUNT(f.birth_weight_kg) AS records_with_birth_weight,
    COUNT(*) FILTER (WHERE f.birth_weight_kg < 2.5) AS low_birth_weight_records,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE f.birth_weight_kg < 2.5)
        / NULLIF(COUNT(f.birth_weight_kg), 0),
        2
    ) AS low_birth_weight_pct
FROM public.fct_maternal_health AS f
JOIN public.dim_district AS d ON f.district_id = d.district_id
GROUP BY d.district
ORDER BY low_birth_weight_pct DESC NULLS LAST;

-- 6.4 Birth-weight range and recorded-weight counts by district
SELECT
    district,
    MIN(birth_weight_kg) AS minimum_weight_kg,
    ROUND(AVG(birth_weight_kg), 2) AS average_weight_kg,
    MAX(birth_weight_kg) AS maximum_weight_kg,
    COUNT(*) FILTER (WHERE birth_weight_kg IS NULL) AS missing_weights,
    COUNT(*) FILTER (WHERE birth_weight_kg < 2.5) AS low_birth_weights
FROM public.fct_maternal_health
GROUP BY district
ORDER BY district;

-- 6.5 Inspect individual birth-weight records
SELECT record_id, district, health_facility, delivery_outcome, birth_weight_kg
FROM public.fct_maternal_health
ORDER BY birth_weight_kg DESC NULLS LAST;

-- 6.6 Review birth-weight availability by delivery outcome.
-- Interpret blank weights in light of the Kobo form's skip logic.
SELECT
    delivery_outcome,
    COUNT(*) AS total_records,
    COUNT(birth_weight_kg) AS records_with_weight,
    COUNT(*) FILTER (WHERE birth_weight_kg IS NULL) AS records_without_weight,
    COUNT(*) FILTER (WHERE birth_weight_kg < 2.5) AS low_birth_weight_records
FROM public.fct_maternal_health
GROUP BY delivery_outcome
ORDER BY total_records DESC;

-- 6.7 Review the district summary view
SELECT *
FROM public.vw_maternal_health_summary
ORDER BY district;

-- 6.8 Inspect raw condition flags
SELECT
    record_id, district, pre_existing_conditions,
    pre_existing_conditions_malaria, pre_existing_conditions_anaemia,
    pre_existing_conditions_hypertension, pre_existing_conditions_diabetes,
    pre_existing_conditions_none_reported
FROM public.stg_kobo_maternal_data
LIMIT 15;

-- 6.9 Examine response values in each condition flag
SELECT 'Malaria' AS condition_name, pre_existing_conditions_malaria AS response,
       COUNT(*) AS records
FROM public.stg_kobo_maternal_data
GROUP BY pre_existing_conditions_malaria
UNION ALL
SELECT 'Anaemia', pre_existing_conditions_anaemia, COUNT(*)
FROM public.stg_kobo_maternal_data
GROUP BY pre_existing_conditions_anaemia
UNION ALL
SELECT 'Hypertension', pre_existing_conditions_hypertension, COUNT(*)
FROM public.stg_kobo_maternal_data
GROUP BY pre_existing_conditions_hypertension
UNION ALL
SELECT 'Diabetes', pre_existing_conditions_diabetes, COUNT(*)
FROM public.stg_kobo_maternal_data
GROUP BY pre_existing_conditions_diabetes
UNION ALL
SELECT 'None reported', pre_existing_conditions_none_reported, COUNT(*)
FROM public.stg_kobo_maternal_data
GROUP BY pre_existing_conditions_none_reported
ORDER BY condition_name, response;

-- 6.10 Count affected records by condition
SELECT
    condition_name,
    COUNT(*) AS condition_records,
    COUNT(DISTINCT record_id) AS unique_mothers
FROM public.vw_maternal_conditions
GROUP BY condition_name
ORDER BY condition_records DESC;

-- 6.11 Count affected records by district and condition
SELECT
    district,
    condition_name,
    COUNT(DISTINCT record_id) AS affected_records
FROM public.vw_maternal_conditions
GROUP BY district, condition_name
ORDER BY district, affected_records DESC;

-- 6.12 Review district-level condition percentages
SELECT *
FROM public.vw_maternal_condition_summary
ORDER BY district, affected_pct DESC;
