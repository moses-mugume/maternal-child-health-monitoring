# Database Table Relationships

## 1. Overview

The Maternal & Child Health Monitoring Pipeline uses a relational data model consisting of a maternal health fact table and a district dimension table.

## 2. Tables Involved

### District Dimension

**Table:** `public.dim_district`

| Column | Role |
|---|---|
| district_id | Primary key |
| district | Unique district name |

### Maternal Health Fact Table

**Table:** `public.fct_maternal_health`

| Column | Role |
|---|---|
| record_id | Maternal health record identifier |
| district_id | Foreign key referencing dim_district |
| health_facility | Reporting health facility |
| mothers_age_years | Mother's age |
| antenatal_care_visits | Number of ANC visits |
| delivery_outcome | Delivery outcome |
| birth_weight_kg | Birth weight |
| referral_required | Referral requirement |
| submission_uuid | KoboToolbox submission UUID |
| submission_time | Submission timestamp |

## 3. Relationship Definition

The relationship is established through:

`dim_district.district_id` → `fct_maternal_health.district_id`

This is a one-to-many relationship. A district can have multiple maternal health records, while each fact record references a district through its district ID.

## 4. Integrity Constraints

The database enforces:

- A primary key on `dim_district.district_id`.
- A unique constraint on `dim_district.district`.
- A foreign key on `fct_maternal_health.district_id`, referencing `dim_district.district_id`.

## 5. Relationship Validation

SQL validation checks are performed to confirm that district IDs are populated in the fact table and that the foreign-key constraint exists.

## 6. Analytical Purpose

The relationship enables maternal health indicators to be analysed by district, including:

- Number of maternal health records.
- Average antenatal care visits.
- Referral requirements.
- Delivery outcomes.
- Maternal health conditions.