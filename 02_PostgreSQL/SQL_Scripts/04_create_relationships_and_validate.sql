-- 04. CREATE DISTRICT RELATIONSHIP AND VALIDATE IT
-- Run after creating fct_maternal_health and dim_district.

-- 4.1 Add a generated surrogate key to the district dimension
ALTER TABLE public.dim_district
ADD COLUMN district_id INTEGER GENERATED ALWAYS AS IDENTITY;

-- 4.2 Set primary key
ALTER TABLE public.dim_district
ADD CONSTRAINT dim_district_pk
PRIMARY KEY (district_id);

-- 4.3 Prevent duplicate district names
ALTER TABLE public.dim_district
ADD CONSTRAINT dim_district_name_unique
UNIQUE (district);

-- 4.4 Review district keys
SELECT district_id, district
FROM public.dim_district
ORDER BY district_id;

-- 4.5 Add the district foreign-key column to the fact table
ALTER TABLE public.fct_maternal_health
ADD COLUMN district_id INTEGER;

-- 4.6 Populate the foreign-key values
UPDATE public.fct_maternal_health AS f
SET district_id = d.district_id
FROM public.dim_district AS d
WHERE TRIM(f.district) = TRIM(d.district);

-- 4.7 Review records grouped by district key
SELECT
    f.district,
    f.district_id,
    COUNT(*) AS maternal_health_records
FROM public.fct_maternal_health AS f
GROUP BY f.district, f.district_id
ORDER BY f.district;

-- 4.8 Check for fact records without a district key BEFORE adding the FK
SELECT COUNT(*) AS records_without_district_id
FROM public.fct_maternal_health
WHERE district_id IS NULL;

-- 4.9 Add foreign-key constraint
ALTER TABLE public.fct_maternal_health
ADD CONSTRAINT fk_maternal_health_district
FOREIGN KEY (district_id)
REFERENCES public.dim_district (district_id);

-- 4.10 Validate populated district keys
SELECT
    COUNT(*) AS total_records,
    COUNT(district_id) AS records_with_district_id,
    COUNT(*) FILTER (WHERE district_id IS NULL) AS records_without_district_id
FROM public.fct_maternal_health;

-- 4.11 Confirm foreign-key constraint exists
SELECT conname AS constraint_name
FROM pg_constraint
WHERE conrelid = 'public.fct_maternal_health'::regclass
  AND contype = 'f';
