use walmart;
show tables;
select * from walmart_table limit 5;

select count(*) from walmart_table;

select payment_method, count(*) as 'Number of payments'
from walmart_table
group by payment_method;

select count(distinct (branch)) 
from walmart_table;

# Q1: Find different payment methods, number of transactions, and quantity sold by payment method
SELECT 
    payment_method,
    COUNT(*) AS 'Number of payments',
    SUM(quantity) AS 'Number of quantity sold'
FROM walmart_table
GROUP BY payment_method;

# Q2: Identify the highest-rated category in each branch
# Display the branch, category, and avg rating
select branch, category, Avg_rating
from (
 SELECT 
        branch,
        category,
        AVG(rating) AS Avg_rating,
        RANK() OVER(PARTITION BY branch ORDER BY AVG(rating) DESC) AS rnk
    FROM walmart_table
    GROUP BY branch, category
) AS ranked
WHERE rnk = 1;

# Q3: Identify the busiest day for each branch based on the number of transactions
SELECT branch, day_name, Number_transactions
FROM (
    SELECT 
        branch,
        DAYNAME(STR_TO_DATE(date, '%d/%m/%Y')) AS day_name,
        COUNT(*) AS Number_transactions,
        RANK() OVER(PARTITION BY branch ORDER BY COUNT(*) DESC) AS rnk
    FROM walmart_table
    GROUP BY branch, day_name
) AS ranked
WHERE rnk = 1;

# Q4: Determine the average, minimum, and maximum rating of categories for each city
SELECT 
    city,
    category,
    MIN(rating) AS min_rating,
    MAX(rating) AS max_rating,
    AVG(rating) AS avg_rating
FROM walmart_table
GROUP BY city, category;

# Q5: Calculate the total profit for each category
SELECT 
    category,
    SUM(unit_price * quantity * profit_margin) AS Total_profit
FROM walmart_table
GROUP BY category
ORDER BY total_profit DESC;

# Q6: Determine the most common payment method for each branch
WITH cte AS (
    SELECT 
        branch,
        payment_method,
        COUNT(*) AS Total_trans,
        RANK() OVER(PARTITION BY branch ORDER BY COUNT(*) DESC) AS rnk
    FROM walmart_table
    GROUP BY branch, payment_method
)
SELECT branch, payment_method AS preferred_payment_method
FROM cte
WHERE rnk = 1;

# Q7: Categorize sales into Morning, Afternoon, and Evening shifts
SELECT
    branch,
    CASE 
        WHEN HOUR(TIME(time)) < 12 THEN 'Morning'
        WHEN HOUR(TIME(time)) BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END AS shift,
    COUNT(*) AS Number_invoices
FROM walmart_table
GROUP BY branch, shift
ORDER BY branch, Number_invoices DESC;

# Q8: Identify the 5 branches with the highest revenue decrease ratio from last year to current year (e.g., 2022 to 2023)
WITH revenue_2022 AS (
    SELECT 
        branch,
        SUM(total) AS Revenue
    FROM walmart_table
    WHERE YEAR(STR_TO_DATE(date, '%d/%m/%Y')) = 2022
    GROUP BY branch),
revenue_2023 AS (
    SELECT 
        branch,
        SUM(total) AS Revenue
    FROM walmart_table
    WHERE YEAR(STR_TO_DATE(date, '%d/%m/%Y')) = 2023
    GROUP BY branch)
SELECT 
    r2022.branch,
    r2022.revenue AS Last_Year_Revenue,
    r2023.revenue AS Current_Year_Revenue,
    ROUND(((r2022.revenue - r2023.revenue) / r2022.revenue) * 100, 2) AS revenue_decrease_ratio
FROM revenue_2022 AS r2022
JOIN revenue_2023 AS r2023 ON r2022.branch = r2023.branch
WHERE r2022.revenue > r2023.revenue
ORDER BY revenue_decrease_ratio DESC
LIMIT 5;