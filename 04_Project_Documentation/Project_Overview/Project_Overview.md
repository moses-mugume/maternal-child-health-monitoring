# Maternal & Child Health Monitoring Pipeline
## Project Overview

### 1. Project Background

Maternal and child health monitoring requires reliable information to support the assessment of health service delivery, identification of potential service gaps and evidence-informed planning.

This project demonstrates an analytics engineering workflow for maternal health monitoring using data collected through KoboToolbox, transformed and stored in PostgreSQL, and presented through Microsoft Power BI.

The project uses a sample dataset of 66 maternal health records collected from four districts in Uganda: Wakiso, Gulu, Arua and Kampala.

### 2. Project Purpose

The purpose of this project is to demonstrate how maternal health data collected from health facilities can be transformed into structured, analysis-ready information and presented through an interactive reporting dashboard.

The intended reporting context is similar to the monitoring and reporting workflows used by NGOs, government health programmes and health-sector stakeholders.

This is a portfolio demonstration, not a deployed national health information system.

### 3. Project Objectives

The project aims to:

1. Design a structured maternal health data collection form using KoboToolbox and XLSForm.
2. Collect sample maternal health monitoring records from health facilities.
3. Import and retain the original exported records in a PostgreSQL staging table.
4. Profile and assess the collected data using SQL.
5. Transform selected fields into appropriate data types and create analytical database tables.
6. Establish relationships between the maternal health fact table and district dimension.
7. Develop SQL analytical views for district-level maternal health indicators and condition analysis.
8. Connect the analytical datasets to Microsoft Power BI.
9. Develop an interactive dashboard for exploring maternal health indicators.

### 4. Technology Stack

| Technology | Role in the project |
|---|---|
| KoboToolbox | Maternal health data collection |
| XLSForm | Design and configuration of the data collection form |
| PostgreSQL | Data storage, transformation, modelling and analysis |
| SQL | Data profiling, cleaning, validation and analytical queries |
| pgAdmin | PostgreSQL database administration and CSV import |
| Microsoft Power BI | Interactive reporting and visualization |

### 5. Data Scope

The sample dataset contains 66 maternal health records from four districts:

- Wakiso
- Gulu
- Arua
- Kampala

The collected information includes:

- District and health facility.
- Mother's age.
- Number of antenatal care visits.
- Delivery outcome.
- Birth weight, where collected.
- Selected pre-existing maternal conditions.
- Whether referral was required.
- KoboToolbox submission metadata.

The analysis focuses on district-level comparisons and the distribution of selected maternal health indicators.

### 6. Database Design

The PostgreSQL component uses a staging and analytical structure.

**Staging table**

`public.stg_kobo_maternal_data`

Stores the imported KoboToolbox export in its original text-based structure before transformation.

**Fact table**

`public.fct_maternal_health`

Contains selected and transformed maternal health fields used for analysis.

**District dimension**

`public.dim_district`

Stores unique district names and generated district identifiers.

**Analytical views**

- `public.vw_maternal_health_summary`
- `public.vw_maternal_conditions`
- `public.vw_maternal_condition_summary`

These views prepare district-level maternal health indicators and normalized maternal condition records for reporting.

### 7. Key Analytical Indicators

The dashboard and SQL analysis cover:

- Total maternal health records.
- Referral requirements and referral requirement rates.
- Average antenatal care visits by district.
- Delivery outcome distribution.
- Maternal condition counts and percentages by district.
- Recorded birth-weight indicators, subject to data-quality and interpretation limitations.

### 8. Intended Users

The project is designed around the reporting needs of:

- NGO monitoring, evaluation, accountability and learning (MEAL) teams.
- District health programme officers.
- Health project managers.
- Data analysts and reporting officers.
- Government and development-sector stakeholders.

These are intended users of the demonstration, not confirmed users of a deployed system.

### 9. Project Limitations

The dataset contains 66 records from four districts and should not be treated as representative of the wider population.

The analysis describes the records collected for this demonstration. It does not establish national or district-wide maternal health prevalence or service coverage.

Referral indicators measure whether a referral was required, not whether the referral was completed.

Birth weight was conditionally collected based on delivery outcome. Recorded values also require verification against the original submissions and collection units before clinical interpretation.

The project demonstrates a data pipeline and reporting workflow. It is not a live integration with a Ministry of Health or DHIS2 production environment.

### 10. Expected Portfolio Outcome

The completed project demonstrates practical skills in:

- Digital data collection design.
- KoboToolbox and XLSForm.
- PostgreSQL database development.
- SQL data transformation and validation.
- Relational data modelling.
- Analytical view development.
- Power BI dashboard development.
- Technical documentation and data interpretation.