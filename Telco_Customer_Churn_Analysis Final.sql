CREATE DATABASE churn_analysis;

USE churn_analysis;

-- Phase 1:
CREATE TABLE telco_churn (
    customerID VARCHAR(50) PRIMARY KEY,
    gender VARCHAR(25),
    SeniorCitizen INT,
    Partner VARCHAR(16),
    Dependents VARCHAR(16),
    tenure INT,
    PhoneService VARCHAR(16),
    MultipleLines VARCHAR(50),
    InternetService VARCHAR(50),
    OnlineSecurity VARCHAR(50),
    OnlineBackup VARCHAR(50),
    DeviceProtection VARCHAR(50),
    TechSupport VARCHAR(50),
    StreamingTV VARCHAR(50),
    StreamingMovies VARCHAR(50),
    Contract VARCHAR(30),
    PaperlessBilling VARCHAR(15),
    PaymentMethod VARCHAR(50),
    MonthlyCharges DECIMAL(10, 2),
    TotalCharges VARCHAR(25),
    Churn VARCHAR(10)
);

-- Check total number of records imported
SELECT COUNT(*) AS total_customers FROM telco_churn;

-- View first 5 rows to verify data alignment
SELECT * FROM telco_churn LIMIT 5;

-- Phase 2:
DESCRIBE telco_churn;

-- 1. Check for NULL values in key columns
SELECT 
    SUM(CASE WHEN customerID IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN tenure IS NULL THEN 1 ELSE 0 END) AS null_tenure,
    SUM(CASE WHEN MonthlyCharges IS NULL THEN 1 ELSE 0 END) AS null_monthly_charges,
    SUM(CASE WHEN TotalCharges IS NULL THEN 1 ELSE 0 END) AS null_total_charges
FROM telco_churn;

-- 2. Identify Churn Distribution 
SELECT 
    Churn, 
    COUNT(*) AS total_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM telco_churn), 2) AS percentage
FROM telco_churn
GROUP BY Churn;

-- Phase 3: 
-- 1. Overall Churn Rate Calculation
SELECT 
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    SUM(CASE WHEN Churn = 'No' THEN 1 ELSE 0 END) AS active_customers,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS overall_churn_rate_percentage
FROM telco_churn;

-- 2. Churn by Tenure Cohorts
SELECT 
    tenure_cohort,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_percentage
FROM (
    SELECT 
        customerID,
        tenure,
        Churn,
        CASE 
            WHEN tenure BETWEEN 0 AND 12 THEN '0-12 Months'
            WHEN tenure BETWEEN 13 AND 24 THEN '13-24 Months'
            WHEN tenure BETWEEN 25 AND 48 THEN '25-48 Months'
            ELSE '49+ Months'
        END AS tenure_cohort
    FROM telco_churn
) AS categorized_data
GROUP BY tenure_cohort
ORDER BY tenure_cohort;

-- 3. Churn by Contract Type
SELECT 
    Contract,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_percentage
FROM telco_churn
GROUP BY Contract
ORDER BY churn_rate_percentage DESC;


-- Phase 4: 
-- 1. Customer Lifetime Value (CLV) & Revenue Analysis by Contract Type
SELECT 
    Contract,
    COUNT(customerID) AS total_customers,
    ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_charges,
    ROUND(AVG(CAST(NULLIF(TotalCharges, ' ') AS DECIMAL(10,2))), 2) AS avg_total_charges,
    ROUND(SUM(CAST(NULLIF(TotalCharges, ' ') AS DECIMAL(10,2))), 2) AS cumulative_revenue
FROM telco_churn
GROUP BY Contract
ORDER BY cumulative_revenue DESC;

-- 2. Customer Segmentation based on Tenure and Monetary Value
SELECT 
    customerID,
    tenure,
    Contract,
    MonthlyCharges,
    CAST(NULLIF(TotalCharges, ' ') AS DECIMAL(10,2)) AS numeric_total_charges,
    CASE 
        WHEN tenure > 24 AND CAST(NULLIF(TotalCharges, ' ') AS DECIMAL(10,2)) > 2000 THEN 'Platinum High-Value'
        WHEN tenure > 12 AND CAST(NULLIF(TotalCharges, ' ') AS DECIMAL(10,2)) > 1000 THEN 'Gold Loyal'
        ELSE 'Silver / New Regular'
    END AS customer_segment
FROM telco_churn
LIMIT 10;

-- Phase 5: 
-- 1. Summary of Key Findings (Segment-wise Churn Summary)
SELECT 
    customer_segment,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_percentage
FROM (
    SELECT 
        customerID,
        tenure,
        Churn,
        CAST(NULLIF(TotalCharges, ' ') AS DECIMAL(10,2)) AS numeric_total_charges,
        CASE 
            WHEN tenure > 24 AND CAST(NULLIF(TotalCharges, ' ') AS DECIMAL(10,2)) > 2000 THEN 'Platinum High-Value'
            WHEN tenure > 12 AND CAST(NULLIF(TotalCharges, ' ') AS DECIMAL(10,2)) > 1000 THEN 'Gold Loyal'
            ELSE 'Silver / New Regular'
        END AS customer_segment
    FROM telco_churn
) AS segmented_data
GROUP BY customer_segment
ORDER BY churn_rate_percentage DESC;

-- 2. Generate final insight queries (top reasons for churn, vulnerable segments, etc.)

-- *Targeted Retention for New Customers: Since new customers in the 0-12 months tenure group and the Silver segment exhibit the highest churn rates, the company should introduce special onboarding discounts, proactive customer support, and welcome offers during their initial months.

-- **Promote Long-Term Contracts: Month-to-month contracts show a significantly high churn rate (42.71%). Therefore, the company should incentivize customers to shift toward One-year or Two-year contracts through bundled discounts and special offers.

-- ***VIP Care for Platinum Segment: Platinum High-Value customers generate the highest revenue for the company and maintain a lower churn rate (17.85%). To retain them, the company should offer exclusive loyalty rewards, special perks, and dedicated account management.

