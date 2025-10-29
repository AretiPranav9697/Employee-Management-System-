create database employees;
use employees;

#1. EMPLOYEE INSIGHTS 
-- How many unique employees are currently in the system?
select count(distinct empid) as unique_employees from employee;
 
-- Which departments have the highest number of employees? 

select jobdept,count(jobdept) as highest_emp from jobdepartment
group by jobdept
order by highest_emp desc;

-- What is the average salary per department? 
select
    JobDept,
    AVG((CAST(REGEXP_REPLACE(SUBSTRING_INDEX(SalaryRange, ' - ', 1), '[^0-9]', '') AS UNSIGNED) +
         CAST(REGEXP_REPLACE(SUBSTRING_INDEX(SalaryRange, ' - ', -1), '[^0-9]', '') AS UNSIGNED)) / 2) AS AvgSalary
FROM JobDepartment
GROUP BY JobDept
ORDER BY AvgSalary DESC;
-- Who are the top 5 highest-paid employees? 
select e.empid,e.firstname,max(salaryrange) as highest_paid from jobdepartment as j
join employee as e on e.jobid=j.jobid
group by e.empid,e.firstname 
order by highest_paid  desc limit 5 ;

-- What is the total salary expenditure across the company?
select
    JobDept,
    sum(s.annual) AS totalSalary
FROM JobDepartment j 
join salarybonus s on j.jobid=s.jobid
GROUP BY JobDept
ORDER BY totalsalary DESC;


#2. JOB ROLE AND DEPARTMENT ANALYSIS 
-- How many different job roles exist in each department? 

select jobdept,count(name) as diff_job from jobdepartment
group by jobdept 
order by diff_job desc;



-- What is the average salary range per department? 

select
    JobDept,
    avg((CAST(REGEXP_REPLACE(SUBSTRING_INDEX(SalaryRange, ' - ', 1), '[^0-9]', '') AS UNSIGNED) +
         CAST(REGEXP_REPLACE(SUBSTRING_INDEX(SalaryRange, ' - ', -1), '[^0-9]', '') AS UNSIGNED)) / 2) AS AvgSalary
FROM JobDepartment
GROUP BY JobDept
ORDER BY AvgSalary DESC;



-- Which job roles offer the highest salary? 
select name,max(annual) as highestsalary from jobdepartment j
join salarybonus s on s.jobid=j.jobid 
group by name
order by highestsalary desc; 

-- Which departments have the highest total salary allocation?
select jobdept,sum(annual) as totalsalary from jobdepartment j
join salarybonus s on s.jobid=j.jobid
group by jobdept
order by totalsalary desc;


#3 QUALIFICATION AND SKILLS ANALYSIS 
-- How many employees have at least one qualification listed? 
select empid,count(requirements) as one from qualification
group by empid 
order by one;

-- Which positions require the most qualifications? 
select position,max(requirements) as most from qualification
group by position
order by most desc;

-- Which employees have the highest number of qualifications? 

select e.empid,e.firstname,e.lastname,count(q.requirements) as highest
from employee as e
join qualification as q 
on e.empid=q.empid
group by firstname,empid,e.lastname
order by highest desc;

-- 4. LEAVE AND ABSENCE PATTERNS
-- Which year had the most employees taking leaves?
select year(date) as year,count(date) as takenleaves
from leaves
group by year
order by takenleaves;

-- What is the average number of leave days taken by its employees per department?
SELECT 
    jd.JobDept AS Department,
    COUNT(l.LeaveID) AS TotalLeaveDays,
    COUNT(DISTINCT l.EmpID) AS EmployeesWithLeaves,
    ROUND(COUNT(l.LeaveID) * 1.0 / COUNT(DISTINCT l.EmpID), 2) AS AvgLeaveDaysPerEmployee
FROM Leaves l
JOIN Employee e ON l.EmpID = e.EmpID
JOIN JobDepartment jd ON e.JobID = jd.JobID
GROUP BY jd.JobDept
ORDER BY AvgLeaveDaysPerEmployee DESC;

-- Which employees have taken the most leaves?
select e.empid,e.firstname,count(l.date) as mostleaves from employee as e
join leaves as l
on l.empid=e.empid
group by firstname, empid
order by mostleaves desc;

-- What is the total number of leave days taken company-wide?
select e.empid,e.firstname,e.lastname, COUNT(*)  as total_number_leaves from leaves l join employee e
on l.empid=e.empid
group by e.empid,e.firstname,e.lastname
order by total_number_leaves ;

-- How do leave days correlate with payroll amounts?
select corr(count(date),totalamount) as correlation
from leaves as l
join payroll as p
on l.leaveid=p.leaveid;

-- 5. PAYROLL AND COMPENSATION ANALYSIS
-- What is the total monthly payroll processed?
select date,sum(totalamount)as monthlyprocess from payroll
group by date;


-- What is the average bonus given per department?
select jobdept,avg(bonus) from jobdepartment as j
join salary_bonus as s
on j.jobid=s.jobid
group by jobdept;

-- Which department receives the highest total bonuses?
select jobdept,sum(bonus) as totalbonuses from jobdepartment as j
join salary_bonus as s
on j.jobid=s.jobid
group by jobdept
order by totalbonuses desc;

-- What is the average value of total_amount after considering leave deductions?
select jobid,avg(amount) over(partition by jobid) as avg_amunt,
amount-avg(amount) over(partition by jobid) as different_from_avg from salary_bonus;



select * from salarybonus;
select * from qualification;
select * from payroll;
select * from leaves;
select * from jobdepartment;
select * from employee;	