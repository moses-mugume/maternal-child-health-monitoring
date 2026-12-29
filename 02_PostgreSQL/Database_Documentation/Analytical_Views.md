# Analytical Views Documentation

## 1. Overview

Analytical views provide prepared datasets for reporting and visualization in Power BI. They are created from the cleaned maternal health fact table, district dimension and original staging data.

The project contains three analytical views.

## 2. District-Level Maternal Health Summary

**View:** `public.vw_maternal_health_summary`

This view aggregates maternal health indicators by district.

It provides:
- Total maternal health records.
- Number and percentage of records requiring referral.
- Live births, stillbirths and other delivery outcomes.
- Number of records with recorded birth weight.
- Low birth weight records.
- Average antenatal care visits.

The view joins the fact table to the district dimension using `district_id`.

## 3. Normalized Maternal Conditions

**View:** `public.vw_maternal_conditions`

This view transforms selected maternal condition fields into a normalized record structure.

Each row represents one maternal health record and one selected condition.

The conditions included are:
- Malaria
- Anaemia
- Hypertension
- Diabetes

The `None reported` selection is excluded because it does not represent a medical condition.

The view uses UNION ALL to combine the individual condition selections.

## 4. Maternal Condition Summary

**View:** `public.vw_maternal_condition_summary`

This view aggregates condition records by district and condition.

It provides:
- District.
- Condition name.
- Number of affected records.
- Total maternal health records in the district.
- Percentage of district records affected.

The percentage is calculated using all maternal health records in the district as the denominator.

District-condition combinations with zero affected records are not returned by the current view definition.

## 5. Power BI Integration

The analytical views provide datasets for the Power BI report.

| Power BI analysis | PostgreSQL source |
|---|---|
| District-level maternal health indicators | vw_maternal_health_summary |
| Referral requirement by district | vw_maternal_health_summary |
| Average ANC visits by district | vw_maternal_health_summary |
| Maternal conditions by district | vw_maternal_condition_summary |
| Condition-level analysis | vw_maternal_conditions |
| Delivery outcomes by district | fct_maternal_health |

## 6. Interpretation Considerations

- Referral requirement indicates whether a referral was required; it does not establish whether the referral was completed.
- Maternal condition selections are not necessarily mutually exclusive. One record may appear under multiple conditions.
- Condition percentages use all records in the respective district as their denominator.
- A missing condition combination in the summary view does not necessarily indicate a missing dataset; it may represent zero recorded cases.