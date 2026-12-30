# Maternal & Child Health Monitoring Pipeline

**An end-to-end analytics engineering portfolio project using KoboToolbox, PostgreSQL, SQL and Microsoft Power BI.**

## Project Overview

The Maternal & Child Health Monitoring Pipeline is an analytics engineering portfolio project demonstrating how maternal health data can move from digital data collection through database storage, transformation and analysis to interactive reporting.

The project uses KoboToolbox and XLSForm for digital data collection, PostgreSQL for data storage and transformation, SQL for data profiling and analytical modelling, and Microsoft Power BI for dashboard development.

It is designed around reporting and monitoring requirements commonly encountered in NGOs, government health programmes and development-sector monitoring environments.

**Project status:** Portfolio demonstration.

## Project Objectives

- Design a maternal health data collection form using KoboToolbox and XLSForm.
- Collect and export sample maternal health records.
- Store original records in a PostgreSQL staging table.
- Perform data profiling and quality checks using SQL.
- Transform and model data using fact and dimension tables.
- Develop analytical SQL views for reporting.
- Build an interactive Power BI dashboard.
- Document the data pipeline, database model and analytical limitations.

## Technology Stack

| Technology | Application |
|---|---|
| KoboToolbox | Digital data collection |
| XLSForm | Form design |
| PostgreSQL | Database storage and transformation |
| SQL | Data profiling, cleaning, modelling and analysis |
| pgAdmin | Database administration and CSV import |
| Microsoft Power BI | Interactive dashboards and reporting |

## Data Overview

The demonstration dataset contains **66 simulated maternal health records** across four districts in Uganda.

| District | Records |
|---|---:|
| Wakiso | 19 |
| Gulu | 19 |
| Arua | 17 |
| Kampala | 11 |
| **Total** | **66** |

The dataset contains fields covering:

- District and health facility.
- Mother's age.
- Number of antenatal care visits.
- Delivery outcome.
- Birth weight, where collected.
- Selected pre-existing maternal conditions.
- Referral requirement.
- KoboToolbox submission metadata.

The records are simulated and are intended for demonstrating data engineering and reporting workflows. They do not represent actual patient records or official district health statistics.

## Data Pipeline Architecture

The pipeline follows these stages:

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

The CSV export is imported manually into PostgreSQL using pgAdmin. The current implementation does not include automated or real-time data ingestion.

## PostgreSQL Database Model

The PostgreSQL database is organised into a staging layer, analytical fact and dimension tables, and reporting views.

### 1. Staging Table

`public.stg_kobo_maternal_data`

Stores the imported KoboToolbox export in its original text-based structure to preserve the source values before transformation.

### 2. Fact Table

`public.fct_maternal_health`

Contains selected and transformed maternal health records used for analytical queries and reporting.

### 3. Dimension Table

`public.dim_district`

Stores unique district names and generated district identifiers, supporting the relationship between districts and maternal health records.

### 4. Analytical Views

| View | Purpose |
|---|---|
| `vw_maternal_health_summary` | District-level maternal health indicators |
| `vw_maternal_conditions` | Normalized maternal condition records |
| `vw_maternal_condition_summary` | District-level condition counts and percentages |

Further technical details are available in the [Database Documentation](02_PostgreSQL/Database_Documentation/).

## Key Analytical Findings

Analysis of the 66 demonstration records identified:

- **26 records** marked as requiring referral, representing 39.39% of all records.
- **44 live births**.
- **18 stillbirths**.
- **4 other delivery outcomes**.
- Average antenatal care visits ranging from **8.59 to 9.64** across the four districts.
- Maternal condition selections covering malaria, anaemia, hypertension and diabetes.

These findings are descriptive results from the demonstration dataset. They should not be interpreted as population-level estimates or clinical conclusions.

## Power BI Dashboard

The Power BI report presents maternal health indicators through two dashboard pages.

### Maternal Health Overview

Includes:
- Total maternal health records.
- Live births and referral requirement KPIs.
- Referral requirement rates by district.
- Average antenatal care visits by district.
- Delivery outcome distribution.

![Maternal Health Overview Dashboard](05_Screenshots/Dashboard_Overview.png)

### Conditions and Delivery Outcomes

Includes:
- Maternal condition analysis.
- Condition distribution across districts.
- Delivery outcome analysis by district.

![Conditions and Delivery Outcomes Dashboard](05_Screenshots/Dashboard_Conditions.png)

The Power BI report file is available in `03_PowerBI/`.

## Repository Structure

```text
Maternal_Child_Health_Project/
│
├── 01_Kobo_Data_Collection/
│   └── Maternal_Health_Facility_Monitoring_raw_data.xlsx
│
├── 02_PostgreSQL/
│   ├── SQL_Scripts/
│   │   ├── 01_create_staging_table.sql
│   │   ├── 02_staging_data_profiling.sql
│   │   ├── 03_create_fact_and_dimension_tables.sql
│   │   ├── 04_create_relationships_and_validate.sql
│   │   ├── 05_create_analytical_views.sql
│   │   ├── 06_analysis_and_validation_queries.sql
│   │   ├── README.md
│   │   └── SQL_Queries_original_backup.sql
│   │
│   └── Database_Documentation/
│       ├── Analytical_Views.md
│       ├── Database_Schema.md
│       ├── Data_Dictionary.md
│       ├── SQL_Analysis_and_Validation.md
│       └── Table_Relationships.md
│
├── 03_PowerBI/
│   └── maternal_child_health_dashboard.pbix
│
├── 04_Project_Documentation/
│   ├── Project_Overview/
│   │   └── Project_Overview.md
│   ├── Data_Architecture/
│   │   └── Data_Pipeline_Architecture.md
│   └── Data_Quality/
│       └── Data_Quality_and_Limitations.md
│
├── 05_Screenshots/
│   ├── Dashboard_Overview.png
│   └── Dashboard_Conditions.png
│
├── .gitignore
└── README.md
```

## Reproducing the PostgreSQL Workflow

To reproduce the database workflow:

### Prerequisites

- PostgreSQL installed.
- pgAdmin available for database administration.
- The project files cloned or downloaded from this repository.

### Execution order

1. Create a PostgreSQL database for the project.
2. Execute `01_create_staging_table.sql` to create the staging table.
3. Export the demonstration data from the supplied workbook to CSV, then import it into the staging table using pgAdmin.
4. Execute `02_staging_data_profiling.sql` to inspect the imported records.
5. Execute `03_create_fact_and_dimension_tables.sql` to create the analytical tables.
6. Execute `04_create_relationships_and_validate.sql` to establish and validate table relationships.
7. Execute `05_create_analytical_views.sql` to create reporting views.
8. Execute `06_analysis_and_validation_queries.sql` to perform analytical and validation queries.

**Note:** The SQL scripts are organised for initial execution in a fresh project database. They are not designed to be repeatedly executed against an already-created database without appropriate reset or modification.

For additional SQL instructions, see `02_PostgreSQL/SQL_Scripts/README.md`.

## Data Quality and Limitations

The project includes SQL checks covering record identifiers, duplicate records, numeric values, age ranges, birth-weight values, district distributions and maternal condition flags.

Important interpretation considerations:

- Birth weight was conditionally collected based on delivery outcome. Its absence for stillbirth and other outcomes should not automatically be interpreted as a data-quality failure.
- Recorded birth-weight values require verification against the original submissions and measurement units before clinical interpretation.
- Referral requirement does not establish whether a referral was completed.
- Maternal condition selections may overlap, so condition counts should not automatically be treated as mutually exclusive groups.
- The dataset is limited to 66 records across four districts and is not representative of the wider population.
- Data ingestion currently relies on manual CSV import rather than an automated pipeline.

See [Data Quality and Limitations](04_Project_Documentation/Data_Quality/Data_Quality_and_Limitations.md) for further details.

## Skills Demonstrated

- KoboToolbox and XLSForm form design.
- Digital data collection workflow design.
- PostgreSQL database development.
- SQL data profiling and transformation.
- Data cleaning and validation.
- Relational database modelling.
- Fact and dimension table design.
- Analytical SQL view development.
- Power BI dashboard development.
- Technical documentation and data interpretation.

## Future Improvements

Potential improvements include:

- Automating data ingestion from KoboToolbox.
- Introducing scheduled data transformations.
- Expanding automated data-quality monitoring.
- Adding referral completion indicators.
- Improving condition reporting to include zero-case combinations.
- Expanding the dataset using appropriately governed records.
- Exploring integration with DHIS2 and other health information systems.

## Data Privacy

The repository is intended to contain only synthetic, anonymised or otherwise authorised demonstration data.

Identifiable maternal health records, personal information, private KoboToolbox exports, access credentials and confidential institutional information should not be published.

Submission metadata should also be reviewed before publication to ensure that account identifiers and other unnecessary identifying information are not exposed.

## Project Purpose and Disclaimer

This is an independent analytics engineering portfolio demonstration showing how a maternal health monitoring workflow can be designed using digital data collection, relational database modelling, SQL transformation and business intelligence reporting.

It is not a production clinical system, a validated public-health study or an official Ministry of Health reporting platform.