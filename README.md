# Maternal & Child Health Monitoring Pipeline

**An end-to-end analytics engineering portfolio project using KoboToolbox, PostgreSQL, SQL and Power BI.**

## Project Overview

This project demonstrates the development of a maternal health monitoring data pipeline, from digital data collection to database transformation and interactive reporting.

The workflow uses KoboToolbox to collect sample maternal health records, PostgreSQL to store and transform the data, SQL to develop analytical datasets, and Microsoft Power BI to visualize key maternal health indicators.

The project is designed around reporting needs commonly encountered in NGOs, government health programmes and development-sector monitoring environments.

**Project status:** Portfolio demonstration.

## Objectives

- Design a maternal health data collection form using KoboToolbox and XLSForm.
- Collect and export sample maternal health records.
- Store original records in a PostgreSQL staging table.
- Perform data profiling and quality checks using SQL.
- Transform and model the data using fact and dimension tables.
- Develop analytical SQL views.
- Build an interactive Power BI dashboard.
- Document the pipeline, data model and analytical limitations.

## Technology Stack

| Technology | Application |
|---|---|
| KoboToolbox | Digital data collection |
| XLSForm | Form design |
| PostgreSQL | Database and data transformation |
| SQL | Profiling, cleaning, modelling and analysis |
| pgAdmin | Database administration and CSV import |
| Microsoft Power BI | Dashboard and reporting |

## Data Overview

The demonstration dataset contains **66 maternal health records** from four districts in Uganda.

| District | Records |
|---|---:|
| Wakiso | 19 |
| Gulu | 19 |
| Arua | 17 |
| Kampala | 11 |
| **Total** | **66** |

The collected fields include:

- District and health facility.
- Mother's age.
- Antenatal care visits.
- Delivery outcome.
- Birth weight, where collected.
- Selected pre-existing maternal conditions.
- Referral requirement.
- KoboToolbox submission metadata.

## Data Pipeline

```text
KoboToolbox / XLSForm
          |
          v
    CSV Export
          |
          v
PostgreSQL Staging Table
          |
          v
 SQL Profiling and Checks
          |
          v
 SQL Transformation
          |
          v
 Fact Table + District Dimension
          |
          v
    Analytical Views
          |
          v
     Power BI
          |
          v
 Maternal Health Dashboard
```

The CSV export is imported manually into PostgreSQL using pgAdmin. The current implementation does not include automated or real-time ingestion.

## PostgreSQL Data Model

### Staging Table

`public.stg_kobo_maternal_data`

Retains the imported KoboToolbox export in its original text-based structure.

### Fact Table

`public.fct_maternal_health`

Contains selected and transformed maternal health fields used for analysis.

### Dimension Table

`public.dim_district`

Stores unique district names and generated district identifiers.

### Analytical Views

| View | Purpose |
|---|---|
| `vw_maternal_health_summary` | District-level maternal health indicators |
| `vw_maternal_conditions` | Normalized maternal condition records |
| `vw_maternal_condition_summary` | District-level condition counts and percentages |

## Key Analytical Findings

The analysis of the 66 collected records identified:

- 26 records marked as requiring referral (39.39%).
- 44 live births.
- 18 stillbirths.
- 4 other delivery outcomes.
- Average ANC visits ranging from 8.59 to 9.64 across the four districts.
- Maternal condition selections covering malaria, anaemia, hypertension and diabetes.

These are descriptive findings from the project dataset, not population-level estimates.

## Power BI Dashboard

The Power BI report presents:

- Total maternal health records.
- Live births and referral requirement KPIs.
- Referral requirement rates by district.
- Average ANC visits by district.
- Maternal condition analysis.
- Delivery outcome distribution.
- Delivery outcomes by district.

Dashboard screenshots will be provided in the `05_Screenshots/` directory.

## Repository Structure

```text
Maternal_Child_Health_Project/
│
├── 01_Kobo_Data_Collection/
│
├── 02_PostgreSQL/
│   ├── SQL_Scripts/
│   └── Database_Documentation/
│
├── 03_PowerBI/
│
├── 04_Project_Documentation/
│   ├── Project_Overview/
│   ├── Data_Quality/
│   └── Architecture/
│
├── 05_Screenshots/
│
└── README.md
```

## Data Quality and Limitations

The project includes SQL checks for record identifiers, duplicate records, numeric values, age ranges, birth-weight ranges, district distributions and maternal condition flags.

Important interpretation considerations:

- Birth weight was conditionally collected based on delivery outcome. The absence of birth weight for stillbirth and other outcomes should not automatically be interpreted as missing data.
- Recorded birth weights require verification against original submissions and measurement units before clinical interpretation.
- Referral requirements do not establish referral completion.
- Maternal condition selections may overlap.
- The dataset is limited to 66 records from four districts and is not representative of the wider population.
- The workflow currently uses manual CSV import rather than automated ingestion.

See `04_Project_Documentation/Data_Quality/Data_Quality_and_Limitations.md` for further details.

## Skills Demonstrated

- KoboToolbox and XLSForm form design.
- Data collection workflow design.
- PostgreSQL database development.
- SQL data profiling and transformation.
- Data cleaning and validation.
- Relational data modelling.
- Fact and dimension table design.
- Analytical SQL view development.
- Power BI reporting and visualization.
- Technical documentation.

## Future Improvements

- Automate data ingestion from KoboToolbox.
- Introduce scheduled transformations.
- Expand data-quality monitoring.
- Add referral completion indicators.
- Improve condition reporting to include zero-case combinations.
- Expand the dataset using appropriately governed records.
- Explore integration with DHIS2 or other health information systems.

## Data Privacy

This repository should contain only synthetic, anonymised or otherwise authorised data.

Do not publish identifiable maternal health records, personal information, private KoboToolbox exports, access credentials or confidential institutional information.

## Project Purpose

This is an independent portfolio demonstration of an end-to-end analytics engineering workflow for maternal health monitoring. It is not a production clinical system, a validated public-health study or an official Ministry of Health reporting platform.