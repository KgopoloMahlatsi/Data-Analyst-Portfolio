/*
======================================================================
PORTFOLIO PROJECT: Retail Data Warehouse Analysis
PROBLEM 1: Customer Retention & Churn Risk Analysis

BUSINESS SCENARIO:
The marketing team wants to launch a re-engagement campaign. 
They need to identify high-value customers who have not made a 
purchase in the last 90 days, compared against the company's 
overall average purchase frequency.
======================================================================
*/


with customer_metrics as
(
select c.customer_id, sum(qty * price) as total_spent, count(distinct o.order_id) as Total_orders, 
datediff((select max(order_date) from orders), max(o.order_date)) AS days_since_last_purchase

from customers c
inner join orders o
	on c.customer_id = o.customer_id
inner join order_items oi
	on o.order_id = oi.order_id
Group by c.customer_id
    )


select *
from customer_metrics
Where days_since_last_purchase > 90 
and total_spent > (select avg(total_spent) from customer_metrics);




/*
======================================================================
PROBLEM 2: Promotion ROI & Revenue Cannibalization

BUSINESS SCENARIO:
Management suspects that recent promotional discounts are cutting 
into profit margins without driving enough incremental volume. 
They need to see which promotions actually increased net profit 
versus those where product costs ate up the revenue.
======================================================================
*/

Select * from orders;
Select * from order_items;
Select * from products;
Select * from promotions;


with promotion_roi as
(
select 
case
	when o.promotion_id is null then 'Regular Sale (No Promo)'
		else cast(o.promotion_id as char)
	end as promotion_identifier,
        ifnull(p.discount, 0) as discount_applied,
sum(oi.qty * oi.price) as total_revenue, sum(oi.qty * prod.price)as cost, 
((sum(oi.qty * oi.price) - sum(oi.qty * prod.price)) / nullif(sum(oi.qty * oi.price), 0)) * 100 as net_profit_margin
from orders o
left join order_items oi
	on o.order_id = oi.order_id
left join promotions p
	on o.promotion_id = p.promotion_id
left join products prod
	on prod.product_id = oi.product_id
group by o.promotion_id, p.discount
)

select  promotion_identifier,discount_applied,total_revenue,cost,net_profit_margin
,dense_rank() over (order by net_profit_margin desc) as profitability_rank
from promotion_roi;



/*
======================================================================
 PROBLEM 3: Supply Chain Risk & Fulfillment Status Audit 
 
 BUSINESS SCENARIO:
 The operations team wants to identify geographical risks in the supply 
 chain. They need to analyze how product returns and failed shipment 
 statuses correlate with the country of origin of their suppliers.
-- ======================================================================
*/

SELECT s.country as supplier_country, 
ifnull(ship.`status`, 'Unshipped / Processing') as shipment_status,                     
count(oi.order_item_id) as total_items_shipped,
count(r.return_id) as total_items_returned,
(count(r.return_id) / nullif(count(oi.order_item_id), 0)) * 100 as return_rate_pct,
dense_rank() over (order by (count(r.return_id) / nullif(count(oi.order_item_id), 0)) desc) as supply_risk_rank

from orders o
inner join order_items oi 
	on o.order_id = oi.order_id
inner join products p 
	on oi.product_id = p.product_id
inner join suppliers s 
	on p.supplier_id = s.supplier_id
left join shipments ship 
	on o.order_id = ship.order_id
left join returns r 
	on oi.order_item_id = r.order_item_id 
group by s.country, ship.status
order by return_rate_pct desc;
    



SELECT 
    MIN(order_date) AS data_start_date,
    MAX(order_date) AS data_end_date,
    date(MAX(order_date)) AS exact_end_year
FROM orders;






























































































































