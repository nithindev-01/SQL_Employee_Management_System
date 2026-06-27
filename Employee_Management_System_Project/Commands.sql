CREATE DATABASE EMPLOYEE_MANAGEMENT_SYSTEM;
SHOW DATABASES;

USE EMPLOYEE_MANAGEMENT_SYSTEM;

-- Table 1: Job Department
CREATE TABLE JobDepartment (
    Job_ID INT PRIMARY KEY,
    jobdept VARCHAR(50),
    name VARCHAR(100),
    description TEXT,
    salaryrange VARCHAR(50)
);
-- Table 2: Salary/Bonus
CREATE TABLE SalaryBonus (
    salary_ID INT PRIMARY KEY,
    Job_ID INT,
    amount DECIMAL(10,2),
    annual DECIMAL(10,2),
    bonus DECIMAL(10,2),
    CONSTRAINT fk_salary_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(Job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);
-- Table 3: Employee
CREATE TABLE Employee (
    emp_ID INT PRIMARY KEY,
    firstname VARCHAR(50),
    lastname VARCHAR(50),
    gender VARCHAR(10),
    age INT,
    contact_add VARCHAR(100),
    emp_email VARCHAR(100) UNIQUE,
    emp_pass VARCHAR(50),
    Job_ID INT,
    CONSTRAINT fk_employee_job FOREIGN KEY (Job_ID)
        REFERENCES JobDepartment(Job_ID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- Table 4: Qualification
CREATE TABLE Qualification (
    QualID INT PRIMARY KEY,
    Emp_ID INT,
    Position VARCHAR(50),
    Requirements VARCHAR(255),
    Date_In DATE,
    CONSTRAINT fk_qualification_emp FOREIGN KEY (Emp_ID)
        REFERENCES Employee(emp_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Table 5: Leaves
CREATE TABLE Leaves (
    leave_ID INT PRIMARY KEY,
    emp_ID INT,
    date DATE,
    reason TEXT,
    CONSTRAINT fk_leave_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- Table 6: Payroll
CREATE TABLE Payroll (
    payroll_ID INT PRIMARY KEY,
    emp_ID INT,
    job_ID INT,
    salary_ID INT,
    leave_ID INT,
    date DATE,
    report TEXT,
    total_amount DECIMAL(10,2),
    CONSTRAINT fk_payroll_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_salary FOREIGN KEY (salary_ID) REFERENCES SalaryBonus(salary_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_leave FOREIGN KEY (leave_ID) REFERENCES Leaves(leave_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
);

SHOW TABLES;

SELECT * FROM PAYROLL;
SELECT * FROM EMPLOYEE
limit 5;
SELECT * FROM JOBDEPARTMENT
limit 5;
SELECT * FROM LEAVES;
SELECT * FROM QUALIFICATION;
SELECT * FROM SALARYBONUS;

-- Analysis Questions 
-- 1. EMPLOYEE INSIGHTS 
-- ● How many unique employees are currently in the system? 

SELECT COUNT(*) AS TOTAL_EMPLOYEES
FROM EMPLOYEE;

-- There are a total of 60 employees in the system which are distinct.

-- ● Which departments have the highest number of employees? 
SELECT JD.JOBDEPT, COUNT(E.EMP_ID) AS EMPLOYEE_COUNT  
FROM EMPLOYEE E 
JOIN JOBDEPARTMENT JD
ON E.JOB_ID = JD.JOB_ID
GROUP BY JD.JOBDEPT
ORDER BY EMPLOYEE_COUNT DESC;

-- ● What is the average salary per department? 
SELECT JD.JOBDEPT, ROUND(AVG(SB.AMOUNT),2) AS AVG_SALARY  
FROM JOBDEPARTMENT JD
JOIN SALARYBONUS SB
ON JD.JOB_ID = SB.JOB_ID
GROUP BY JD.JOBDEPT;

-- ● Who are the top 5 highest-paid employees? 
SELECT E.EMP_ID, CONCAT(E.FIRSTNAME, ' ', E.LASTNAME) AS EMPLOYEE_NAME ,
	JD.JOBDEPT, SB.AMOUNT AS SALARY 
FROM EMPLOYEE E 
JOIN JOBDEPARTMENT JD
ON E.JOB_ID = JD.JOB_ID
JOIN SALARYBONUS SB
ON JD.JOB_ID = SB.JOB_ID
ORDER BY SB.AMOUNT DESC
LIMIT 5;

-- ● What is the total salary expenditure across the company?
SELECT SUM(TOTAL_AMOUNT) TOTAL_SALARY_EXPENDITURE FROM PAYROLL;

-- 2. JOB ROLE AND DEPARTMENT ANALYSIS
-- How many different job roles exist in each department?

SELECT jobdept as DEPARTMENT, count(distinct name) as JOB_ROLES
from JobDepartment
group by jobdept
order by JOB_ROLES desc;


-- What is the average salary range per department?

SELECT jobdept,
       ROUND(AVG(
           (
             CAST(REPLACE(SUBSTRING_INDEX(salaryrange,'-',1),'$','') AS UNSIGNED)
             +
             CAST(REPLACE(SUBSTRING_INDEX(salaryrange,'-',-1),'$','') AS UNSIGNED)
           )/2
       ), 2) AS avg_salary_range
FROM JobDepartment
GROUP BY jobdept;


-- Which job roles offer the highest salary?
SELECT JD.NAME AS JOB_ROLE, MAX(SB.AMOUNT) AS HIGHEST_SALARY
FROM JOBDEPARTMENT JD
JOIN SALARYBONUS SB
ON JD.JOB_ID = SB.JOB_ID
GROUP BY JD.NAME
ORDER BY HIGHEST_SALARY DESC
lIMIT 5;

-- Which departments have the highest total salary allocation?
SELECT JD.JOBDEPT AS DEPARTMENT, SUM(SB.AMOUNT) AS HIGHEST_ALLOCATION
FROM JOBDEPARTMENT JD
JOIN SALARYBONUS SB
ON JD.JOB_ID = SB.JOB_ID
GROUP BY JD.JOBDEPT
ORDER BY HIGHEST_ALLOCATION DESC;

-- 3. QUALIFICATION AND SKILLS ANALYSIS
-- ● How many employees have at least one qualification listed?

SELECT * FROM QUALIFICATION;

SELECT COUNT(DISTINCT EMP_ID) AS 'EMPLOYEES WITH QUALIFICATION' FROM QUALIFICATION;

-- ● Which positions require the most qualifications?

-- ● Which employees have the highest number of qualifications?



-- 4. LEAVE AND ABSENCE PATTERNS
-- ● Which year had the most employees taking leaves?
SELECT YEAR(DATE) AS YEAR, COUNT(EMP_ID) AS EMPLOYEES_ON_LEAVE
FROM LEAVES
GROUP BY YEAR
ORDER BY EMPLOYEES_ON_LEAVE DESC;

-- ● What is the average number of leave days taken by its employees per department?
SELECT JD.JOBDEPT AS DEPARTMENT, ROUND(AVG(EMP_LEAVES.LEAVE_COUNT), 2) AS AVG_LEAVE_DAYS
FROM (
        SELECT E.EMP_ID, E.JOB_ID, COUNT(L.LEAVE_ID) AS LEAVE_COUNT
        FROM EMPLOYEE E
        LEFT JOIN LEAVES L
        ON E.EMP_ID = L.EMP_ID
        GROUP BY E.EMP_ID, E.JOB_ID
     ) AS EMP_LEAVES
JOIN JOBDEPARTMENT JD
ON EMP_LEAVES.JOB_ID = JD.JOB_ID
GROUP BY JD.JOBDEPT
ORDER BY AVG_LEAVE_DAYS DESC;

-- ● Which employees have taken the most leaves?
SELECT E.EMP_ID EMP_id, CONCAT(E.FIRSTNAME, ' ', E.LASTNAME) AS EMPLOYEE_NAME, COUNT(L.LEAVE_ID) lEAVE_COUNT
FROM EMPLOYEE E
JOIN LEAVES L
ON E.EMP_ID = L.EMP_ID
GROUP BY EMP_id
ORDER BY lEAVE_COUNT DESC;

-- ● What is the total number of leave days taken company-wide?
SELECT COUNT(*) TOTAL_LEAVE_DAYS FROM LEAVES;

-- ● How do leave days correlate with payroll amounts?


-- 5. PAYROLL AND COMPENSATION ANALYSIS
-- What is the total monthly payroll processed?
SELECT year(date) as YEAR ,MONTH(date) as MONTH , SUM(total_amount) as Total_Amount
from Payroll
group by YEAR,MONTH
order by YEAR,MONTH;


-- What is the average bonus given per department?
select jd.jobdept as Department, round(avg(sb.bonus),2) as Average_Bonus 
from JobDepartment jd
join SalaryBonus sb
on jd.job_ID= sb.job_ID
group by Department;

-- Which department receives the highest total bonuses?
select jd.jobdept as Department, sum(sb.bonus) as Bonus 
from JobDepartment jd
join SalaryBonus sb
on jd.job_ID= sb.job_ID
group by Department
order by Bonus desc
limit 1;
-- What is the average value of total_amount after considering leave deductions?
select avg(total_amount) as Total_Amount 
from Payroll;
