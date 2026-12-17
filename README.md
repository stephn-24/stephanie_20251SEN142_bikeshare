# Bike-Sharing Demand Analysis and Operational Decision Support System

**Student Name:** Uwakowe Stephanie  
**Student ID:** 20251SEN142  
**Course:** INSY 8311 – Database Development with PL/SQL  
**Instructor:** Eric Maniraguha  
**Academic Year:** 2026–2027

## 1. Project Overview

The Bike-Sharing Demand Analysis and Operational Decision Support System is an Oracle database application developed to analyse historical bike-sharing rental demand.

The project uses historical rental data to identify patterns and understand how factors such as time, season, weather and customer type relate to bicycle rentals.

Oracle Database AI 26ai and PL/SQL are used to store, validate and analyse the data. Oracle APEX provides an interactive dashboard for presenting analytical results and supporting operational decision-making.

## 2. Problem Statement

Bike-sharing rental demand changes depending on different factors, including the time of day, season, working days and weather conditions.

Understanding these patterns can help bike-sharing operators identify periods of high and low demand and make better operational decisions.

However, historical rental data needs to be properly organised and analysed before it can provide useful information.

This project addresses this problem through an Oracle database application that analyses historical rental records and presents meaningful insights.

## 3. Project Objectives

The main objective is to develop a database application that analyses historical bike-sharing demand and supports operational decision-making.

The specific objectives are to:

1. Design a relational database for storing bike-sharing rental information.
2. Import and validate the selected dataset.
3. Use PL/SQL to process and analyse rental records.
4. Identify rental patterns based on time, season, weather and user type.
5. Generate indicators for historical periods of high and low demand.
6. Present analytical results through an interactive dashboard.

## 4. Implemented Solution

The project was implemented using Oracle Database AI 26ai, PL/SQL and Oracle APEX.

The database stores historical bike-sharing information in related tables and provides views for analysing hourly, daily and seasonal rental demand.

PL/SQL procedures, functions, packages and triggers implement the database processing, analytical operations, demand-alert generation and auditing functionality.

The Oracle APEX application presents the analytical results through interactive KPI cards, charts, filters and a demand-alert generation feature.

## 5. Data Source

**Dataset:** Bike Sharing Dataset  
**Source:** UCI Machine Learning Repository  
**Author:** Hadi Fanaee-T  
**DOI:** 10.24432/C5W894  
**Licence:** Creative Commons Attribution 4.0 International (CC BY 4.0)

**Dataset link:** https://archive.ics.uci.edu/dataset/275/bike-sharing-dataset

The dataset contains historical daily and hourly rental information collected by the Capital Bikeshare system in Washington, D.C., during 2011 and 2012.

It includes:

- Date and hour of rental.
- Season and weather conditions.
- Holiday and working-day information.
- Temperature, humidity and wind speed.
- Casual, registered and total rental counts.

**Dataset limitation:** The dataset contains aggregated rental counts. It does not provide individual customer records, individual trip histories, station locations or real-time bicycle availability. Therefore, the project focuses on historical demand analysis.

## 6. Implemented Database Tables

The relational database includes the following tables:

| Table | Purpose |
|---|---|
| `SEASON` | Stores season information. |
| `DATE_DIM` | Stores date and calendar information. |
| `HOUR_DIM` | Stores hour-of-day information. |
| `WEATHER_SITUATION` | Stores weather categories and descriptions. |
| `HOURLY_RENTAL` | Stores hourly rental records and related measurements. |
| `DEMAND_ALERT` | Stores generated historical demand alerts. |
| `HOLIDAYS` | Stores holiday information. |
| `AUDIT_LOG` | Records selected database activities for auditing. |

The database also includes analytical views:

- `VW_HOURLY_DEMAND`
- `VW_DAILY_DEMAND`
- `VW_SEASONAL_DEMAND`

These database objects support structured storage, data integrity and historical demand analysis.

## 7. Implemented PL/SQL Features

The project uses PL/SQL to implement database processing and business rules.

The implemented features include:

- **Procedures:** Perform data processing, analytical operations and demand-alert generation.
- **Functions:** Calculate and return analytical indicators.
- **Cursors:** Retrieve and process rental information.
- **Packages:** Organise related procedures and functions, including `PKG_BIKE_ANALYTICS` and `PKG_BIKE_CLOCK`.
- **Triggers:** Enforce selected business rules and record database activities.
- **Exception Handling:** Manage errors and maintain data consistency.
- **Audit Logging:** Record selected database operations for accountability.
- **Security:** Apply database access restrictions and test protection against SQL injection.

The main business rules and data-processing logic are implemented in PL/SQL, while the APEX application provides the user interface.

## 8. Innovation: Oracle APEX Interactive Dashboard

The implemented innovation is an Oracle APEX interactive dashboard connected to the Oracle database.

The dashboard provides:

- KPI cards displaying total, casual and registered rentals.
- Charts showing hourly and seasonal rental patterns.
- Customer rental distribution.
- Filters for exploring historical rental records by date, hour, season, working day and weather.
- A configurable demand threshold.
- A Generate Alerts button that invokes the PL/SQL demand-alert procedure.
- A demand-alert region for displaying generated alert information.

The dashboard allows users to explore historical rental information and generate demand alerts using configurable criteria.

PL/SQL handles the underlying business rules and processing, while APEX provides the interactive interface.

The demand indicators are based on historical data rather than live bicycle availability.

## 9. References

1. Kim, T. S., Lee, W. K., & Sohn, S. Y. (2019). Graph convolutional network approach applied to predict hourly bike-sharing demands considering spatial, temporal, and global effects. *PLOS ONE, 14*(9), e0220782. https://doi.org/10.1371/journal.pone.0220782

2. Sathishkumar, V. E., Park, J., & Cho, Y. (2020). Using data mining techniques for bike sharing demand prediction in metropolitan city. *Computer Communications*. https://doi.org/10.1016/j.comcom.2020.02.007

3. Bean, R., Pojani, D., & Corcoran, J. (2021). How does weather affect bikeshare use? A comparative analysis of forty cities across climate zones. *Journal of Transport Geography, 95*, 103155. https://doi.org/10.1016/j.jtrangeo.2021.103155

4. National Association of City Transportation Officials. (2024). *Shared Micromobility Report: 2023*. https://nacto.org/publication/shared-micromobility-report-2023/

5. Capital Bikeshare. (n.d.). *How it works*. https://capitalbikeshare.com/how-it-works

6. Fanaee-T, H. (2013). *Bike Sharing Dataset*. UCI Machine Learning Repository. https://doi.org/10.24432/C5W894

7. Oracle. (n.d.). *PL/SQL Language Reference – Oracle AI Database 26ai*. https://docs.oracle.com/en/database/oracle/oracle-database/26/lnpls/

**GitHub Repository:** https://github.com/stephn-24/stephanie_20251SEN142_bikeshare

## Phase I – Business Process Modeling

### Selected Business Process

**Historical Bike-Sharing Demand Analysis and Reporting Process**

This process describes how historical bike-sharing data is uploaded, validated, stored, analysed and presented through an Oracle APEX dashboard.

**Purpose and Expected Outcome:** The process addresses the need to organise and analyse historical rental data to identify demand patterns. Its expected outcome is reliable historical demand information that supports operational decision-making.

### Actors and Responsibilities

1. **Data Administrator:** Manages the historical dataset and database loading process.
2. **Oracle APEX Application:** Provides the interface for displaying dashboard results and interacting with analytical features.
3. **Oracle Database and PL/SQL:** Stores and validates records, analyses rental information and generates demand indicators.
4. **Operations Manager / Analyst:** Reviews results and uses them to support operational decisions.

### Data Operations

- **CREATE:** Load historical records and generate demand indicators.
- **RETRIEVE:** Analyse rental information and retrieve dashboard results.
- **UPDATE:** Perform permitted database updates and maintain relevant records.
- **DELETE:** Perform permitted deletion operations while maintaining database integrity and audit requirements.

### Modeling Tool

- **Tool:** draw.io (diagrams.net)
- **Diagram type:** UML Activity Diagram with swimlanes.

### Published Diagram

View Bike-Sharing Business Process Diagram

### Supporting Documents

- [Business Process Diagram PDF](docs/business_process/business_process_diagram.pdf)
- [Business Process Explanation PDF](docs/business_process/business_process_explanation.pdf)