
/*
================================================================================
PORTFOLIO PROJECT: HEALTHCARE OPERATIONS & PATIENT FLOW AUDIT
DATABASE SCHEMA: hospital_analytics | TABLE: patient_encounters
TARGET ROLE: Emerging Data Analyst / SQL Developer
================================================================================

--------------------------------------------------------------------------------
QUERY 1: UNPLANNED 30-DAY READMISSION RISK AUDIT
--------------------------------------------------------------------------------
[THE BUSINESS PROBLEM]
Hospital operations face heavy financial penalties and lowered clinical quality 
ratings if patients are discharged, but require immediate readmission due to 
treatment or triage failures. Management needs to isolate look-ahead tracking 
data to find out how many patients are returning to care unexpectedly soon after 
a previous visit.

[THE EXECUTIVE QUESTION]
"Identify all unique patients who returned to the hospital for a subsequent 
admission within a strict 30-day window or less of their previous visit date, 
and calculate the exact number of days they managed to stay out of the hospital 
before returning."
--------------------------------------------------------------------------------
*/


with readmission_tracker as (
    select
        `Patient Id`, 
        `Patient Admission Date`,
        `Patient Admission Time`,
        `Patient Admission Flag`, 
        lead(concat(`Patient Admission Date`, ' ', `Patient Admission Time`)) over (
            partition by `Patient Id` 
            order by str_to_date(concat(`Patient Admission Date`, ' ', `Patient Admission Time`), '%Y-%m-%d %H:%i:%s') asc
        ) as next_admission_timestamp 
    from patient_encounters
) 
select
    `Patient Id`, 
    `Patient Admission Date`, 
    next_admission_timestamp,
    datediff(
        str_to_date(next_admission_timestamp, '%Y-%m-%d %H:%i:%s'),
        str_to_date(concat(`Patient Admission Date`, ' ', `Patient Admission Time`), '%Y-%m-%d %H:%i:%s')
    ) as days_until_return, 
    `Patient Admission Flag` 
from readmission_tracker 
where next_admission_timestamp is not null
  and datediff(
        str_to_date(next_admission_timestamp, '%Y-%m-%d %H:%i:%s'),
        str_to_date(concat(`Patient Admission Date`, ' ', `Patient Admission Time`), '%Y-%m-%d %H:%i:%s')
      ) <= 30 
order by days_until_return asc;




/*
--------------------------------------------------------------------------------
QUERY 2: TRIAGE DEPARTMENT PRIORITY QUEUING & PATIENT FLOW OPTIMIZATION
--------------------------------------------------------------------------------
[THE BUSINESS PROBLEM]
High patient wait times in busy clinical rooms lead to poor patient satisfaction 
scores and dangerous medical bottlenecks. Operational leads cannot effectively 
manage care flow using a simple alphabetical roster; they need a dynamic, live 
queuing system that automatically escalates individuals who have been waiting 
the longest.

[THE EXECUTIVE QUESTION]
"Within each individual hospital department, rank all currently active patients 
dynamically to create a live triage priority queue, sorting them from the absolute 
longest wait times down to the shortest, while breaking any mathematical ties 
chronologically by their date of arrival."
--------------------------------------------------------------------------------
*/

select
    `Patient Id`,`Department Referral`,`Patient Admission Date`,`Patient Waittime`,
    dense_rank() over (
       partition by `Department Referral`
        order by cast(`Patient Waittime` as unsigned) desc, 
                 str_to_date(`Patient Admission Date`, '%Y-%m-%d') asc
    ) as triage_priority_rank
from patient_encounters
order by `Department Referral` asc, triage_priority_rank asc;



/* --------------------------------------------------------------------------------
QUERY 3: HIGH-VOLUME CLINICAL THROUGHPUT AUDIT (VOLUMETRIC THRESHOLD)
--------------------------------------------------------------------------------
[THE BUSINESS PROBLEM]
Hospital resources, clinical staffing, and shift rosters are misallocated because 
management lacks clear visibility into macro-level volume distribution. Low-traffic 
specialty clinics receive the same static headcount as hyper-congested triage 
rooms, leading to severe operational bottlenecks and staff burnout. 

[THE EXECUTIVE QUESTION]
"Calculate the total volume of unique patients processed within each individual 
clinical department, and filter the results to expose only those high-density 
departments that have successfully handled more than 500 total patient records."
-------------------------------------------------------------------------------- */


select `Department Referral`,  count(`Patient Id`) as total_patients 
from patient_encounters
group by `Department Referral` 	 
having count(`Patient Id`) > 500;

/*
================================================================================
ADDITIONAL PRODUCTION SCRIPTS: ENHANCED PATIENT FLOW AUDIT
DATABASE SCHEMA: hospital_analytics | TABLE: patient_encounters
================================================================================

--------------------------------------------------------------------------------
QUERY 4: SENIOR CITIZEN CARE QUALITY PROFILE
--------------------------------------------------------------------------------
[THE BUSINESS PROBLEM]
The clinical leadership team wants to identify specific operational clinics that 
are failing to deliver high-quality patient experiences to vulnerable demographics, 
specifically senior citizens. Management needs a target list of low-performing 
rooms where satisfaction scores are lagging behind acceptable hospital baselines.

[THE EXECUTIVE QUESTION]
"For all patients who are older than 65 years of age, calculate the average 
patient satisfaction score broken down by individual department, and filter 
the results to expose only those departments where the final average satisfaction 
score drops below a critical threshold of 2.5."
--------------------------------------------------------------------------------
*/

select 
    `Department Referral`, 
    avg(cast(`Patient Satisfaction Score` as unsigned)) as avg_satisfaction 
from patient_encounters 
where CAST(`Patient Age` as unsigned) > 65 
group by `Department Referral` 
having avg(cast(`Patient Satisfaction Score` as unsigned)) < 2.5
order by avg_satisfaction desc;


/*
--------------------------------------------------------------------------------
QUERY 5: DEPARTMENT-WIDE OPERATIONAL OUTLIER RISK AUDIT (SELF-JOIN CTE)
--------------------------------------------------------------------------------
[THE BUSINESS PROBLEM]
A simple macro-level average can hide severe operational failures where individual 
patients experience extreme, unacceptable wait times. Hospital operations needs 
an audit script to isolate individual high-risk bottleneck anomalies—specific 
patients who waited significantly longer than the typical baseline of the exact 
clinic department they visited.

[THE EXECUTIVE QUESTION]
"Construct a Common Table Expression to pre-calculate the average patient wait 
time for each unique hospital department; then, perform a relational self-join 
back to the uncollapsed patient records to extract a line-by-line watch list of 
every individual patient whose specific wait time exceeded their department's 
overall calculated average."
--------------------------------------------------------------------------------
*/

with department_averages as ( 
    select 
        `Department Referral`, 
        AVG(CAST(`Patient Waittime` as unsigned)) as avg_dept_wait 
    from patient_encounters 
    group by `Department Referral`
) 
select 
    p.`Patient Id`, 
    p.`Department Referral`, 
    p.`Patient Waittime`, 
    d.avg_dept_wait 
from patient_encounters as p 
join department_averages as d 
  on p.`Department Referral` = d.`Department Referral` 
where cast(p.`Patient Waittime` as unsigned) > d.avg_dept_wait;



