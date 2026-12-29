# Data Quality Assessment and Limitations
## Maternal & Child Health Monitoring Pipeline

### 1. Purpose

This document describes the data profiling and validation activities performed during the maternal health monitoring project, the observations from the collected dataset and the limitations that should be considered when interpreting the results.

### 2. Dataset Overview

The project dataset contains 66 maternal health records from four districts:

| District | Records |
|---|---:|
| Wakiso | 19 |
| Gulu | 19 |
| Arua | 17 |
| Kampala | 11 |
| **Total** | **66** |

The records were collected using KoboToolbox and imported into PostgreSQL through a CSV export.

### 3. Data Profiling Activities

The SQL profiling process includes checks for:

- Total imported records.
- Missing record identifiers and submission UUIDs.
- Duplicate record identifiers and submission UUIDs.
- Non-numeric maternal age values.
- Maternal ages outside the selected range of 10–55 years.
- Birth-weight values outside the broad validation bounds of 0.3–6.5 kg.
- Distribution of records by district.
- Distribution of records by delivery outcome.
- Referral response values.
- Maternal condition response flags.

These checks are implemented in `02_staging_data_profiling.sql`.

The existence of a validation query does not, by itself, establish that the check passed. Individual query results should be retained as evidence when reporting validation outcomes.

### 4. Data Transformation Rules

The cleaned fact table applies the following rules:

- Blank strings are converted to NULL for selected fields.
- Maternal age is converted to INTEGER.
- ANC visits are converted to INTEGER.
- Birth weight is converted to NUMERIC where the value matches the specified numeric pattern.
- Submission time is converted to TIMESTAMP.
- Records without a record ID, district, health facility, valid age or valid ANC count are excluded from the fact table.
- Age values are restricted to 10–55 years.
- ANC values are restricted to 0–20.

These are the transformation rules implemented in the SQL script. They should not be confused with proof that every source record passed every quality check.

### 5. Observations from the Dataset

#### 5.1 Referral Requirements

A total of 26 out of 66 records were marked as requiring referral.

| District | Total records | Referrals required | Rate |
|---|---:|---:|---:|
| Wakiso | 19 | 10 | 52.63% |
| Gulu | 19 | 8 | 42.11% |
| Kampala | 11 | 4 | 36.36% |
| Arua | 17 | 4 | 23.53% |
| **Total** | **66** | **26** | **39.39%** |

These percentages describe referral requirements among the collected records. They do not measure referral completion or clinical outcomes.

#### 5.2 Delivery Outcomes

| Delivery outcome | Records |
|---|---:|
| Live birth | 44 |
| Stillbirth | 18 |
| Other outcome | 4 |
| **Total** | **66** |

#### 5.3 Birth-Weight Availability

Birth weight was recorded for all 44 live-birth records. It was not recorded for the 18 stillbirth records or the four other-outcome records.

| Delivery outcome | Total records | With weight | Without weight |
|---|---:|---:|---:|
| Live birth | 44 | 44 | 0 |
| Stillbirth | 18 | 0 | 18 |
| Other outcome | 4 | 0 | 4 |
| **Total** | **66** | **44** | **22** |

The absence of birth weight for stillbirth and other outcomes is consistent with the conditional collection behaviour observed in the form. These 22 records should not automatically be classified as data-entry failures.

The recorded birth-weight values ranged from 3.0 kg to 6.5 kg in the analysed records. These values require verification against original KoboToolbox submissions and the intended measurement units before clinical interpretation.

The SQL transformation converts numeric-looking values but does not independently establish that the recorded weights are clinically accurate.

#### 5.4 Maternal Conditions

The condition analysis identified the following selections:

| Condition | Recorded selections |
|---|---:|
| Malaria | 22 |
| Anaemia | 5 |
| Hypertension | 4 |
| Diabetes | 6 |
| None reported | 31 |

The four medical condition counts are not necessarily mutually exclusive because one record may contain multiple selected conditions.

The `None reported` category is a response option rather than a medical condition and is excluded from the normalized condition view.

The condition counts should not be added together and interpreted as unique mothers without checking record-level overlap.

### 6. Data Quality Considerations

#### 6.1 Form Constraints

The KoboToolbox form uses collection constraints and conditional questions. These help standardize submitted values and determine when certain fields are collected.

However, form constraints do not guarantee that every submitted value is accurate or clinically plausible.

#### 6.2 Birth-Weight Verification

The observed values should be checked against the original submissions and the form's measurement instructions. No unit conversion or correction should be applied without supporting evidence.

#### 6.3 Referral Interpretation

The referral field captures whether referral was required. The dataset does not establish whether the patient reached the referral facility or received the required care.

#### 6.4 Sample Size and Coverage

The dataset contains 66 records from four districts. It is a project demonstration dataset and cannot be assumed to represent all health facilities, mothers or births in those districts.

#### 6.5 Source Data Preservation

The original KoboToolbox export is retained in a staging layer before selected transformations are applied. This supports traceability and allows transformed values to be compared with their source records.

### 7. Limitations

The project has the following limitations:

1. The sample is limited to 66 collected records.
2. The dataset does not establish population-level maternal health estimates.
3. Referral completion is not captured by the referral requirement indicator.
4. Birth-weight values require source and unit verification.
5. The current condition summary view does not emit district-condition combinations with zero affected records.
6. The CSV import process is manual rather than automated.
7. The pipeline is a portfolio demonstration and is not integrated with a live national health information system.

### 8. Recommended Future Improvements

- Verify unusual birth-weight values against source submissions.
- Retain query outputs as validation evidence.
- Add automated data-quality reporting.
- Introduce scheduled or automated data ingestion.
- Add referral completion and referral outcome fields if required by the monitoring design.
- Improve the condition summary to display zero-case district-condition combinations.
- Expand the dataset using appropriately governed and anonymised records.
- Establish documented access controls and data protection procedures before any operational deployment.

### 9. Conclusion

The project demonstrates a structured approach to collecting, storing, transforming, analysing and reporting maternal health data.

The documented limitations and validation considerations are important for ensuring that dashboard indicators are interpreted accurately and responsibly.