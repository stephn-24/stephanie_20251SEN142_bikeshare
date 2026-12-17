# Bike-Sharing Demand Analysis and Operational Decision Support System

## 1. Introduction

The Bike-Sharing Demand Analysis and Operational Decision Support System is an interactive database-driven solution developed to analyze bike rental demand and support operational decision-making.

The innovation uses Oracle Database 26ai, PL/SQL, and Oracle Application Express (APEX) to transform bike-sharing rental data into meaningful information through an interactive dashboard.

It helps users understand rental patterns, compare customer groups, identify periods of high demand, and generate demand alerts based on configurable thresholds.

## 2. Innovation Objectives

The main objectives are to:

- Analyze total bike rental demand.
- Compare casual and registered customer rentals.
- Identify hourly and seasonal rental patterns.
- Allow users to filter rental information interactively.
- Generate alerts when rental demand reaches a specified threshold.
- Apply database business rules to protect operational data.
- Maintain an audit trail of permitted and denied database operations.

## 3. Main Features

### 3.1 Interactive Dashboard

The solution includes an Oracle APEX dashboard connected to the project Oracle database.

The dashboard displays three KPI cards:

| KPI | Description |
|---|---|
| Total Rentals | Total number of casual and registered rentals. |
| Casual Rentals | Total rentals made by casual customers. |
| Registered Rentals | Total rentals made by registered customers. |

The dashboard also contains three visualizations:

- Hourly Demand: Displays rental demand across the 24 hours of the day.
- Seasonal Demand: Compares total rentals across the four seasons.
- Customer Comparison: Compares casual and registered rentals.

### 3.2 Interactive Filters

Users can filter dashboard information using:

- Start date
- End date
- Hour
- Season
- Working day
- Weather condition

Dashboard regions refresh when filter selections change.

The Clear Filters button resets all selections and restores the overall dashboard figures.

### 3.3 Demand Alert Generation

The system includes a PL/SQL procedure named `PRC_GENERATE_DEMAND_ALERTS`.

It identifies hourly rental records whose combined casual and registered demand meets or exceeds a specified threshold.

Generated alerts contain:

- Rental date
- Hour
- Actual demand
- Demand threshold
- Alert level
- Alert status

The alert level is classified as `HIGH` or `VERY HIGH`, and newly generated alerts receive an `OPEN` status.

### 3.4 Business Rules and Audit Logging

The system applies database-level restrictions through PL/SQL procedures and triggers.

For example, the business-day protection rule restricts INSERT, UPDATE, and DELETE operations on weekdays and holidays.

The `PKG_BIKE_CLOCK` package supports controlled testing through a session-specific simulated date. This allows business rules to be tested without changing the actual system date.

The `PRC_LOG_AUDIT` procedure records database operations independently using an autonomous transaction. This preserves audit records even when the main transaction is rolled back.

## 4. Technology Stack

| Technology | Purpose |
|---|---|
| Oracle Database AI 26ai | Relational database and data storage |
| PL/SQL | Business logic, procedures, functions, packages, and triggers |
| Oracle APEX 26.2 | Interactive dashboard development |
| Oracle REST Data Services (ORDS) | Provides web access to Oracle APEX |
| SQL Developer | Database development and administration |
| SQLcl | Command-line database interaction |
| Git and GitHub | Source control and project collaboration |

## 5. System Architecture

The solution follows a database-driven architecture.

1. **Dataset layer:** Stores bike-sharing rental records and supporting reference data.
2. **Database layer:** Contains tables, relationships, views, and constraints.
3. **PL/SQL layer:** Implements analytical functions, demand-alert generation, business rules, and auditing.
4. **Application layer:** Oracle APEX provides the interactive dashboard.
5. **Access layer:** ORDS makes the APEX application accessible through a web browser.

The dashboard queries the actual Oracle database rather than displaying static demonstration data.

## 6. Database Components

The main database tables include:

- `HOURLY_RENTAL`
- `DATE_DIM`
- `HOUR_DIM`
- `SEASON`
- `WEATHER_SITUATION`
- `DEMAND_ALERT`
- `HOLIDAYS`
- `AUDIT_LOG`

Analytical views include:

- `VW_HOURLY_DEMAND`
- `VW_DAILY_DEMAND`
- `VW_SEASONAL_DEMAND`

The `PKG_BIKE_ANALYTICS` package provides reusable analytical functions, including average demand, peak-hour identification, and demand-level classification.

## 7. Demonstration Results

The dashboard was tested against the Oracle database.

The overall KPI results were:

| Metric | Verified Result |
|---|---:|
| Total Rentals | 3,292,679 |
| Casual Rentals | 620,017 |
| Registered Rentals | 2,672,662 |

The customer totals reconcile:

620,017 + 2,672,662 = 3,292,679.

Date filtering was also tested using 1 January 2011 through 7 January 2011:

| Metric | Result |
|---|---:|
| Total Rentals | 9,413 |
| Casual Rentals | 1,008 |
| Registered Rentals | 8,405 |

The demand-alert procedure was tested using a controlled Saturday date and a threshold of 100. It successfully generated two alerts with actual demand values of 106 and 110.

The test records were rolled back after verification, the simulated date was cleared, and the independently committed audit records were preserved.

The APEX Generate Alerts button was also tested successfully. The PL/SQL procedure executed without errors and returned zero newly generated alerts for the selected date range and demand threshold. This indicates that no hourly rental records met the configured alert-generation condition during that particular test. A zero-alert result is a valid outcome and does not indicate a system failure.

## 8. How to Run the Innovation

### Prerequisites

- Oracle Database 26ai with the project PDB and schema.
- Oracle APEX 26.2.
- Oracle REST Data Services.
- A configured APEX workspace.
- The project database objects and dataset.

### Launching the Dashboard

1. Start the Oracle Database services.
2. Ensure ORDS is running and connected to the project database.
3. Open the APEX application URL in a browser.
4. Sign in to the APEX workspace if prompted.
5. Open Application 100, **Bike-Sharing Demand Dashboard**.
6. Navigate to Page 2, **Demand Dashboard**.
7. Use the filters to explore rental demand.

### Testing Demand Alerts

The `PRC_GENERATE_DEMAND_ALERTS` procedure can be executed from SQL Developer.

The procedure accepts a start date, end date, threshold, and output parameter containing the number of alerts created.

Database business rules remain active during execution. Testing must use the controlled test-date functionality where appropriate, and test transactions must be cleaned up afterward.

## 9. Limitations

- The dashboard currently focuses on historical rental data.
- Demand alerts are generated through a database procedure rather than a continuously running real-time monitoring service.
- The alert threshold is supplied when the procedure is executed.
- The current dashboard does not provide predictive machine-learning demand forecasts.

## 10. Future Improvements

Possible improvements include:

- Predictive demand forecasting using machine learning.
- Automatic scheduled demand-alert generation.
- Interactive geographical demand visualization.
- Additional operational reports.
- User-specific dashboard access and permissions.
- Integration with live bike-sharing operational systems.

## 11. Conclusion

The project demonstrates how Oracle Database, PL/SQL, and Oracle APEX can work together to deliver an interactive decision-support solution.

By combining analytical queries, visual dashboards, configurable filters, automated demand-alert generation, business rules, and audit logging, the system transforms raw bike-sharing data into useful operational information.
