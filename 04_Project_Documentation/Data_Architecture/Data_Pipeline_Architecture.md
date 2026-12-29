# Data Pipeline Architecture
## Maternal & Child Health Monitoring Pipeline

### 1. Architecture Overview

The project follows a three-layer data workflow:

1. Data collection.
2. Database storage and transformation.
3. Reporting and visualization.

### 2. Pipeline Flow

```mermaid
flowchart TD
    A["KoboToolbox / XLSForm<br/>Maternal Health Data Collection"]
    B["KoboToolbox CSV Export"]
    C["PostgreSQL Staging Table<br/>stg_kobo_maternal_data"]
    D["SQL Data Profiling<br/>and Quality Checks"]
    E["SQL Transformation<br/>and Cleaning"]
    F["Fact Table<br/>fct_maternal_health"]
    G["District Dimension<br/>dim_district"]
    H["Analytical SQL Views"]
    I["Microsoft Power BI"]
    J["Maternal Health Dashboard"]

    A --> B
    B -->|"Manual CSV import using pgAdmin"| C
    C --> D
    D --> E
    E --> F
    E --> G
    F --> H
    G --> H
    H --> I
    F --> I
    I --> J
```

### 3. Pipeline Components

#### Layer 1: Data Collection

**Technology:** KoboToolbox and XLSForm.

A maternal health data collection form is designed using XLSForm and deployed through KoboToolbox.

The form captures selected maternal health indicators, including district, health facility, mother's age, antenatal care visits, delivery outcome, birth weight where applicable, maternal conditions and referral requirements.

#### Layer 2: Data Export and Staging

**Technology:** KoboToolbox CSV export, pgAdmin and PostgreSQL.

Collected records are exported from KoboToolbox as a CSV file and imported into the PostgreSQL staging table:

`public.stg_kobo_maternal_data`

The staging table retains the source fields as text before transformation.

The CSV import in this project was performed through pgAdmin rather than an automated scheduled ingestion process.

#### Layer 3: Data Profiling and Transformation

**Technology:** PostgreSQL and SQL.

SQL queries are used to:

- Inspect imported records.
- Check record identifiers and submission UUIDs.
- Examine duplicate records.
- Identify non-numeric or out-of-range age values.
- Inspect birth-weight values.
- Review district and delivery-outcome distributions.
- Examine maternal condition response flags.

Selected fields are converted into appropriate data types and transformed into the cleaned fact table.

#### Layer 4: Relational Data Modelling

**Technology:** PostgreSQL.

The analytical database contains:

- `public.fct_maternal_health`
- `public.dim_district`

A generated district identifier is used as the primary key in the district dimension and as a foreign key in the maternal health fact table.

The relationship supports district-level aggregation and analysis.

#### Layer 5: Analytical Views

Three SQL views prepare data for reporting:

- `vw_maternal_health_summary`
- `vw_maternal_conditions`
- `vw_maternal_condition_summary`

The cleaned fact table is also used directly for delivery-outcome analysis in Power BI.

#### Layer 6: Reporting and Visualization

**Technology:** Microsoft Power BI.

Power BI connects to the PostgreSQL analytical datasets and presents maternal health indicators through an interactive dashboard.

The report includes district-level referral analysis, average ANC visits, maternal condition analysis, delivery outcome analysis and summary KPI cards.

### 4. Data Flow and Refresh Considerations

The demonstrated workflow uses a CSV export and manual import into PostgreSQL.

It does not currently demonstrate:

- Automatic KoboToolbox-to-PostgreSQL ingestion.
- Scheduled SQL transformation jobs.
- Automated data-quality alerts.
- Real-time dashboard updates.

These can be considered future enhancements.

### 5. Architecture Summary

The implemented workflow demonstrates how digital health data can move from collection to structured database storage, SQL transformation and interactive reporting.