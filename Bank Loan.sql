SELECT *
FROM   Bank_loan_data;

---- Total Loan Applications 
SELECT count(DISTINCT id) AS Total_Loan_Applications
FROM   Bank_loan_data;

SELECT count(DISTINCT id) AS PMTD_Total_Loan_Applications
FROM   Bank_loan_data
WHERE  MONTH(issue_date) = 11
       AND YEAR(issue_date) = 2021;

SELECT count(DISTINCT id) AS MTD_Total_Loan_Applications
FROM   Bank_loan_data
WHERE  MONTH(issue_date) = 12
       AND YEAR(issue_date) = 2021;

--- MTD
SELECT 
    COUNT(DISTINCT id) AS MTD_Total_Loan_Applications
FROM Bank_loan_data
WHERE YEAR(issue_date) = YEAR(
    (SELECT MAX(issue_date) FROM Bank_loan_data)
)
AND MONTH(issue_date) = MONTH(
    (SELECT MAX(issue_date) FROM Bank_loan_data)
);

--- PMTD

SELECT COUNT(DISTINCT id) AS PMTD_Total_Loan_Applications
FROM   Bank_loan_data
WHERE  YEAR(issue_date) = YEAR(DATEADD(month, -1, (SELECT max(issue_date)
                                                   FROM   Bank_loan_data)))
       AND MONTH(issue_date) = MONTH(DATEADD(month, -1, (SELECT max(issue_date)
                                                         FROM   Bank_loan_data)));

--- Total_Funded_Amount
SELECT SUM(loan_amount) AS Total_Funded_Amount
FROM   Bank_loan_data;

--- Total Amount Received
SELECT sum(total_payment) AS Total_Amount_Received
FROM   Bank_loan_data;

--- MTD Total Amount Received
SELECT sum(total_payment) AS Total_Amount_Received
FROM   Bank_loan_data
WHERE  YEAR(issue_date) = YEAR((SELECT MAX(issue_date)
                                FROM   Bank_loan_data))
       AND MONTH(issue_date) = month((SELECT max(issue_date)
                                      FROM   Bank_loan_data));

--- PMTD Total Amount Received
SELECT sum(total_payment) AS Total_Amount_Received
FROM   Bank_loan_data
WHERE  YEAR(issue_date) = YEAR(dateadd(month, -1, (SELECT MAX(issue_date)
                                                   FROM   Bank_loan_data)))
       AND MONTH(issue_date) = month(dateadd(month, -1, (SELECT max(issue_date)
                                                         FROM   Bank_loan_data)));

--- Average Interest Rate 
SELECT cast (avg(int_rate)*100 as decimal (4,2)) AS Average_Interest_Rate
FROM   Bank_loan_data;

--- MTD Average Interest Rate 
SELECT CAST (avg(int_rate) * 100 AS DECIMAL (4, 2)) AS Average_Interest_Rate
FROM   Bank_loan_data
WHERE  YEAR(issue_date) = YEAR((SELECT MAX(issue_date)
                                FROM   Bank_loan_data))
       AND MONTH(issue_date) = MONTH((SELECT max(issue_date)
                                      FROM   Bank_loan_data));

--- PMTD Average Interest Rate 
SELECT CAST (avg(int_rate) * 100 AS DECIMAL (4, 2)) AS Average_Interest_Rate
FROM   Bank_loan_data
WHERE  YEAR(issue_date) = YEAR(dateadd(month, -1, (SELECT MAX(issue_date)
                                                   FROM   Bank_loan_data)))
       AND MONTH(issue_date) = MONTH(dateadd(month, -1, (SELECT max(issue_date)
                                                         FROM   Bank_loan_data)));

--- AVG DTI
SELECT CAST (AVG(dti) * 100 AS DECIMAL (4, 2)) AS Average_DTI
FROM   Bank_loan_data;

--- MTD AVG DTI
SELECT CAST (AVG(dti) * 100 AS DECIMAL (4, 2)) AS Average_DTI
FROM   Bank_loan_data
WHERE  YEAR(issue_date) = YEAR((SELECT max(issue_date)
                                FROM   Bank_loan_data))
       AND MONTH(issue_date) = MONTH((SELECT max(issue_date)
                                      FROM   Bank_loan_data));

--- PMTD AVG DTI
SELECT CAST (AVG(dti) * 100 AS DECIMAL (4, 2)) AS Average_DTI
FROM   Bank_loan_data
WHERE  YEAR(issue_date) = YEAR(dateadd(month, -1, (SELECT max(issue_date)
                                                   FROM   Bank_loan_data)))
       AND MONTH(issue_date) = MONTH(dateadd(month, -1, (SELECT max(issue_date)
                                                         FROM   Bank_loan_data)));


--- Portfolio quality
--- Good loans are Fully Paid or Current. Charge-off rate is counted by loan, not by value.

--- 1. Good versus charged-off loans
SELECT CASE WHEN loan_status = 'Charged Off' THEN 'Charged off' ELSE 'Good' END AS Loan_Quality,
       COUNT(DISTINCT id) AS Loan_Applications,
       CAST(100.0 * COUNT(DISTINCT id) / (SELECT COUNT(DISTINCT id) FROM Bank_loan_data) AS DECIMAL(5, 2)) AS Share_Pct,
       SUM(loan_amount) AS Funded_Amount,
       SUM(total_payment) AS Amount_Received
FROM   Bank_loan_data
GROUP BY CASE WHEN loan_status = 'Charged Off' THEN 'Charged off' ELSE 'Good' END
ORDER BY Loan_Applications DESC;

--- 2. Loan status grid. MTD means loans issued in the latest issue month.
SELECT loan_status,
       COUNT(DISTINCT id) AS Loan_Applications,
       SUM(loan_amount) AS Funded_Amount,
       SUM(total_payment) AS Amount_Received,
       SUM(CASE WHEN DATEDIFF(month, issue_date, latest.issue_date_max) = 0
                THEN loan_amount ELSE 0 END) AS MTD_Funded_Amount,
       SUM(CASE WHEN DATEDIFF(month, issue_date, latest.issue_date_max) = 0
                THEN total_payment ELSE 0 END) AS MTD_Amount_Received,
       CAST(AVG(int_rate) * 100 AS DECIMAL(5, 2)) AS Average_Interest_Rate,
       CAST(AVG(dti) * 100 AS DECIMAL(5, 2)) AS Average_DTI
FROM   Bank_loan_data
       CROSS JOIN (SELECT MAX(issue_date) AS issue_date_max FROM Bank_loan_data) AS latest
GROUP BY loan_status
ORDER BY Loan_Applications DESC;

--- 3. Charge-off rate by grade
SELECT grade,
       COUNT(DISTINCT id) AS Loan_Applications,
       COUNT(DISTINCT CASE WHEN loan_status = 'Charged Off' THEN id END) AS Charged_Off_Loans,
       CAST(100.0 * COUNT(DISTINCT CASE WHEN loan_status = 'Charged Off' THEN id END) / COUNT(DISTINCT id) AS DECIMAL(5, 2)) AS Charge_Off_Rate_Pct
FROM   Bank_loan_data
GROUP BY grade
ORDER BY grade;
