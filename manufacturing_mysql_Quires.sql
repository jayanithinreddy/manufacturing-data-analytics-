create database Manufacturing ;

use Manufacturing ;

select * from manufacturing_data ;

-- Q1 What is the total planned production, actual production, and good production? 

select sum(Planned_Units) as Total_planned_production,
sum(Produced_Units) as Actual_Production,
sum(Good_Units) as Good_production
from manufacturing_data ;

-- Q2 Which machine has produced the highest number of units? 

select product , count(Produced_Units) As Highest_Units
from manufacturing_data 
group by product 
order by Highest_Units desc 
limit 1 ;

-- Q3 Which product has the highest number of defective units? 

select product , sum(Defect_Units) as Defective_units
from manufacturing_data
group by product 
order by Defective_units desc ;

-- Q4 What is the overall rejection rate for each product? 

select product , round(sum(Defect_Units * 100) / nullif(sum(Produced_Units),0),2) as Overall_Rejection_Rate
from manufacturing_data 
group  by product 
order by Overall_Rejection_Rate desc ;

-- Q5 Which machines have the highest downtime, and what is the main downtime reason? 

select Machine_ID , Downtime_Reason , sum(Downtime_Minutes) as Total_Downtime
from manufacturing_data
group by Machine_ID , Downtime_Reason 
order by Total_Downtime desc  ;

-- Q6 Which shift has the highest production and efficiency? 

select Shift , sum(Produced_Units) as Highest_production,
round(sum(Produced_Units) * 100.0 / nullif(sum(Planned_Units) , 0),2) As Total_Efficiency
from manufacturing_data 
group by Shift
order by Highest_production desc ;

-- Q7 Which operators have the highest defect counts? 

select Operator_ID , count(Defect_Units) as Total_count 
from manufacturing_data 
group by Operator_ID 
order by Total_count ;

-- Q8 What are the monthly production and efficiency trends?
 
 SELECT DATE_FORMAT(STR_TO_DATE(`Date`, '%d-%m-%Y'),'%Y-%m') AS Production_Month,
SUM(Produced_Units) AS Total_Production,
ROUND(SUM(Produced_Units) * 100.0 /NULLIF(SUM(Planned_Units), 0), 2) AS Efficiency_Trends
FROM manufacturing_data
GROUP BY Production_Month
ORDER BY Production_Month DESC;
 
-- Q9 Rank machines based on production efficiency.?

WITH Machine_Efficiency AS (SELECT Machine_ID,ROUND(SUM(Produced_Units) * 100.0 / NULLIF(SUM(Planned_Units), 0), 2) AS Efficiency_Percentage
FROM manufacturing_data
GROUP BY Machine_ID
)
SELECT Machine_ID,Efficiency_Percentage,DENSE_RANK() OVER (
ORDER BY Efficiency_Percentage DESC ) AS Machine_Rank
FROM Machine_Efficiency;

-- Q10 Which machines have an efficiency below the overall average efficiency

WITH Machine_Efficiency AS (
    SELECT
        Machine_ID,
        SUM(Produced_Units) * 100.0 /
        NULLIF(SUM(Planned_Units), 0) AS Efficiency
    FROM manufacturing_data
    GROUP BY Machine_ID
),
Overall_Efficiency AS (
    SELECT
        SUM(Produced_Units) * 100.0 /
        NULLIF(SUM(Planned_Units), 0) AS Avg_Efficiency
    FROM manufacturing_data
)
SELECT
    m.Machine_ID,
    ROUND(m.Efficiency, 2) AS Machine_Efficiency,
    ROUND(o.Avg_Efficiency, 2) AS Overall_Efficiency
FROM Machine_Efficiency m
CROSS JOIN Overall_Efficiency o
WHERE m.Efficiency < o.Avg_Efficiency;







