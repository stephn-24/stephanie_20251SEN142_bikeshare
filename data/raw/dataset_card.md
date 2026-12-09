# Dataset Card – Bike Sharing

## 1. Dataset Information

- **Project:** Bike-Sharing Demand Analysis and Operational Decision Support System
- **Dataset name:** Bike Sharing Dataset
- **Source:** UCI Machine Learning Repository
- **Source link:** https://archive.ics.uci.edu/dataset/275/bike-sharing-dataset
- **DOI:** https://doi.org/10.24432/C5W894
- **Creator:** Hadi Fanaee-T
- **License:** Creative Commons Attribution 4.0 International (CC BY 4.0)
- **Format:** CSV
- **Original observation period:** 2011–2012
- **Location:** Washington, D.C., USA
- **Download date:** Not recorded.

## 2. Files

| File | Records | Columns | Approximate size |
|---|---:|---:|---:|
| hour.csv | 17,379 | 17 | 1.2 MB |
| day.csv | 731 | 16 | 57 KB |
| Readme.txt | - | - | 5.5 KB |

The CSV record counts exclude header rows.

## 3. What One Record Represents

- **hour.csv:** One record represents bike rental activity for a particular date and hour.
- **day.csv:** One record represents aggregated bike rental activity for one date.
- **Readme.txt:** Describes the dataset fields and their meanings.

The dataset contains rental counts, calendar information, and weather measurements. It represents historical data, not live bicycle availability.

## 4. Data Quality Assessment

### Hourly Dataset (hour.csv)

| Check | Result |
|---|---:|
| Total records | 17,379 |
| Columns | 17 |
| Missing cells | 0 |
| Duplicate complete rows | 0 |
| Duplicate instant values | 0 |
| Duplicate date-hour combinations | 0 |
| Invalid dates | 0 |
| Distinct dates | 731 |
| Earliest date | 2011-01-01 |
| Latest date | 2012-12-31 |
| Negative rental counts | 0 |
| Rows where casual + registered differs from cnt | 0 |

### Hourly Coverage

- Dates with 24 hourly records: 655
- Dates with fewer than 24 records: 76
- Dates with more than 24 records: 0
- Missing date-hour combinations compared with a 24-hour expectation: 165

These absent hourly records are documented for investigation. They are not automatically treated as zero-rental records.

### Daily Dataset (day.csv)

| Check | Result |
|---|---:|
| Total records | 731 |
| Columns | 16 |
| Missing cells | 0 |
| Duplicate complete rows | 0 |
| Duplicate dates | 0 |
| Earliest date | 2011-01-01 |
| Latest date | 2012-12-31 |

- Hourly totals were compared with daily rental totals for all 731 dates.
- Matching dates: 731.
- Mismatches: 0.

### Additional Checks

- No invalid values were found in the tested categorical ranges.
- No negative rental counts were found.
- The relationship `casual + registered = cnt` holds for all hourly records.
- Temperature, feeling temperature, humidity, and wind speed are normalized measurements.

## 5. Important Dataset Notes

1. The original CSV files are preserved in `data/raw/` without modification.
2. The hourly and daily files represent different aggregation levels of the same activity. Their rental counts must not be added together.
3. The bundled README and current official UCI metadata have different season descriptions. This project follows the official UCI metadata:
   - 1 = Winter
   - 2 = Spring
   - 3 = Summer
   - 4 = Fall

   The bundled README instead describes the codes as 1 = Spring, 2 = Summer, 3 = Fall and 4 = Winter. This discrepancy is documented rather than silently changing the raw CSV codes.
4. The hourly dataset contains 165 absent date-hour combinations. Their meaning requires careful interpretation.
5. No personal identifying information was identified in the dataset.

## 6. Planned Use

The dataset will support historical demand analysis, reporting, and operational decision support using Oracle Database, PL/SQL, and Oracle APEX.

## 7. Citation

Fanaee-T, H. (2013). Bike Sharing [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5W894.

Dataset license: CC BY 4.0.
