--create table 1 named warehouses
create table warehouses(
warehouse_id varchar(50),
warehouse_name	varchar(100) ,
city	varchar(100),
warehouse_type	varchar(100),
storage_capacity_units numeric(10,2),
region varchar(50),
opened_date date);
select * from warehouses;

--second table is suppliers
create table suppliers(
supplier_id varchar(100),
supplier_name varchar(100),	
city varchar(100),
supplier_category varchar(100),
reliability_rating numeric(10,2),
contract_since date);
select * from suppliers;

--3rd table named vehicles
create table vehicles(
vehicle_id varchar(100),	
vehicle_type varchar(100),
fuel_type varchar(100),
max_payload_kg numeric(10,2),
depot_warehouse_id varchar(50),
last_service_date date,
is_active varchar(50)
);
select * from vehicles;

--4th table named 
create table purchase_orders(
po_id varchar(50),
warehouse_id varchar(100),
supplier_id varchar(100),
order_date date,
product_category varchar(100),
order_priority varchar(100),
quantity_ordered integer,
total_cost numeric(10,2)
);
select * from purchase_orders;

--5th table named staff
create table staff(
staff_id varchar(50),
staff_name varchar(100),
hire_date date,
rating numeric(10,2),
employment_type varchar(100),
is_active varchar(50)
);
select * from staff;

--6th table named shipments
create table shipments(
shipment_id varchar(50),
po_id varchar(50),
staff_id varchar(50),
vehicle_id varchar(50),
dispatch_date date,
arrival_date date,
status varchar(100),
shipment_attempt smallint,
distance_km numeric(10,2),
transit_duration_hrs smallint
);
select * from shipments;


---Sprint 3: Basic Analysis / Data Exploration
--1. What is the total number of warehouses?
select count(*) from warehouses;
--2. What is the total number of purchase orders?
select count(*) from purchase_orders;
--3. What is the total number of shipments?
select count(*) from shipments;
--4. What are the different product categories ordered?
select product_category from purchase_orders;
--5. How many staff members are currently active?
select count(is_active) from staff where is_active = 'Yes';
--6. What are the different vehicle types in the fleet?
select vehicle_type from vehicles where vehicle_type = 'fleet';
--7. What is the total cost of all purchase orders?
select sum(total_cost) from purchase_orders;
--8. What is the average quantity ordered per purchase order?
select avg(quantity_ordered) from purchase_orders;


--sprint 4
--4.1 Understand Purchase Order Demand
--Compare the number of purchase orders across warehouses.
select w.city,count(p.po_id) from warehouses w
join purchase_orders p on w.warehouse_id=p.warehouse_id group by w.city;

--Compare purchase orders across different suppliers and supplier categories.
select s.supplier_category,count(p.po_id) from suppliers s 
join purchase_orders p on s.supplier_id=s.supplier_id group by s.supplier_category;

--Compare purchase orders based on order priority.
select order_priority,count(*) from purchase_orders group by order_priority;

--Examine how order volume changes over time.
select DATE_TRUNC('month',order_date) as order_month,count(*) from purchase_orders group by DATE_TRUNC('month',order_date) order by order_month;

--Look at order cost across different product categories.
select product_category,sum(total_cost) as total_cost from purchase_orders group by product_category;
select * from staff;
select * from purchase_orders;
select * from warehouses;

--4.2 Understand Warehouse Ordering Behaviour
--Compare warehouses based on the number of purchase orders they raise.
select w.warehouse_name,count(p.po_id) as no_of_porders from warehouses w
join purchase_orders p on w.warehouse_id=p.warehouse_id group by w.warehouse_name order by count(p.po_id);
--Identify warehouses with higher total order cost.
select w.warehouse_name,sum(p.total_cost) as total_cost from warehouses w
join purchase_orders p on w.warehouse_id = p.warehouse_id group by w.warehouse_name order by sum(p.total_cost) desc limit 1;
--Compare warehouse ordering activity across regions.
select w.region,count(p.po_id) as act_reg from warehouses w
join purchase_orders p on w.warehouse_id=p.warehouse_id group by w.region;
--Look at differences between warehouse types (Regional, Local, Distribution Center).
select w.warehouse_type,count(p.po_id) from warehouses w 
join purchase_orders p on w.warehouse_id=p.warehouse_id group by w.warehouse_type order by count(p.po_id) desc;
--highest no_of purchase_order is Regional type
--medium no_of purchase_order is local
--lowest no_of purchase_order is distribution center

--Examine warehouse ordering patterns over time.
SELECT w.warehouse_name, EXTRACT(MONTH FROM p.order_date) AS order_month,
COUNT(p.po_id) AS total_purchase_orders
FROM warehouses w
JOIN purchase_orders p
ON w.warehouse_id = p.warehouse_id
GROUP BY w.warehouse_name, EXTRACT(MONTH FROM p.order_date)
ORDER BY order_month;
select * from warehouses;
select * from shipments;
select * from purchase_orders;
--4.3 Evaluate Shipment Performance
--Compare shipment outcomes across different suppliers (supplier information is on the purchase_orders table, so you will need to connect purchase_orders and shipments).
select s.status,count(p.po_id) from shipments s
join purchase_orders p on s.po_id=p.po_id group by s.status order by count(p.po_id) desc;
--Examine transit duration.
select s.transit_duration_hrs, count(p.po_id) as total_shipments from shipments s 
join purchase_orders p on s.po_id=p.po_id group by s.transit_duration_hrs order by total_shipments desc;
--Compare shipment outcomes by status (Delivered, Delayed, Damaged, In-Transit) — these are not a simple success/failure split, so consider what each status actually represents
select status,count(*) as order_status from shipments group by status order by order_status desc;
--Identify warehouses with higher order activity or poorer shipment outcomes.
select w.warehouse_name,s.status,count(p.po_id) as total_shipment from warehouses w
join purchase_orders p on w.warehouse_id=p.warehouse_id
join shipments s on p.po_id=s.po_id
group by w.warehouse_name,s.status order by w.warehouse_name;
--Compare shipment performance over time.
select DATE_TRUNC('month', dispatch_date) as shipment_month,status,
count(shipment_id) as total_shipments
from shipments
group by DATE_TRUNC('month', dispatch_date),status
order by shipment_month, status;
--4.4 Understand Staff and Vehicle Performance
--1.Compare the number of shipments handled by staff members.
select s.staff_name,count(sh.shipment_id) from shipments sh
join staff s on s.staff_id=sh.staff_id group by s.staff_name;
select * from staff;
select * from shipments;
--2.Compare staff performance across shipment outcomes.
select s.staff_name,count(s.rating) from shipments sh
join staff s on s.staff_id=sh.staff_id group by s.staff_name;
--3.Examine transit duration across staff members.
select s.staff_name,avg(sh.transit_duration_hrs) from shipments sh
join staff s on s.staff_id=sh.staff_id group by s.staff_name;
--4.Compare vehicle usage across different vehicle types.
select vehicle_type,count(max_payload_k )from vehicles group by vehicle_type;
--5.Look at shipment performance across different vehicles.
SELECT v.vehicle_type,s.status,
COUNT(s.status) AS total_shipments
FROM vehicles v
JOIN shipments s
ON v.vehicle_id = s.vehicle_id
GROUP BY v.vehicle_type, s.status
ORDER BY v.vehicle_type;
--4.5 Identify Shipment Problems
--1.Examine which purchase orders required multiple shipment attempts before succeeding.
select * from shipments s
join purchase_orders p on s.po_id=p.po_id where shipment_attempt>1;
select * from purchase_orders;
--2. Identify common shipment statuses and problem patterns.
SELECT status,COUNT(*) AS total_shipments
FROM shipments
GROUP BY status
ORDER BY total_shipments DESC;
--3.Compare shipment performance for orders with multiple attempts.
SELECT po.po_id,s.shipment_attempt,s.status
FROM purchase_orders po
JOIN shipments s
ON po.po_id = s.po_id
WHERE s.shipment_attempt > 1
ORDER BY s.po_id;
--4.Examine whether certain warehouses or suppliers experience more shipment problems.
SELECT w.warehouse_id,
COUNT(s.shipment_id) AS problem_shipments
FROM warehouses w
JOIN purchase_orders po
ON w.warehouse_id = po.warehouse_id
JOIN shipments s
ON po.po_id = s.po_id
WHERE s.status = 'Failed'
GROUP BY w.warehouse_id
ORDER BY problem_shipments DESC;