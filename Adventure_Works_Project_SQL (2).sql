CREATE DATABASE ADVENTUREWORKS;
Use adventureworks;

#Question 0
Create table salescombined as 
select * from factinternetsales 
UNION ALL
Select * from fact_internet_sales_new;

Select * from salescombined;

select count(*) from salescombined;


# Question 01
Create table sales_product as
select
      s.*,
      p.EnglishProductName
From salescombined s 
LEFT JOIN dimproduct p 
ON s.productkey = p.productkey;

select productkey, Englishproductname from sales_product;


# Question 02
CREATE TABLE Finaltable AS

SELECT
    s.*,

    CONCAT(
        c.FirstName,' ',
        c.MiddleName,' ',
        c.LastName
    ) AS CustomerFullName,

    p.StandardCost,
    p.ListPrice

FROM sales_product s

LEFT JOIN dimcustomer c
ON s.CustomerKey = c.CustomerKey

LEFT JOIN dimproduct p
ON s.ProductKey = p.ProductKey;

select * from Finaltable;


# Question 03

CREATE TABLE sales_date AS

SELECT
    f.*,

    DATE_ADD('1899-12-30', INTERVAL OrderDate DAY) AS ConvertedDate,

    YEAR(DATE_ADD('1899-12-30', INTERVAL OrderDate DAY)) AS Year,

    MONTH(DATE_ADD('1899-12-30', INTERVAL OrderDate DAY)) AS MonthNumber,

    MONTHNAME(DATE_ADD('1899-12-30', INTERVAL OrderDate DAY)) AS MonthName,

    QUARTER(DATE_ADD('1899-12-30', INTERVAL OrderDate DAY)) AS Quarter,

    DAY(DATE_ADD('1899-12-30', INTERVAL OrderDate DAY)) AS DayOfMonth,

    DAYNAME(DATE_ADD('1899-12-30', INTERVAL OrderDate DAY)) AS WeekdayName,

    DATE_FORMAT(
        DATE_ADD('1899-12-30', INTERVAL OrderDate DAY),
        '%Y-%b'
    ) AS YearMonth,

    MONTH(DATE_ADD('1899-12-30', INTERVAL OrderDate DAY)) AS FinancialMonth,

    QUARTER(DATE_ADD('1899-12-30', INTERVAL OrderDate DAY)) AS FinancialQuarter

FROM finaltable f;

SELECT
    ConvertedDate,
    Year,
    MonthNumber,
    MonthName,
    Quarter,
    DayOfMonth,
    WeekdayName,
    YearMonth,
    FinancialMonth,
    FinancialQuarter

FROM sales_date
LIMIT 20;


# Question 04 

CREATE TABLE sales_amount AS

SELECT
    s.*,

    (OrderQuantity * UnitPrice)
    -
    ((OrderQuantity * UnitPrice) * UnitPriceDiscountPct)

    AS SalesAmount

FROM sales_date s;
# Question 4 involved calculating Sales Amount using Order Quantity, Unit Price, and Discount Percentage. 
# The dataset already contained a SalesAmount column, so the existing calculated values were verified and used for analysis.

SELECT
    OrderQuantity,
    UnitPrice,
    UnitPriceDiscountPct,
    SalesAmount

FROM sales_date
LIMIT 20;


# Question 05
CREATE TABLE production_cost AS

SELECT
    s.*,

    (OrderQuantity * StandardCost)
    AS ProductionCost

FROM sales_date s;

SELECT
    OrderQuantity,
    StandardCost,
    ProductionCost

FROM production_cost
LIMIT 20;


# Question 06
CREATE TABLE profit_table AS

SELECT
    p.*,

    (SalesAmount - ProductionCost)
    AS Profit

FROM production_cost p;

SELECT
    SalesAmount,
    ProductionCost,
    Profit

FROM profit_table
LIMIT 20;

# Question 07
CREATE TABLE profit_margin AS

SELECT
    p.*,

    ((Profit / SalesAmount) * 100)
    AS ProfitMargin

FROM profit_table p;

SELECT
    SalesAmount,
    Profit,
    ProfitMargin

FROM profit_margin
LIMIT 20;


# Question 08
CREATE TABLE yearly_sales AS

SELECT
    Year,

    SUM(SalesAmount) AS TotalSales

FROM profit_margin

GROUP BY Year;

SELECT * FROM yearly_sales;


# Question 09
CREATE TABLE monthly_sales AS

SELECT
    MonthNumber,
    MonthName,

    SUM(SalesAmount) AS TotalSales

FROM profit_margin

GROUP BY MonthNumber, MonthName

ORDER BY MonthNumber;

SELECT * FROM monthly_sales;


# Question 10
CREATE TABLE quarterly_sales AS

SELECT
    Quarter,

    SUM(SalesAmount) AS TotalSales

FROM profit_margin

GROUP BY Quarter

ORDER BY Quarter;

SELECT * FROM quarterly_sales;


# Question 11
CREATE TABLE sales_vs_cost AS

SELECT
    Year,

    SUM(SalesAmount) AS TotalSales,

    SUM(ProductionCost) AS TotalProductionCost

FROM profit_margin

GROUP BY Year

ORDER BY Year;

SELECT * FROM sales_vs_cost;


# Question 12
CREATE TABLE kpi_summary AS

SELECT

    SUM(SalesAmount) AS TotalSales,

    SUM(ProductionCost) AS TotalProductionCost,

    SUM(Profit) AS TotalProfit,

    COUNT(DISTINCT CustomerKey) AS TotalCustomers

FROM profit_margin;

SELECT * FROM kpi_summary;


# Question 13

# Region wise analysis
CREATE TABLE regional_sales AS

SELECT
    t.SalesTerritoryRegion,

    SUM(p.SalesAmount) AS TotalSales

FROM profit_margin p

LEFT JOIN dimsalesterritory t
ON p.SalesTerritoryKey = t.SalesTerritoryKey

GROUP BY t.SalesTerritoryRegion

ORDER BY TotalSales DESC;

SELECT * FROM regional_sales;

# Country-wise Sales Analysis
CREATE TABLE country_sales AS

SELECT
    t.SalesTerritoryCountry,

    SUM(p.SalesAmount) AS TotalSales

FROM profit_margin p

LEFT JOIN dimsalesterritory t
ON p.SalesTerritoryKey = t.SalesTerritoryKey

GROUP BY t.SalesTerritoryCountry

ORDER BY TotalSales DESC;

SELECT * FROM country_sales;

# Top 5 Products Analysis
CREATE TABLE top5_products AS

SELECT
    EnglishProductName,

    SUM(SalesAmount) AS TotalSales

FROM profit_margin

GROUP BY EnglishProductName

ORDER BY TotalSales DESC

LIMIT 5;

SELECT * FROM top5_products;

# Top 05 customers
CREATE TABLE top5_customers AS

SELECT
    CustomerFullName,

    SUM(SalesAmount) AS TotalSales

FROM profit_margin

GROUP BY CustomerFullName

ORDER BY TotalSales DESC

LIMIT 5;

SELECT * FROM top5_customers;

# Monthly Sales
SELECT
    MonthName,

    SUM(SalesAmount) AS TotalSales

FROM final_dashboard

GROUP BY MonthName;

# Quarterly Sales
SELECT
    Quarter,

    SUM(SalesAmount) AS TotalSales

FROM final_dashboard

GROUP BY Quarter

ORDER BY Quarter;

# Final dashboard
CREATE TABLE final_dashboard AS

SELECT

    p.*,

    t.SalesTerritoryRegion,
    t.SalesTerritoryCountry

FROM profit_margin p

LEFT JOIN dimsalesterritory t
ON p.SalesTerritoryKey = t.SalesTerritoryKey;

SELECT * 
FROM final_dashboard
LIMIT 20;
