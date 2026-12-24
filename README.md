# Bank loan portfolio analysis

<p>
  <picture>
    <source media="(max-width: 1011px)" srcset="assets/finding-phone.svg">
    <img src="assets/finding.svg" width="100%" alt="Bank Loan: charge-offs climb from 5.7% of grade A loans to 31.3% of grade G. B 11.5%, C 16.0%, D 20.7%, E 24.8%, F 30.3%.">
  </picture>
</p>

Across all 38,576 loans, 13.82% were charged off.

[Case study](https://omarrez2.github.io/projects/bank-loan-analysis/) · [Power BI report](Bank%20Loan.pbix) · [SQL queries](Bank%20Loan.sql)

![Summary page of the Bank Loan report open in Power BI Desktop, with the ribbon, data pane and page tabs around it. It shows five KPI cards with month-to-date values, good and bad loan donut charts, and a loan status table.](powerbi-ui-final.png)

## The question

Is the loan portfolio growing in a healthy way, and which borrowers carry the charge-off risk? A single good-loan percentage hides where that risk sits.

## Headline figures

| Measure | Result |
|---|---:|
| Loan applications | 38,576 |
| Funded amount | $435.76M |
| Amount received | $473.07M |
| Average interest rate | 12.05% |
| Average debt-to-income ratio | 13.33% |
| Good loans (Fully Paid or Current) | 86.18% |
| Charged-off loans | 13.82% |

## What I found

| Grade | A | B | C | D | E | F | G |
|---|---:|---:|---:|---:|---:|---:|---:|
| Charge-off rate | 5.7% | 11.5% | 16.0% | 20.7% | 24.8% | 30.3% | 31.3% |

- 60-month loans are charged off about twice as often as 36-month loans (22.3% against 10.7%).
- Small business is the riskiest purpose, with 25.6% of its loans charged off.
- Charged-off loans took $65.5M of funding and returned $37.3M.

My advice from this: show charge-off rate by grade and term next to the growth figures, and look first at the approval rules for 60-month and small business loans. These are suggestions and have not been tested.

## What I built

A Power BI report with three pages, DAX measures, a custom colour theme and T-SQL queries.

- **Summary:** headline figures with month-to-date and month-over-month change, good against bad loans, and a loan status table.
- **Overview:** breakdowns by month, state, term, employment length and purpose, with a selector that switches the measure shown.
- **Details:** a loan-level table that includes grade, purpose and home ownership.

Filters for state, grade and purpose narrow the pages.

The SQL file covers total, month-to-date and previous month-to-date figures, and ends with three portfolio quality queries: good against charged-off loans, the loan status grid, and charge-off rate by grade. Month to date means loans issued in the latest issue month, so "amount received" there is what those loans have paid.

## How the numbers were checked

- The three portfolio quality queries were run in SQL Server and match a separate pandas calculation on `financial_loan.csv`.
- The status grid also matches the loan status table in the screenshot.
- The term and purpose rates were computed from the CSV with pandas. They are not in the SQL file.

## What the data cannot show

- This is a public dataset of loans issued in 2021. I have not confirmed its original source.
- Current loans (1,098) count as good but have not finished repaying.
- Rates count loans, not money.
- Grade G has only 313 loans, so the small step from F to G is the least certain.
- Grade explains how charge-offs are spread, not why a borrower stops paying.

## How to run it

1. Open `Bank Loan.pbix` in Power BI Desktop.
2. For the SQL, load `financial_loan.csv` into a SQL Server table named `Bank_loan_data`. The CSV writes dates as day-month-year, so import the date columns as dates in that order.
3. Run `Bank Loan.sql` in that database.

## Files

| File | What it is |
|---|---|
| [Bank Loan.pbix](Bank%20Loan.pbix) | The Power BI report |
| [Bank Loan.sql](Bank%20Loan.sql) | KPI and portfolio quality queries |
| [financial_loan.csv](financial_loan.csv) | Loan-level source data |
| [bank-loan-modern-theme.json](bank-loan-modern-theme.json) | Custom Power BI theme |
| [powerbi-ui-final.png](powerbi-ui-final.png) | Screenshot of the Summary page |

Check the dataset's original source and terms before using it commercially.

Built by [Omar Rezk](https://omarrez2.github.io) · [LinkedIn](https://www.linkedin.com/in/omar-rezk-70868b211/) · [More projects](https://omarrez2.github.io/projects/)
