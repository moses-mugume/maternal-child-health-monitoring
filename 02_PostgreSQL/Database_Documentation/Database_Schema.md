# Maternal & Child Health Monitoring Pipeline
## Database Schema Documentation

### 1. Overview

The PostgreSQL database stores and transforms maternal and child health monitoring data collected through KoboToolbox.

The database follows a simple analytical structure consisting of a staging table, a cleaned fact table, a district dimension and analytical views.

### 2. Staging Table

**Table:** `public.stg_kobo_maternal_data`

Stores the original KoboToolbox submissions before transformation. The staging layer retains the collected source fields for data profiling and subsequent cleaning.

### 3. Fact Table

**Table:** `public.fct_maternal_health`

Contains cleaned maternal health records derived from the staging table.

| Column | Data type | Description |
|---|---|---|
| record_id | Text | Record identifier |
| district | Text | Reporting district |
| health_facility | Text | Reporting health facility |
| mothers_age_years | Integer | Mother's age in years |
| antenatal_care_visits | Integer | Number of ANC visits |
| delivery_outcome | Text | Delivery outcome |
| birth_weight_kg | Numeric | Birth weight in kilograms |
| referral_required | Text | Whether referral was required |
| submission_uuid | Text | KoboToolbox submission UUID |
| submission_time | Timestamp | Submission timestamp |

### 4. District Dimension

**Table:** `public.dim_district`

Stores unique district names represented in the cleaned fact table. A district identifier is added during the subsequent relationship-building stage.

### 5. Data Transformation

The fact table is created from the staging table using SQL transformations that:

- Convert blank strings to NULL.
- Convert age and ANC visit values to integers.
- Convert birth weight to a numeric value.
- Convert submission timestamps to timestamp values.
- Exclude records that fail the specified record ID, district, facility, age and ANC criteria.

### 6. Data Model

The district dimension is used to provide district-level context for analysing maternal health records. The relationship between the fact and dimension tables is documented separately in `Table_Relationships.md`.

### 7. Important Data Considerations

Birth weight is conditionally collected based on delivery outcome in the KoboToolbox form. Therefore, records without a birth weight should be interpreted in the context of the form's skip logic.

Recorded birth-weight values should also be checked against the original submissions and collection units before clinical interpretation.