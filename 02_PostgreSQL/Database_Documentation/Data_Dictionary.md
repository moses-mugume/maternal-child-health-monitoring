# Data Dictionary
## Maternal & Child Health Monitoring Pipeline

### 1. Purpose

This data dictionary describes the fields collected through KoboToolbox and stored in the PostgreSQL staging table.

**Source table:** `public.stg_kobo_maternal_data`

All staging columns are initially stored as TEXT to preserve the imported source values before transformation.

### 2. Submission Information

| Field | Data type | Description |
|---|---|---|
| start_time | TEXT | Time data collection started |
| end_time | TEXT | Time data collection ended |
| submission_date | TEXT | Submission date recorded in the Kobo export |
| record_id | TEXT | Maternal health record identifier |

### 3. Maternal Health Information

| Field | Data type | Description |
|---|---|---|
| district | TEXT | District where the reporting facility is located |
| health_facility | TEXT | Name of the reporting health facility |
| mothers_age_years | TEXT | Mother's age in years |
| antenatal_care_visits | TEXT | Number of antenatal care visits |
| delivery_outcome | TEXT | Recorded delivery outcome |
| birth_weight_kg | TEXT | Recorded birth weight in kilograms |

### 4. Maternal Conditions and Referral

| Field | Data type | Description |
|---|---|---|
| pre_existing_conditions | TEXT | Overall pre-existing conditions response |
| pre_existing_conditions_malaria | TEXT | Malaria selection flag |
| pre_existing_conditions_anaemia | TEXT | Anaemia selection flag |
| pre_existing_conditions_hypertension | TEXT | Hypertension selection flag |
| pre_existing_conditions_diabetes | TEXT | Diabetes selection flag |
| pre_existing_conditions_none_reported | TEXT | None reported selection flag |
| referral_required | TEXT | Indicates whether referral was required |
| data_quality_note | TEXT | Optional note about data quality or unusual circumstances |

### 5. KoboToolbox Metadata

| Field | Data type | Description |
|---|---|---|
| _id | TEXT | Kobo submission identifier |
| _uuid | TEXT | Submission UUID |
| _submission_time | TEXT | Submission timestamp |
| _validation_status | TEXT | Validation status metadata |
| _status | TEXT | Submission status metadata |
| _submitted_by | TEXT | Submitter metadata |
| __version__ | TEXT | Form version metadata |
| meta_root_uuid | TEXT | Root UUID metadata |
| _index | TEXT | Export index metadata |

### 6. Transformed Fact Table Fields

**Target table:** `public.fct_maternal_health`

| Field | Data type | Description |
|---|---|---|
| record_id | TEXT | Maternal health record identifier |
| district | TEXT | Reporting district |
| health_facility | TEXT | Reporting health facility |
| mothers_age_years | INTEGER | Mother's age in years |
| antenatal_care_visits | INTEGER | Number of antenatal care visits |
| delivery_outcome | TEXT | Delivery outcome |
| birth_weight_kg | NUMERIC | Birth weight in kilograms |
| referral_required | TEXT | Referral requirement |
| submission_uuid | TEXT | Kobo submission UUID |
| submission_time | TIMESTAMP | Submission timestamp |
| district_id | INTEGER | District dimension foreign key |

### 7. Data Transformation Notes

The staging table retains source values as text. Selected fields are converted into numeric or timestamp types when creating the cleaned fact table.

The transformation applies the following age and ANC filters:

- Mother's age: 10–55 years.
- ANC visits: 0–20.

Blank strings are converted to NULL for selected fields.

Records missing a record ID, district, health facility, valid age or valid ANC value are excluded from the fact table.

### 8. Data Interpretation Notes

- Birth weight is collected conditionally based on the delivery outcome in the KoboToolbox form.
- Multiple maternal conditions may be selected for one record.
- None reported is a response category, not a medical condition.
- Referral required does not indicate whether a referral was completed.
- Birth-weight values should be verified against original submissions and collection units before clinical interpretation.

### 9. Source and Target

**Source:** KoboToolbox maternal health form export.

**Staging table:** `public.stg_kobo_maternal_data`

**Cleaned fact table:** `public.fct_maternal_health`

**District dimension:** `public.dim_district`