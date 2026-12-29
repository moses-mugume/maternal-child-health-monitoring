# SQL Analysis and Validation Documentation

## 1. Overview

The project includes SQL analysis and validation queries used to examine maternal health indicators, verify transformed data and support reporting.

These queries are contained in:

`06_analysis_and_validation_queries.sql`

## 2. District-Level Maternal Health Analysis

The SQL queries calculate:

- Total maternal health records by district.
- Average antenatal care visits.
- Referral counts and percentages.

These indicators support comparisons of service utilisation and referral requirements across districts.

## 3. Birth-Weight Analysis

The analysis includes:

- Low birth-weight counts and percentages.
- Minimum, average and maximum recorded birth weights.
- Inspection of individual birth-weight records.
- Birth-weight availability by delivery outcome.

Low birth-weight percentages use records with recorded birth weights as the denominator.

Birth-weight availability is interpreted in the context of the KoboToolbox form's conditional collection logic. Recorded values require verification against the original submissions and collection units before clinical interpretation.

## 4. Maternal Condition Analysis

The SQL queries examine:

- Original condition selections in the staging table.
- Response values recorded for individual condition flags.
- Total affected records by condition.
- Affected records by district and condition.
- District-level condition percentages.

The conditions analysed are Malaria, Anaemia, Hypertension and Diabetes.

Multiple conditions may be selected for one record; therefore, condition counts are not necessarily mutually exclusive.

## 5. Validation Activities

The queries support validation through:

- Reviewing district-level summary results.
- Inspecting raw condition flags.
- Checking recorded birth-weight values.
- Comparing birth-weight availability across delivery outcomes.
- Reviewing analytical condition percentages.

## 6. Power BI Reporting Support

The SQL analysis supports the Power BI dashboard by providing the underlying calculations and validation checks for:

- Maternal health records.
- Average ANC visits.
- Referral requirements.
- Delivery outcomes.
- Birth-weight indicators.
- Maternal health conditions.

## 7. Interpretation Limitations

The results describe the 66 collected records in this project dataset. They should not be treated as representative estimates of the entire population of mothers in the four districts.

Referral requirements do not establish referral completion, and recorded birth-weight values require source and unit verification before clinical interpretation.