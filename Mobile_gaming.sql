CREATE TABLE mobile_game (
    user_id VARCHAR(50),
    age NUMERIC,
    gender VARCHAR(20),
    country VARCHAR(50),
    device VARCHAR(20),
    game_genre VARCHAR(50),
    session_count INT,
    average_session_length NUMERIC,
    spending_segment VARCHAR(20),
    in_app_purchase_amount NUMERIC,
    first_purchase_days_after_install NUMERIC,
    payment_method VARCHAR(50),
    last_purchase_date DATE
);

SELECT *
FROM mobile_game;

--TOTAL ROWS
SELECT COUNT(*) AS total_rows
FROM mobile_game; 

--TOTAL USERS
SELECT COUNT(DISTINCT user_id) AS total_users
FROM mobile_game; 

--NULL CHECK 
SELECT
COUNT(*) AS total_rows,
COUNT(age) AS age_count,
COUNT(country) AS country_count,
COUNT(device) AS device_count,
COUNT(in_app_purchase_amount) AS purchase_count
FROM mobile_game;

--TOTAL REVENUE
SELECT
ROUND(SUM(in_app_purchase_amount),2) AS total_revenue
FROM mobile_game;

--AVERAGE REVENUE PER USER(ARPU)
SELECT
ROUND(SUM(in_app_purchase_amount)/ COUNT(DISTINCT user_id),2)AS ARPU
FROM mobile_game;

--AVERAGE SESSION LENGTH 
SELECT
ROUND(AVG(average_session_length),2)AS Average_session_length
FROM mobile_game;

--AVERAGE PURCHASE 
SELECT
ROUND(AVG(in_app_purchase_amount),2)
AS avg_purchase
FROM mobile_game;

--REVENUE BY COUNTRY
SELECT
country,
ROUND(SUM(in_app_purchase_amount),2) AS revenue
FROM mobile_game
WHERE country IS NOT NULL
GROUP BY country
ORDER BY revenue DESC;


--REVENUE BY DEVICE
SELECT
device,
ROUND(SUM(in_app_purchase_amount),2) AS revenue
FROM mobile_game
WHERE device IS NOT NULL
GROUP BY device
ORDER BY revenue DESC;

--REVENUE BY GENRE
SELECT
game_genre,
ROUND(SUM(in_app_purchase_amount),2) AS revenue
FROM mobile_game
WHERE game_genre IS NOT NULL
GROUP BY game_genre
ORDER BY revenue DESC;

--SPENDING SEGMENT ANALYSIS 
SELECT
spending_segment,
COUNT(*) AS users,
ROUND(SUM(in_app_purchase_amount),2) AS revenue,
ROUND(AVG(in_app_purchase_amount),2) AS avg_spend
FROM mobile_game
GROUP BY spending_segment
ORDER BY revenue DESC;

--SESSION LENGTH VS SPENDING
SELECT
spending_segment,
ROUND(AVG(average_session_length),2) AS avg_session_length,
ROUND(AVG(in_app_purchase_amount),2) AS avg_spend
FROM mobile_game
GROUP BY spending_segment;

--SESSION COUNT VS SPENDING
SELECT
spending_segment,
ROUND(AVG(session_count),2) AS avg_sessions,
ROUND(AVG(in_app_purchase_amount),2) AS avg_spend
FROM mobile_game
GROUP BY spending_segment;


--PAYMENT METHOD
SELECT
payment_method,
COUNT(*) AS purchases,
ROUND(SUM(in_app_purchase_amount),2) AS revenue
FROM mobile_game
WHERE payment_method IS NOT NULL
GROUP BY payment_method
ORDER BY revenue DESC;

--AVG FIRST PURCHASE DAYS 
SELECT
ROUND(AVG(first_purchase_days_after_install),2)
AS avg_days
FROM mobile_game;

--BY SPENDING SEGMENT
SELECT
spending_segment,
ROUND(AVG(first_purchase_days_after_install),2)
AS avg_days
FROM mobile_game
GROUP BY spending_segment;


--AGE GRP SPENDING THE MOST
SELECT
    CASE
        WHEN age < 20 THEN 'Teen'
        WHEN age BETWEEN 20 AND 30 THEN 'Young Adult'
        WHEN age BETWEEN 31 AND 40 THEN 'Adult'
        ELSE 'Senior'
    END AS age_group,
    
    COUNT(*) AS users,
    
    ROUND(
        SUM(in_app_purchase_amount),
        2
    ) AS revenue
FROM mobile_game
GROUP BY age_group
ORDER BY revenue DESC;


--REVENUE BY COUNTRIES
SELECT
    country,
    ROUND(SUM(in_app_purchase_amount),2) AS revenue,
    RANK() OVER(
        ORDER BY SUM(in_app_purchase_amount) DESC
    ) AS country_rank
FROM mobile_game
GROUP BY country;

--TOP 10 REVENUE WISE
SELECT
    user_id,
    country,
    spending_segment,
    SUM(in_app_purchase_amount) AS revenue
FROM mobile_game
GROUP BY
    user_id,
    country,
    spending_segment
ORDER BY revenue DESC
LIMIT 10;

--EARLY CONVERSION HIGHER SPEND
SELECT
    spending_segment,
    
    ROUND(
        AVG(first_purchase_days_after_install),
        2
    ) AS avg_days_to_purchase,

    ROUND(
        AVG(in_app_purchase_amount),
        2
    ) AS avg_spend

FROM mobile_game

GROUP BY spending_segment

ORDER BY avg_spend DESC;








--EXECUTIVE DASHBOARD
CREATE VIEW vw_executive_summary AS
SELECT
    COUNT(DISTINCT user_id) AS total_users,
    ROUND(SUM(in_app_purchase_amount),2) AS total_revenue,
    ROUND(
        SUM(in_app_purchase_amount) /
        COUNT(DISTINCT user_id),2
    ) AS arpu,
    ROUND(
        AVG(average_session_length),2
    ) AS avg_session_length,
    ROUND(
        AVG(session_count),2
    ) AS avg_session_count,
    ROUND(
        AVG(first_purchase_days_after_install),2
    ) AS avg_days_to_purchase
FROM mobile_game;

SELECT *
FROM vw_executive_summary;


--REVENUE ANALYSIS 
CREATE VIEW vw_country_analysis AS
SELECT
    country,
    COUNT(DISTINCT user_id) AS users,
    ROUND(SUM(in_app_purchase_amount),2) AS revenue,
    ROUND(
        SUM(in_app_purchase_amount) /
        COUNT(DISTINCT user_id),2
    ) AS arpu,
    RANK() OVER(
        ORDER BY SUM(in_app_purchase_amount) DESC
    ) AS revenue_rank
FROM mobile_game
GROUP BY country;

SELECT *
FROM vw_country_analysis;


--REVENUE BY DEVICE AND GENRE
CREATE VIEW vw_device_genre_analysis AS
SELECT
    device,
    game_genre,
    COUNT(DISTINCT user_id) AS users,
    ROUND(SUM(in_app_purchase_amount),2) AS revenue,
    ROUND(AVG(in_app_purchase_amount),2) AS avg_spend
FROM mobile_game
GROUP BY
    device,
    game_genre;
	
SELECT *
FROM vw_device_genre_analysis;


--SPENDING SEGMENT ANALYSIS 
	
CREATE VIEW vw_segment_analysis AS
SELECT
    spending_segment,
    COUNT(*) AS users,
    ROUND(SUM(in_app_purchase_amount),2) AS revenue,
    ROUND(AVG(in_app_purchase_amount),2) AS avg_spend,
    ROUND(AVG(session_count),2) AS avg_sessions,
    ROUND(AVG(average_session_length),2) AS avg_session_length,
    ROUND(
        AVG(first_purchase_days_after_install),2
    ) AS avg_days_to_purchase
FROM mobile_game
GROUP BY spending_segment;

SELECT *
FROM vw_segment_analysis;


-- USER ENGAGEMENT
CREATE VIEW vw_user_engagement AS
SELECT
    user_id,
    age,
    gender,
    country,
    device,
    game_genre,
    session_count,
    average_session_length,
    spending_segment,
    in_app_purchase_amount,
    first_purchase_days_after_install
FROM mobile_game;

SELECT *
FROM vw_user_engagement;

--PAYMENT ANALYSIS 
CREATE VIEW vw_payment_analysis AS
SELECT
    payment_method,
    COUNT(*) AS purchases,
    ROUND(SUM(in_app_purchase_amount),2) AS revenue,
    ROUND(AVG(in_app_purchase_amount),2) AS avg_purchase
FROM mobile_game
GROUP BY payment_method;

SELECT *
FROM vw_payment_analysis;


--Demograpy(age)
CREATE VIEW vw_age_group_analysis AS
SELECT
    CASE
        WHEN age < 20 THEN 'Teen'
        WHEN age BETWEEN 20 AND 30 THEN 'Young Adult'
        WHEN age BETWEEN 31 AND 40 THEN 'Adult'
        ELSE 'Senior'
    END AS age_group,

    COUNT(DISTINCT user_id) AS users,

    ROUND(
        SUM(in_app_purchase_amount),
        2
    ) AS revenue,

    ROUND(
        SUM(in_app_purchase_amount) /
        COUNT(DISTINCT user_id),
        2
    ) AS arpu

FROM mobile_game

GROUP BY age_group;

SELECT *
FROM vw_age_group_analysis;


CREATE VIEW vw_gender_analysis AS
SELECT
    gender,

    COUNT(DISTINCT user_id) AS users,

    ROUND(
        SUM(in_app_purchase_amount),
        2
    ) AS revenue,

    ROUND(
        SUM(in_app_purchase_amount) /
        COUNT(DISTINCT user_id),
        2
    ) AS arpu

FROM mobile_game

GROUP BY gender;

SELECT *
FROM vw_gender_analysis;
