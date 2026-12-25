CREATE TABLE Suppliers3 AS
SELECT
Supplier_ID,
Supplier_Name,
Supplier_OnTime_Pct
FROM inventory_management_e_grocery_inventorydata
;

SET SQL_SAFE_UPDATES = 0;

UPDATE inventory_management_e_grocery_inventorydata
SET Supplier_OnTime_Pct = REPLACE(REPLACE(Supplier_OnTime_Pct, '%', ''), ',', '.');

SET SQL_SAFE_UPDATES = 1;

INSERT INTO Suppliers3
SELECT DISTINCT Supplier_ID, Supplier_Name, Supplier_OnTime_Pct FROM inventory_management_e_grocery_inventorydata;

SELECT *
FROM Suppliers3;

CREATE TABLE Warehouses AS
SELECT
Warehouse_ID,
Warehouse_Location
FROM inventory_management_e_grocery_inventorydata;

INSERT INTO Warehouses
SELECT DISTINCT Warehouse_ID, Warehouse_Location FROM inventory_management_e_grocery_inventorydata;

CREATE TABLE Products AS 
SELECT
SKU_ID,
SKU_Name,
Category,
ABC_Class,
Unit_Cost_USD,
Reorder_Point,
Safety_Stock
FROM inventory_management_e_grocery_inventorydata;

INSERT INTO Products
SELECT
SKU_ID,SKU_Name,Category, ABC_Class, Unit_Cost_USD,Reorder_Point, Safety_Stock FROM inventory_management_e_grocery_inventorydata;

CREATE TABLE Stock AS
SELECT
Batch_ID,
SKU_ID,
Supplier_ID,
Warehouse_ID,
Quantity_on_Hand,
Quantity_Reserved,
Lead_Time_Days,
Expiry_Date,
Inventory_Status
FROM inventory_management_e_grocery_inventorydata;

INSERT INTO Stock
SELECT 
Batch_ID,SKU_ID,Supplier_ID,Warehouse_ID,Quantity_On_Hand,Quantity_Reserved,Lead_Time_Days,Expiry_Date,Inventory_Status FROM inventory_management_e_grocery_inventorydata;

SELECT p.SKU_ID, p.SKU_Name, p.Reorder_Point
FROM Products p
JOIN (
SELECT SKU_ID, SUM(Quantity_On_Hand) AS Total_Stock
FROM Stock
GROUP BY SKU_ID) s
ON p.SKU_ID = s.SKU_ID
WHERE s.Total_Stock < p.Reorder_Point;

SELECT P.Category, p.SKU_Name, s.Supplier_Name, st.Lead_Time_Days, s.Supplier_OnTime_pct
FROM Stock st
JOIN Products p ON st.SKU_ID = p.SKU_ID
JOIN Suppliers3 s ON st.Supplier_ID = s.Supplier_ID
WHERE st.Lead_Time_Days =(
SELECT MIN(st_.Lead_Time_Days) FROM Stock st_ WHERE st_.SKU_ID = st.SKU_ID)
ORDER BY s.Supplier_OnTime_pct DESC;

CREATE VIEW View_Low_Stock_Alert01 AS
SELECT
p.SKU_ID, p.SKU_Name, p.Category, w.Warehouse_Location, st.Quantity_On_Hand,p.Reorder_Point, p.Safety_Stock, s.Supplier_Name, st.Lead_Time_Days
FROM Stock st
JOIN Products p ON st.SKU_ID = p.SKU_ID
JOIN Warehouses w ON st.Warehouse_ID = w.Warehouse_ID
JOIN Suppliers3 s ON st.Supplier_ID = s.Supplier_ID
WHERE st.Quantity_On_Hand <= p.Reorder_Point;

SELECT *
FROM View_Low_Stock_Alert01;

SELECT *
FROM View_Low_Stock_Alert;
SELECT COUNT(*)
FROM Stock;

SELECT *
FROM Products;

SELECT *
FROM Suppliers3
