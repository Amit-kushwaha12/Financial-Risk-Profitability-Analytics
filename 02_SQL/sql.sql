SELECT current_database();
CREATE SCHEMA IF NOT EXISTS raw;

CREATE SCHEMA IF NOT EXISTS cleaned;

CREATE SCHEMA IF NOT EXISTS analytics;

SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN ('raw', 'cleaned', 'analytics')
ORDER BY schema_name;

CREATE TABLE IF NOT EXISTS raw.loans (
    id TEXT,
    loan_amnt TEXT,
    funded_amnt TEXT,
    term TEXT,
    int_rate TEXT,
    installment TEXT,
    grade TEXT,
    sub_grade TEXT,
    emp_length TEXT,
    home_ownership TEXT,
    annual_inc TEXT,
    verification_status TEXT,
    issue_d TEXT,
    loan_status TEXT,
    purpose TEXT,
    addr_state TEXT,
    dti TEXT,
    delinq_2yrs TEXT,
    fico_range_low TEXT,
    fico_range_high TEXT,
    revol_util TEXT,
    out_prncp TEXT,
    total_pymnt TEXT,
    total_rec_prncp TEXT,
    total_rec_int TEXT,
    total_rec_late_fee TEXT,
    recoveries TEXT,
    application_type TEXT
);


SELECT COUNT(*) AS total_columns
FROM information_schema.columns
WHERE table_schema = 'raw'
AND table_name = 'loans';


SELECT COUNT(*) AS total_records
FROM raw.loans;

SELECT
    id,
    loan_amnt,
    funded_amnt,
    loan_status
FROM raw.loans
WHERE id IS NULL
   OR TRIM(id) !~ '^[0-9]+$';

SELECT COUNT(*) AS invalid_records
FROM raw.loans
WHERE id IS NULL
   OR TRIM(id) !~ '^[0-9]+$';




   CREATE TABLE cleaned.loans AS
SELECT *
FROM raw.loans
WHERE id IS NOT NULL
AND TRIM(id) ~ '^[0-9]+$';




SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT TRIM(id)) AS unique_loan_ids,
    COUNT(*) - COUNT(DISTINCT TRIM(id))
        AS duplicate_or_missing_ids
FROM cleaned.loans;






SELECT
    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(TRIM(id), 'bigint')
    ) AS invalid_id,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(TRIM(loan_amnt), 'numeric')
    ) AS invalid_loan_amount,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(TRIM(funded_amnt), 'numeric')
    ) AS invalid_funded_amount,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(TRIM(installment), 'numeric')
    ) AS invalid_installment

FROM cleaned.loans;





ALTER TABLE cleaned.loans

ALTER COLUMN id
TYPE BIGINT USING TRIM(id)::BIGINT,

ALTER COLUMN loan_amnt
TYPE NUMERIC USING NULLIF(TRIM(loan_amnt), '')::NUMERIC,

ALTER COLUMN funded_amnt
TYPE NUMERIC USING NULLIF(TRIM(funded_amnt), '')::NUMERIC,

ALTER COLUMN installment
TYPE NUMERIC USING NULLIF(TRIM(installment), '')::NUMERIC,

ALTER COLUMN annual_inc
TYPE NUMERIC USING NULLIF(TRIM(annual_inc), '')::NUMERIC,

ALTER COLUMN out_prncp
TYPE NUMERIC USING NULLIF(TRIM(out_prncp), '')::NUMERIC,

ALTER COLUMN total_pymnt
TYPE NUMERIC USING NULLIF(TRIM(total_pymnt), '')::NUMERIC,

ALTER COLUMN total_rec_prncp
TYPE NUMERIC USING NULLIF(TRIM(total_rec_prncp), '')::NUMERIC,

ALTER COLUMN total_rec_int
TYPE NUMERIC USING NULLIF(TRIM(total_rec_int), '')::NUMERIC,

ALTER COLUMN total_rec_late_fee
TYPE NUMERIC USING NULLIF(TRIM(total_rec_late_fee), '')::NUMERIC,

ALTER COLUMN recoveries
TYPE NUMERIC USING NULLIF(TRIM(recoveries), '')::NUMERIC;




  SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'cleaned'
AND table_name = 'loans'
ORDER BY ordinal_position;



SELECT
    COUNT(*) FILTER (
        WHERE NULLIF(TRIM(term), '') IS NOT NULL
        AND TRIM(term) !~ '^(36|60)[[:space:]]+months$'
    ) AS invalid_term,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(
            NULLIF(TRIM(REPLACE(int_rate, '%', '')), ''),
            'numeric'
        )
    ) AS invalid_interest,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(
            NULLIF(TRIM(REPLACE(dti, '%', '')), ''),
            'numeric'
        )
    ) AS invalid_dti,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(
            NULLIF(TRIM(REPLACE(revol_util, '%', '')), ''),
            'numeric'
        )
    ) AS invalid_utilization

FROM cleaned.loans;


ALTER TABLE cleaned.loans

ALTER COLUMN term
TYPE INTEGER USING
NULLIF(TRIM(REPLACE(term, 'months', '')), '')::INTEGER,

ALTER COLUMN int_rate
TYPE NUMERIC USING
NULLIF(TRIM(REPLACE(int_rate, '%', '')), '')::NUMERIC / 100,

ALTER COLUMN dti
TYPE NUMERIC USING
NULLIF(TRIM(REPLACE(dti, '%', '')), '')::NUMERIC / 100,

ALTER COLUMN revol_util
TYPE NUMERIC USING
NULLIF(TRIM(REPLACE(revol_util, '%', '')), '')::NUMERIC / 100;



SELECT
    id,
    term,
    ROUND(int_rate, 4) AS int_rate,
    ROUND(dti, 4) AS dti,
    ROUND(revol_util, 4) AS revol_util
FROM cleaned.loans
LIMIT 10;





SELECT
    issue_d,
    fico_range_low,
    fico_range_high,
    delinq_2yrs
FROM cleaned.loans
LIMIT 10;




SELECT
    COUNT(*) FILTER (
        WHERE NULLIF(TRIM(issue_d), '') IS NOT NULL
        AND TRIM(issue_d) !~*
        '^(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)-[1-9][0-9]{3}$'
    ) AS invalid_date,

    COUNT(*) FILTER (
        WHERE NULLIF(TRIM(fico_range_low), '') IS NOT NULL
        AND TRIM(fico_range_low) !~ '^[0-9]{3}(\.0+)?$'
    ) AS invalid_fico_low,

    COUNT(*) FILTER (
        WHERE NULLIF(TRIM(fico_range_high), '') IS NOT NULL
        AND TRIM(fico_range_high) !~ '^[0-9]{3}(\.0+)?$'
    ) AS invalid_fico_high,

    COUNT(*) FILTER (
        WHERE NULLIF(TRIM(delinq_2yrs), '') IS NOT NULL
        AND TRIM(delinq_2yrs) !~ '^[0-9]{1,9}(\.0+)?$'
    ) AS invalid_delinq

FROM cleaned.loans;




ALTER TABLE cleaned.loans

ALTER COLUMN issue_d
TYPE DATE USING
TO_DATE('01-' || NULLIF(TRIM(issue_d), ''),
        'DD-Mon-YYYY'),

ALTER COLUMN fico_range_low
TYPE INTEGER USING
NULLIF(TRIM(fico_range_low), '')::NUMERIC::INTEGER,

ALTER COLUMN fico_range_high
TYPE INTEGER USING
NULLIF(TRIM(fico_range_high), '')::NUMERIC::INTEGER,

ALTER COLUMN delinq_2yrs
TYPE INTEGER USING
NULLIF(TRIM(delinq_2yrs), '')::NUMERIC::INTEGER;





SELECT
    id,
    issue_d,
    fico_range_low,
    fico_range_high,
    (fico_range_low + fico_range_high) / 2.0
        AS fico_score,
    delinq_2yrs
FROM cleaned.loans
LIMIT 10;




CREATE OR REPLACE VIEW analytics.loan_features AS

WITH base AS (
    SELECT *,
        (fico_range_low + fico_range_high) / 2.0
            AS fico_score
    FROM cleaned.loans
)

SELECT *,
    CASE
        WHEN fico_score IS NULL THEN 'Unknown'
        WHEN fico_score < 300 OR fico_score > 850
            THEN 'Invalid'
        WHEN fico_score >= 800 THEN 'Exceptional'
        WHEN fico_score >= 740 THEN 'Very Good'
        WHEN fico_score >= 670 THEN 'Good'
        WHEN fico_score >= 580 THEN 'Fair'
        ELSE 'Poor'
    END AS credit_score_category,

    CASE
        WHEN annual_inc IS NULL THEN 'Unknown'
        WHEN annual_inc < 0 THEN 'Invalid'
        WHEN annual_inc < 30000 THEN 'Low Income'
        WHEN annual_inc < 60000 THEN 'Lower Middle Income'
        WHEN annual_inc < 100000 THEN 'Middle Income'
        WHEN annual_inc < 150000 THEN 'Upper Middle Income'
        ELSE 'High Income'
    END AS income_category

FROM base;





SELECT
    id,
    ROUND(fico_score, 0) AS fico_score,
    credit_score_category,
    annual_inc,
    income_category
FROM analytics.loan_features
LIMIT 10;




CREATE OR REPLACE VIEW analytics.loan_features AS

WITH base AS (
    SELECT *,
        (fico_range_low + fico_range_high) / 2.0
            AS fico_score
    FROM cleaned.loans
)

SELECT *,

    -- 1. Credit Score Category
    CASE
        WHEN fico_score IS NULL THEN 'Unknown'
        WHEN fico_score < 300 OR fico_score > 850
            THEN 'Invalid'
        WHEN fico_score >= 800 THEN 'Exceptional'
        WHEN fico_score >= 740 THEN 'Very Good'
        WHEN fico_score >= 670 THEN 'Good'
        WHEN fico_score >= 580 THEN 'Fair'
        ELSE 'Poor'
    END AS credit_score_category,

    -- 2. Income Category
    CASE
        WHEN annual_inc IS NULL THEN 'Unknown'
        WHEN annual_inc < 0 THEN 'Invalid'
        WHEN annual_inc < 30000 THEN 'Low Income'
        WHEN annual_inc < 60000 THEN 'Lower Middle Income'
        WHEN annual_inc < 100000 THEN 'Middle Income'
        WHEN annual_inc < 150000 THEN 'Upper Middle Income'
        ELSE 'High Income'
    END AS income_category,

    -- 3. Loan Risk Status
    CASE
        WHEN loan_status IS NULL THEN 'Unknown'
        WHEN loan_status = 'Fully Paid'
            THEN 'Fully Repaid'
        WHEN loan_status = 'Current'
            THEN 'Performing'
        WHEN loan_status IN ('Charged Off', 'Default')
            THEN 'Defaulted'
        WHEN loan_status IN (
            'In Grace Period',
            'Late (16-30 days)',
            'Late (31-120 days)'
        ) THEN 'At Risk'
        ELSE 'Other'
    END AS loan_risk_status,

    -- 4. DTI Risk Category
    CASE
        WHEN dti IS NULL THEN 'Unknown'
        WHEN dti < 0 THEN 'Invalid'
        WHEN dti <= 0.20 THEN 'Low DTI'
        WHEN dti <= 0.36 THEN 'Moderate DTI'
        WHEN dti <= 0.50 THEN 'High DTI'
        ELSE 'Very High DTI'
    END AS dti_risk_category,

    -- 5. Gross Cash Return
    CASE
        WHEN loan_status IN ('Fully Paid', 'Charged Off')
        THEN total_pymnt - funded_amnt
        ELSE NULL
    END AS gross_cash_return,

    -- 6. Estimated Credit Loss
    CASE
        WHEN loan_status = 'Charged Off' THEN
            CASE
                WHEN funded_amnt IS NULL
                  OR total_rec_prncp IS NULL
                  OR recoveries IS NULL
                THEN NULL
                ELSE GREATEST(
                    0,
                    funded_amnt - total_rec_prncp
                    - recoveries
                )
            END
        WHEN loan_status = 'Fully Paid' THEN 0
        ELSE NULL
    END AS credit_loss

FROM base;







SELECT
    id,
    loan_status,
    loan_risk_status,
    dti_risk_category,
    funded_amnt,
    ROUND(gross_cash_return, 2) AS cash_return,
    ROUND(credit_loss, 2) AS credit_loss
FROM analytics.loan_features
ORDER BY id DESC
LIMIT 10;



EXPLAIN ANALYZE
SELECT id, funded_amnt
FROM cleaned.loans
WHERE id = 68407277;



ALTER TABLE cleaned.loans
ADD CONSTRAINT pk_loans
PRIMARY KEY (id);

ANALYZE cleaned.loans;


EXPLAIN ANALYZE
SELECT id, funded_amnt
FROM cleaned.loans
WHERE id = 68407277;



SELECT
    COUNT(*) AS total_loans,

    ROUND(SUM(loan_amnt), 2)
        AS total_loan_amount,

    ROUND(SUM(funded_amnt), 2)
        AS total_funded_amount,

    ROUND(SUM(total_pymnt), 2)
        AS total_payment_received,

    ROUND(SUM(total_rec_int), 2)
        AS total_interest_income,

    ROUND(AVG(int_rate) * 100, 2)
        AS avg_interest_rate,

    ROUND(AVG(funded_amnt), 2)
        AS avg_loan_amount,

    ROUND(AVG(fico_score), 2)
        AS avg_fico_score

FROM analytics.loan_features;






SELECT
    loan_status,
    COUNT(*) AS total_loans,
    ROUND(SUM(funded_amnt), 2) AS funded_amount,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS portfolio_percentage
FROM analytics.loan_features
GROUP BY loan_status
ORDER BY total_loans DESC;


SELECT
    COUNT(*) AS total_loans,

    COUNT(*) FILTER (
        WHERE loan_risk_status = 'Fully Repaid'
    ) AS fully_repaid_loans,

    COUNT(*) FILTER (
        WHERE loan_risk_status = 'Performing'
    ) AS performing_loans,

    COUNT(*) FILTER (
        WHERE loan_risk_status = 'At Risk'
    ) AS at_risk_loans,

    COUNT(*) FILTER (
        WHERE loan_risk_status = 'Defaulted'
    ) AS defaulted_loans,

    COUNT(*) FILTER (
        WHERE loan_risk_status IN ('Other', 'Unknown')
    ) AS unclassified_loans,

    ROUND(
        COUNT(*) FILTER (
            WHERE loan_risk_status = 'Defaulted'
        ) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS default_share_pct,

    ROUND(SUM(credit_loss), 2)
        AS total_credit_loss,

    ROUND(SUM(gross_cash_return), 2)
        AS gross_cash_return

FROM analytics.loan_features;



SELECT
    grade,

    COUNT(*) AS total_loans,

    ROUND(SUM(funded_amnt), 2)
        AS total_funded_amount,

    ROUND(AVG(int_rate) * 100, 2)
        AS avg_interest_rate,

    COUNT(*) FILTER (
        WHERE loan_risk_status = 'Defaulted'
    ) AS defaulted_loans,

    ROUND(
        COUNT(*) FILTER (
            WHERE loan_risk_status = 'Defaulted'
        ) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS default_share_pct,

    ROUND(SUM(total_rec_int), 2)
        AS interest_income,

    ROUND(SUM(credit_loss), 2)
        AS total_credit_loss,

    ROUND(SUM(gross_cash_return), 2)
        AS gross_cash_return

FROM analytics.loan_features
GROUP BY grade
ORDER BY grade;




WITH grade_risk AS (
    SELECT
        grade,
        COUNT(*) AS total_loans,

        COUNT(*) FILTER (
            WHERE loan_risk_status = 'Defaulted'
        ) AS defaulted_loans,

        COUNT(*) FILTER (
            WHERE loan_risk_status = 'Defaulted'
        ) * 100.0 / NULLIF(COUNT(*), 0)
            AS default_share_pct

    FROM analytics.loan_features
    GROUP BY grade
)

SELECT
    grade,
    total_loans,
    defaulted_loans,
    ROUND(default_share_pct, 2) AS default_share_pct,

    DENSE_RANK() OVER (
        ORDER BY default_share_pct DESC NULLS LAST
    ) AS risk_rank

FROM grade_risk
ORDER BY risk_rank;




WITH grade_performance AS (

    SELECT
        grade,
        COUNT(*) AS resolved_loans,

        SUM(funded_amnt) AS total_funded,

        SUM(gross_cash_return) AS cash_return,

        COUNT(*) FILTER (
            WHERE loan_status = 'Charged Off'
        ) AS charged_off_loans

    FROM analytics.loan_features

    WHERE loan_status IN ('Fully Paid', 'Charged Off')
      AND funded_amnt > 0
      AND gross_cash_return IS NOT NULL

    GROUP BY grade
)

SELECT
    grade,
    resolved_loans,

    ROUND(total_funded, 2)
        AS total_funded_amount,

    ROUND(cash_return, 2)
        AS gross_cash_return,

    ROUND(
        charged_off_loans * 100.0 /
        NULLIF(resolved_loans, 0), 2
    ) AS chargeoff_share_pct,

    ROUND(
        cash_return * 100.0 /
        NULLIF(total_funded, 0), 2
    ) AS cash_return_pct,

    DENSE_RANK() OVER (
        ORDER BY cash_return /
        NULLIF(total_funded, 0) DESC NULLS LAST
    ) AS return_rank

FROM grade_performance

ORDER BY return_rank;



SELECT
    EXTRACT(YEAR FROM issue_d)::INTEGER AS loan_year,

    COUNT(*) AS total_loans,

    ROUND(SUM(funded_amnt), 2)
        AS total_funded_amount,

    ROUND(SUM(total_rec_int), 2)
        AS interest_received,

    ROUND(SUM(credit_loss), 2)
        AS total_credit_loss,

    ROUND(SUM(gross_cash_return), 2)
        AS gross_cash_return

FROM analytics.loan_features
WHERE issue_d IS NOT NULL

GROUP BY EXTRACT(YEAR FROM issue_d)
ORDER BY loan_year;





WITH yearly_data AS (
    SELECT
        EXTRACT(YEAR FROM issue_d)::INTEGER AS loan_year,
        COUNT(*) AS total_loans,
        SUM(funded_amnt) AS funded_amount
    FROM analytics.loan_features
    WHERE issue_d IS NOT NULL
    GROUP BY EXTRACT(YEAR FROM issue_d)
),

growth_data AS (
    SELECT *,
        LAG(loan_year) OVER (
            ORDER BY loan_year
        ) AS previous_year,

        LAG(funded_amount) OVER (
            ORDER BY loan_year
        ) AS previous_year_funding
    FROM yearly_data
)

SELECT
    loan_year,
    total_loans,
    ROUND(funded_amount, 2) AS funded_amount,
    ROUND(previous_year_funding, 2)
        AS previous_year_funding,

    CASE WHEN previous_year = loan_year - 1 THEN
        ROUND(
            (funded_amount - previous_year_funding)
            * 100.0 /
            NULLIF(previous_year_funding, 0),
            2
        )
    END AS yoy_growth_pct

FROM growth_data
ORDER BY loan_year;





WITH monthly_data AS (
    SELECT
        DATE_TRUNC('month', issue_d)::DATE
            AS loan_month,

        COUNT(*) AS total_loans,

        SUM(funded_amnt) AS monthly_funding

    FROM analytics.loan_features
    WHERE issue_d IS NOT NULL
    GROUP BY DATE_TRUNC('month', issue_d)
)

SELECT
    loan_month,
    total_loans,
    ROUND(monthly_funding, 2) AS monthly_funding,

    ROUND(
        SUM(monthly_funding) OVER (
            ORDER BY loan_month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ), 2
    ) AS cumulative_funding

FROM monthly_data
ORDER BY loan_month;



CREATE TABLE analytics.dim_date AS

SELECT
    d::DATE AS date_key,

    EXTRACT(YEAR FROM d)::INTEGER AS year,

    EXTRACT(MONTH FROM d)::INTEGER AS month_number,

    TO_CHAR(d, 'FMMonth') AS month_name,

    EXTRACT(QUARTER FROM d)::INTEGER AS quarter,

    TO_CHAR(d, 'YYYY-MM') AS year_month

FROM GENERATE_SERIES(
    DATE '2007-01-01',
    DATE '2018-12-31',
    INTERVAL '1 day'
) AS dates(d);

ALTER TABLE analytics.dim_date
ADD PRIMARY KEY (date_key);


SELECT *
FROM analytics.dim_date
ORDER BY date_key
LIMIT 10;


CREATE TABLE analytics.dim_grade (
    grade TEXT PRIMARY KEY,
    grade_order INTEGER,
    risk_band TEXT
);

INSERT INTO analytics.dim_grade
VALUES
    ('A', 1, 'Lower Risk'),
    ('B', 2, 'Lower Risk'),
    ('C', 3, 'Moderate Risk'),
    ('D', 4, 'Moderate Risk'),
    ('E', 5, 'High Risk'),
    ('F', 6, 'High Risk'),
    ('G', 7, 'High Risk');



SELECT
    f.id,
    d.year,
    d.month_name,
    g.grade,
    g.risk_band,
    f.funded_amnt,
    f.credit_loss

FROM analytics.loan_features AS f

LEFT JOIN analytics.dim_date AS d
    ON f.issue_d = d.date_key

LEFT JOIN analytics.dim_grade AS g
    ON f.grade = g.grade

LIMIT 10;




CREATE TABLE analytics.dim_purpose AS

SELECT DISTINCT purpose
FROM cleaned.loans
WHERE purpose IS NOT NULL
  AND TRIM(purpose) <> '';

ALTER TABLE analytics.dim_purpose
ADD PRIMARY KEY (purpose);




SELECT *
FROM analytics.dim_purpose
ORDER BY purpose;



CREATE TABLE analytics.dim_location AS

SELECT DISTINCT
    addr_state AS state_code
FROM cleaned.loans
WHERE addr_state IS NOT NULL
  AND TRIM(addr_state) <> '';

ALTER TABLE analytics.dim_location
ADD PRIMARY KEY (state_code);


SELECT *
FROM analytics.dim_location
ORDER BY state_code;




SELECT
    COUNT(*) AS total_records,

    COUNT(DISTINCT f.id) AS unique_loan_ids,

    COUNT(*) FILTER (
        WHERE d.date_key IS NULL
    ) AS unmatched_dates,

    COUNT(*) FILTER (
        WHERE g.grade IS NULL
    ) AS unmatched_grades,

    COUNT(*) FILTER (
        WHERE p.purpose IS NULL
    ) AS unmatched_purposes,

    COUNT(*) FILTER (
        WHERE l.state_code IS NULL
    ) AS unmatched_locations

FROM analytics.loan_features AS f

LEFT JOIN analytics.dim_date AS d
    ON f.issue_d = d.date_key

LEFT JOIN analytics.dim_grade AS g
    ON f.grade = g.grade

LEFT JOIN analytics.dim_purpose AS p
    ON f.purpose = p.purpose

LEFT JOIN analytics.dim_location AS l
    ON f.addr_state = l.state_code;





	SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE funded_amnt IS NULL
    ) AS missing_funded_amount,

    COUNT(*) FILTER (
        WHERE annual_inc IS NULL
    ) AS missing_income,

    COUNT(*) FILTER (
        WHERE int_rate IS NULL
    ) AS missing_interest_rate,

    COUNT(*) FILTER (
        WHERE fico_score IS NULL
    ) AS missing_fico_score,

    COUNT(*) FILTER (
        WHERE dti IS NULL
    ) AS missing_dti,

    COUNT(*) FILTER (
        WHERE total_pymnt IS NULL
    ) AS missing_payment,

    COUNT(*) FILTER (
        WHERE loan_status IS NULL
    ) AS missing_loan_status

FROM analytics.loan_features;




SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE funded_amnt IS NULL
    ) AS missing_funded_amount,

    COUNT(*) FILTER (
        WHERE annual_inc IS NULL
    ) AS missing_income,

    COUNT(*) FILTER (
        WHERE int_rate IS NULL
    ) AS missing_interest_rate,

    COUNT(*) FILTER (
        WHERE fico_score IS NULL
    ) AS missing_fico_score,

    COUNT(*) FILTER (
        WHERE dti IS NULL
    ) AS missing_dti,

    COUNT(*) FILTER (
        WHERE total_pymnt IS NULL
    ) AS missing_payment,

    COUNT(*) FILTER (
        WHERE loan_status IS NULL
    ) AS missing_loan_status

FROM analytics.loan_features;


