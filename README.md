# Data Analyst Portfolio: SQL & Business Intelligence Projects

This portfolio shows my data analytics work across three industries. Each project covers the business problem I wanted to solve, what I built to fix it, and the exact insights and conclusions found in the data.

---

# Project 1: Retail Data Warehouse & Executive Insights

# 1. The Business Problem
The company was losing money because customers were stopping their purchases, and the marketing team did not know which promotions were actually making money versus losing money. Executives had no clear view of the data. They could not see the total revenue sitting in at-risk accounts or which product discounts were hurting profit margins.

# 2. The Technical Solution
I built a clean database from a 1-million-row transaction feed. To stop date errors, I wrote an SQL script that locked the timeline to the very final day of the dataset. I used `NULLIF` code to stop any zero-division errors from crashing the system during calculations. In Power BI, I built a dashboard that grouped customer purchase history into 30 day buckets and mapped promotions against revenue. I also fixed a sorting bug where numbers formatted as text sorted out of order by changing the column data type to a whole number.

# 3. The Data Insights & Conclusions
The 30 day customer buckets successfully showed the exact revenue tied up in accounts that were about to stop buying, allowing marketing to target them directly. By separating the store's wholesale costs from the customer checkout prices, the dashboard showed exactly which promotions were underperforming so the company could stop using them. Finally, the supply chain map isolated which supplier countries had high product return rates, showing exactly where vendor bottlenecks and product defects were happening.

---

# Project 2: Corporate Credit Risk Performance Dashboard

# 1. The Business Problem
With credit defaults rising, the risk management team needed a full financial audit of a 32,582-row loan ledger. The business needed to find exactly where defaults were clustering by credit tier and establish solid baseline benchmarks to protect company capital before facing a liquidity crisis.

# 2. The Technical Solution
I processed the entire credit ledger using Excel for the Web and Power BI. Shared web apps often corrupt decimal numbers, turning a rate like 4.5% into broken text. To fix this operating system bug, I used Power Query to change the text back into real mathematical decimals. I then added an Excel calculated column to remove trailing rounding errors. I built a clean spreadsheet dashboard with gridlines turned off, interactive slicers, and a chart mapping total capital against defaults across all credit grades.

# 3. The Data Insights & Conclusions
The audit completed a 100% accurate financial reconciliation of the credit portfolio. Total capital exposure was locked in at $312,431,300, and the system isolated exactly 7,108 accounts in active default. This revealed a high portfolio-wide default rate of 24.69%, proving underwriting rules must be tightened. Looking at the specific tiers, Grade A loans were stable with an **11.1% default rate** ($92,027,750 volume and 1,073 defaults), but Grade B loans spiked sharply to an 18.3% default rate ($104,462,800 volume and 1,701 defaults). This conclusion gives clear justification to restrict lower-tier loan approvals to save company capital.

---

# Project 3: Healthcare Clinical Throughput & Capacity App

# 1. The Business Problem
Hospital administrators were dealing with severe processing bottlenecks, unquantified patient wait times, and formatting errors inside their patient electronic records. They needed a live-connected dashboard to track patient volumes, find exactly which departments were causing severe delays, and investigate why patient satisfaction scores were dropping.

# 2. The Technical Solution
I managed a database of over 9,200 patient records using MySQL and Power BI. To fix broken text strings, I joined separate date and time columns together so we could calculate true wait times. I used SQL `CAST` rules to stop numbers stored as text from sorting alphabetically. In Power Query, I cleaned up database typos where gender names were corrupted and swapped text flags into binary numbers (1s and 0s) to make calculations faster. I then hooked Power BI directly to the database to create a live capacity app.

# 3. The Data Insights & Conclusions
To check for 30 day patient readmissions, I ran an audit query to look for repeating patient IDs. The query returned exactly zero rows. This was an empirical discovery: every single record belongs to a unique patient who only visited the hospital once. Because a readmission calculation mathematically requires repeating records, this proved a readmission metric was impossible to calculate, saving hours of work and shifting our focus to actual bottlenecks. 

The capacity charts revealed a major operational inversion, while the General Practise department  handles the highest overall patient volume,the Neurology department is the primary bottleneck, causing the worst average wait times. Finally, the wait-time matrix isolated the single worst patient delay at exactly 60 minutes. When mapping this against demographics, the chart showed that male and female patients have nearly identical average wait times. This gives stakeholders clear proof that resources are used fairly and that there is zero demographic bias in how patient care is delivered.
