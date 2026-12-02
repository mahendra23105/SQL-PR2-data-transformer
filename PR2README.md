# Data Transformer — SQL Server Project

> A Corporate Data Analysis System built with Microsoft SQL Server (SSMS).  
> The project demonstrates relational joins, subqueries, date and string functions, conditional logic, and window functions.

## 1. Project objective

The **Data Transformer** project develops practical SQL skills by transforming raw relational data into useful information for reporting and analysis.

The database contains three business areas:

- **Customer Information Management** — customer identity and registration details.
- **Sales Transaction Processing** — orders, dates, and transaction values.
- **Employee Performance Data** — employee departments, joining dates, and salaries.

## 2. Technology

| Component | Technology |
|---|---|
| Database | Microsoft SQL Server |
| Query environment | SQL Server Management Studio (SSMS) |
| Query language | T-SQL |
| Documentation diagrams | Mermaid |
| Reporting outputs | SQL result sets; optional Power BI / Excel |

## 3. Repository structure

```text
Data-Transformer/
│
├── DataTransformer.sql     # Database, sample data, all 17 tasks, report queries
└── README.md                # Project documentation, diagrams, assumptions
```

## 4. System architecture

The SQL script creates and populates the relational database. T-SQL queries then join and transform the data into reporting datasets. Those result sets can be consumed in SSMS, Excel, or Power BI.

```mermaid
flowchart TD
    A["Sample business data"] --> B["SQL Server database"]
    B --> C["Customers table"]
    B --> D["Orders table"]
    B --> E["Employees table"]
    C --> F["T-SQL analysis layer"]
    D --> F
    E --> F
    F --> G["Joins and subqueries"]
    F --> H["Date and string transformations"]
    F --> I["CASE and window functions"]
    G --> J["Reporting result sets"]
    H --> J
    I --> J
    J --> K["SSMS / Excel / Power BI"]
```

## 5. Database design

### Entity relationship diagram

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places

    CUSTOMERS {
        int CustomerID PK
        varchar FirstName
        varchar LastName
        varchar Email
        date RegistrationDate
    }

    ORDERS {
        int OrderID PK
        int CustomerID FK
        date OrderDate
        decimal TotalAmount
    }

    EMPLOYEES {
        int EmployeeID PK
        varchar FirstName
        varchar LastName
        varchar Department
        date HireDate
        decimal Salary
    }
```

**Relationship:** One customer can place many orders. Each order belongs to one customer. The `CustomerID` foreign key in `Orders` references `Customers.CustomerID`.

`Employees` is a separate dataset in this assignment; no employee-to-order relationship was specified.

### Table summary

| Table | Primary key | Purpose |
|---|---|---|
| Customers | CustomerID | Stores customer profile and registration information |
| Orders | OrderID | Stores customer transactions and order amounts |
| Employees | EmployeeID | Stores employee and salary information |

## 6. Query solutions — all 17 tasks

The complete executable solutions are in `DataTransformer.sql`. Run the script from top to bottom.

| No. | Task | SQL concepts |
|---:|---|---|
| 1 | Retrieve orders with customer details | `INNER JOIN` |
| 2 | Retrieve all customers and their orders, if any | `LEFT JOIN` |
| 3 | Retrieve all orders and their matching customers, if any | `RIGHT JOIN` |
| 4 | Retrieve all customers and all orders | `FULL OUTER JOIN` |
| 5 | Customers whose total order value exceeds average order value | `GROUP BY`, `SUM`, subquery, CTE |
| 6 | Employees earning above average salary | `AVG`, subquery |
| 7 | Extract year and month from order date | `YEAR`, `MONTH`, `DATENAME` |
| 8 | Calculate days between order date and current date | `DATEDIFF`, `GETDATE`, `CAST` |
| 9 | Format order date as `DD-MMM-YYYY` | `FORMAT` |
| 10 | Create employee full name | `CONCAT` |
| 11 | Replace `John` with `Jonathan` | `REPLACE` |
| 12 | Change first and last name casing | `UPPER`, `LOWER` |
| 13 | Trim email whitespace | `TRIM` |
| 14 | Calculate cumulative order value | `SUM() OVER` |
| 15 | Rank orders by amount | `RANK() OVER` |
| 16 | Calculate discount percentage and amount | `CASE` |
| 17 | Categorize employee salaries | `CASE` |

### Important SQL notes

- `LEFT JOIN` keeps every row from the left table, even if no matching order exists.
- `RIGHT JOIN` keeps every row from the right table. In task 3, `Orders` is on the right so every order is retained, as requested.
- `FULL OUTER JOIN` keeps matching and non-matching rows from both sides.
- `DATEDIFF(DAY, OrderDate, CAST(GETDATE() AS DATE))` returns the number of day boundaries between the two dates.
- `RANK()` assigns the same rank to tied values and may skip the next rank.
- The running-total query uses `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` to make the cumulative calculation explicit.
- `FORMAT()` is convenient for display formatting. For large-scale production queries, consider formatting dates in the reporting layer instead.

## 7. Assumptions and sample-data notes

The assignment does not define exact salary bands or the detailed meaning of the customer-average comparison. The following assumptions are used and documented in the SQL script:

| Item | Assumption |
|---|---|
| High salary | Salary >= 60,000 |
| Medium salary | Salary >= 40,000 and < 60,000 |
| Low salary | Salary < 40,000 |
| Discount tier 1 | Order amount > 1,000 → 10% |
| Discount tier 2 | Order amount > 500 → 5% |
| Discount tier 3 | Otherwise → 0% |
| Customer comparison | Customer's total order value is compared with the average value of an individual order |

The two customer records, two order records, and two employee records from the assignment are included unchanged. Additional demonstration records are clearly separated in the SQL script. They make it possible to see a customer with no orders and to test more meaningful rankings and discount tiers.

The `Orders` table has a foreign key to `Customers`, so an order without a valid customer cannot be inserted while that constraint is active.

## 8. Data visualization and reporting

The SQL script includes three optional reporting queries at the end. They return clean datasets that can be used to build charts in Excel or Power BI.

### A. Revenue by customer

Using the demonstration dataset:

| Customer | Total order value |
|---|---:|
| John Doe | 1,850.50 |
| Jane Smith | 950.75 |
| **Total** | **2,801.25** |

```mermaid
xychart-beta
    title "Revenue by customer"
    x-axis ["John Doe", "Jane Smith"]
    y-axis "Revenue" 0 --> 2000
    bar [1850.50, 950.75]
```

### B. Revenue share

```mermaid
pie showData
    title Revenue contribution by customer
    "John Doe" : 1850.50
    "Jane Smith" : 950.75
```

### C. Dashboard layout concept

A possible reporting dashboard can be arranged as follows:

| KPI cards | Example metric |
|---|---|
| Total Revenue | 2,801.25 |
| Total Orders | 5 |
| Total Customers | 3 |
| Total Employees | 3 |

| Visualization | Business question |
|---|---|
| Bar chart — revenue by customer | Which customer contributes the most revenue? |
| Line chart — monthly revenue | How does revenue change over time? |
| Donut chart — revenue share | What is each customer's contribution? |
| Bar chart — average salary by department | How do department salary averages compare? |

The figures above are based on the included demonstration records, not additional records from the assignment. The SQL reporting queries calculate the actual results from the database when executed.

## 9. How to run the project

1. Open **SQL Server Management Studio (SSMS)**.
2. Connect to your SQL Server instance.
3. Select or create a practice database.
4. Open `DataTransformer.sql`.
5. Execute the complete script using **Execute (F5)**.
6. Review the result grids for each of the 17 tasks.
7. Run the optional reporting queries at the end to obtain chart-ready data.

> The script drops and recreates the three project tables. Run it only in a practice database, not in a database containing data you need to keep.

## 10. Learning outcomes

After completing this project, the student will have practiced:

- Designing related SQL Server tables with primary and foreign keys.
- Combining data from multiple tables using four join types.
- Filtering grouped data using aggregate functions and subqueries.
- Working with date and string manipulation functions.
- Applying business rules using `CASE`.
- Calculating running totals and rankings with window functions.
- Preparing SQL result sets for visualization and reporting.

## 11. Future improvements

- Add more realistic customer, order, and employee records.
- Create SQL views for frequently used reports.
- Add stored procedures for reusable analysis.
- Add indexes and compare query performance.
- Connect the reporting datasets to Power BI and create an interactive dashboard.

## 12. Author

**Project:** Data Transformer  
**Database:** Microsoft SQL Server  
**Focus:** SQL querying, data transformation, and reporting

---

*This project is intended for learning and demonstration. Review the assumptions and test the queries in your own SQL Server environment before using the results for business decisions.*
