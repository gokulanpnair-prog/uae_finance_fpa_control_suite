# UAE Finance Analytics and Control Suite

PostgreSQL, Excel Power Query and Power BI, built on a synthetic two-entity UAE group: a DIFC fund manager set as a Qualifying Free Zone Person, and its mainland operating subsidiary.

## What this is

A 14-day portfolio project that follows the work an FP&A and financial reporting analyst does end to end: load and clean the ledger in SQL, test internal controls, check UAE corporate tax and e-invoicing exposure, build a driver-based 2027 budget in Excel, and present the result in a three-page Power BI report.

All data is synthetic. It models a UAE fund manager with an open-ended fund, plus a mainland services company.

## Architecture

1. PostgreSQL (uae_finance_suite): five tables and six views covering GL actuals, fund NAV, budget assumptions, e-invoicing readiness, the UAE CT monitor and control exceptions.
2. Excel and Power Query: the 2027 operating budget, rolling forecast, cash flow statement and variance waterfall, refreshed from the database.
3. Power BI: a star schema with a marked date table and 17 DAX measures, feeding three report pages (Group CFO and FP&A, DIFC Fund and NAV, Audit and UAE Tax).

## What the controls found

| Control test | Result |
| --- | --- |
| Duplicate invoices | 6 invoice pairs, 12 posted lines |
| Unapproved spend above AED 50,000 | 5 entries at AED 65,000 each (AED 325,000) |
| Weekend postings | 6 journal entries |
| Fund NAV tolerance | 1 breach, a +4.50% single-day move on 20 May 2026 |
| Total audit exception exposure | AED 522.7M |
| PINT AE e-invoicing readiness | 95.3%, with 8 invoices still on the PDF legacy format |
| QFZP de minimis test | DIFC non-qualifying revenue 3.42% against the 5% limit, PASS |
| UAE corporate tax | AED 0 for both entities, on an accounting loss |
| Cabinet Decision 173 estimated penalty | AED 800 |
| Investor concentration (Cabinet Decision 34/2025) | Peak single investor 28.50% against the 30% limit, compliant in all 12 months |

## UAE regulations modelled

- UAE Corporate Tax, Federal Decree-Law No. 47 of 2022: 9% on taxable income above AED 375,000.
- Qualifying Free Zone Person rules: 0% on qualifying income, with the 5% de minimis test on non-qualifying revenue.
- Cabinet Decision No. 34 of 2025: qualifying investment fund conditions and the 30% single-investor concentration test.
- Cabinet Decision No. 173 of 2025: e-invoicing penalties, and PINT AE readiness ahead of the 2027 e-invoicing phase.
- UAE VAT at 5%, with quarterly returns modelled in the cash flow statement.

## Repository contents

01_sql: all PostgreSQL queries, in the order they were run.

03_data_processed: CSV exports of the two dimension tables and five views.

04_excel_model: UAE_Group_FPA_Model.xlsx, the 2027 budget, forecast, cash flow and variance bridge.

## How to reproduce

1. Create a PostgreSQL database called uae_finance_suite.
2. Run the scripts in 01_sql in this order: the schema script first, then the view and audit control scripts, then the UAE tax and e-invoicing script.
3. Point Power Query in the Excel model at the CSV files in 03_data_processed.
4. Refresh the model, then connect the Power BI report to the same CSVs.
