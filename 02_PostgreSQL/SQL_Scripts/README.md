# Maternal & Child Health Monitoring Pipeline — SQL Scripts

These scripts organise the queries from the original `SQL_Queries.sql` file into a reproducible workflow.

## Execution order

1. `01_create_staging_table.sql` — create the raw Kobo staging table.
2. Import the Kobo CSV into `public.stg_kobo_maternal_data` using pgAdmin's Import/Export tool.
3. `02_staging_data_profiling.sql` — inspect the imported data and profile data quality.
4. `03_create_fact_and_dimension_tables.sql` — create the cleaned fact table and district dimension.
5. `04_create_relationships_and_validate.sql` — add the district key, populate it, and validate the relationship.
6. `05_create_analytical_views.sql` — create the summary and condition views.
7. `06_analysis_and_validation_queries.sql` — run analysis and validation queries after the model and views exist.

## Important notes

- The staging table intentionally stores source fields as `TEXT`; the fact-table transformation converts selected fields to numeric/timestamp types.
- The original fact-table CTAS statement was missing its terminating semicolon. A semicolon has been added so the next query runs independently.
- The original file contained the same UUID duplicate-check query twice. It is included once here.
- The original file contained an earlier `vw_maternal_condition_summary` definition whose denominator was affected by joining only records with a condition. That superseded definition is not included as the final view. The later CTE-based definition is retained.
- The retained condition-summary view uses the district-wide denominator, but only emits district/condition combinations that have at least one affected record. In Power BI, decide whether to display blanks or convert them to zero where appropriate.
- `birth_weight_kg` is only interpreted where it was recorded. The source form's skip logic meant weights were recorded for live births; do not treat all other outcomes' blank weights as missing data-entry values.
- The source data's recorded birth-weight values should be checked against original submissions and units before clinical interpretation.
- These scripts are based on the supplied SQL file. They do not include the CSV import operation because that was performed through pgAdmin rather than SQL in the source file.

Run scripts in order and verify each step in pgAdmin before proceeding. Keep the original SQL file as an untouched backup.
