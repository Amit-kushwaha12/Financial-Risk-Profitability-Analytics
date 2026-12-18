# Financial Risk & Profitability Analytics

## Project Overview

An end-to-end financial analytics project analyzing
2.26 million Lending Club loan records to evaluate
credit risk, portfolio performance, profitability
indicators and financial stress scenarios.

## Dashboard Preview

![Executive Overview](06_Screenshots/01_Executive_Overview.png)

## Technology Stack

- PostgreSQL
- Python
- Microsoft Excel
- Power BI
- Power Query
- DAX
- Git & GitHub

## Key Financial Metrics

| Metric | Result |
|---|---:|
| Total Loans | 2,260,668 |
| Total Funding | $34.00 Billion |
| Total Payments | $27.31 Billion |
| Interest Received | $5.50 Billion |
| Credit Loss Proxy | $2.68 Billion |
| Gross Cash Return | $555.01 Million |
| Defaulted Loan Share | 11.92% |
| Charge-off Share among Resolved Loans | 19.98% |
| Data Completeness (6 Audited Fields) | 98.89% |
| Duplicate Loan IDs | 0 |
| Missing Loan IDs | 0 |

## Dashboard Pages

1. [Executive Overview](06_Screenshots/01_Executive_Overview.png)
2. [Credit Risk Analysis](06_Screenshots/02_Credit_Risk.png)
3. [Profitability Analysis](06_Screenshots/03_Profitability.png)
4. [Customer Segmentation](06_Screenshots/04_Customer_Segmentation.png)
5. [Loan Portfolio Analysis](06_Screenshots/05_Loan_Portfolio.png)
6. [Financial Stress Testing](06_Screenshots/06_Stress_Testing.png)
7. [Data Quality Audit](06_Screenshots/07_Data_Quality.png)

## Project Workflow

Data Collection → Data Cleaning → PostgreSQL Analysis
→ Python Analysis → Excel Reporting → Power BI
Modeling → Dashboard Development → Data Validation

## Technical Highlights

- Analysis of over 2.26 million loan records.
- SQL-based data cleaning and aggregation.
- Python-based financial analytics.
- Relational database and star schema modeling.
- Interactive Power BI dashboards.
- DAX measures and financial KPIs.
- What-if parameter-based stress testing.
- SQL and Power BI financial reconciliation.

## Key Business Insights

- Historical charge-off share increases across
  lower-quality loan grades.
- Grades E, F and G show negative gross cash
  returns under the project's metric definition.
- Credit risk sensitivity analysis illustrates
  the potential impact of higher credit losses.

## Repository Structure

- 01_Dataset: Dataset information
- 02_SQL: SQL analysis scripts
- 03_Python: Python analysis scripts
- 04_Excel: Excel analytics workbook
- 06_Screenshots: Power BI dashboard previews

## Dataset and Limitations

Historical Lending Club loan data (2007–2018).

Raw datasets and the PBIX file are not redistributed
in this repository.

Gross cash return is an analytical proxy, not
accounting net profit. Stress testing represents
hypothetical sensitivity analysis, not a calibrated
forecast or regulatory credit loss model.

## Author

Amit Kushwaha
