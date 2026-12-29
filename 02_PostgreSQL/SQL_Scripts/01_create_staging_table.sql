-- 01. CREATE RAW KOBO STAGING TABLE
-- Purpose: preserve the Kobo export in its raw form before transformation.

CREATE TABLE public.stg_kobo_maternal_data (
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
