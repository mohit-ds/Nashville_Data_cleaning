# Nashville Housing Data Cleaning (SQL)

## Project Overview

This project focuses on cleaning and transforming the Nashville Housing dataset using PostgreSQL.

The goal was to improve data quality, standardize formats, handle missing values, remove duplicates, and prepare the dataset for analysis and visualization.

## Tools Used

- PostgreSQL
- DBeaver
- SQL

---

## Dataset

The dataset contains Nashville housing sales information including:

- Property details
- Owner information
- Sale dates
- Sale prices
- Land details

---

# Data Cleaning Steps

## 1. Standardizing Date Format

The original `SaleDate` column was stored as VARCHAR.

Example:

```
April 9, 2013
```

Converted into PostgreSQL DATE format:

```
2013-04-09
```

Using:

- `TO_DATE()`
- `ALTER COLUMN TYPE`

---

## 2. Handling Missing Property Addresses

Identified records where `PropertyAddress` was NULL.

Used a self join on `ParcelID` to find matching records with available addresses.

Applied:

- Self Join
- COALESCE()
- UPDATE

---

## 3. Splitting Address Columns

Separated combined address fields into multiple columns.

Before:

```
1116 CAMPBELL RD, GOODLETTSVILLE
```

After:

| Address | City |
|---|---|
|1116 CAMPBELL RD|GOODLETTSVILLE|

Functions used:

- SUBSTRING()
- POSITION()
- SPLIT_PART()
- TRIM()

---

## 4. Splitting Owner Address

Separated:

```
Address, City, State
```

into individual columns.

Created:

- owner_split_address
- owner_split_city
- owner_split_state

---

## 5. Standardizing Sold As Vacant Values

Original values:

```
Y
N
```

Converted into:

```
Yes
No
```

Using:

- CASE statement
- UPDATE

---

## 6. Removing Duplicate Records

Duplicates were identified using:

- ROW_NUMBER()
- PARTITION BY

Duplicate criteria:

- Parcel ID
- Property Address
- Sale Date
- Legal Reference

Kept the first record and removed duplicates.

---

# SQL Concepts Used

- SELECT statements
- UPDATE statements
- ALTER TABLE
- CASE WHEN
- COALESCE
- Self Joins
- CTEs
- Window Functions
- ROW_NUMBER()
- String Functions

---

# Project Screenshots

![After Cleaning](/images/sc)


---

# Conclusion

This project demonstrates practical SQL data cleaning techniques used to transform raw datasets into analysis-ready data.

The cleaned dataset can be used for reporting, visualization, and further analysis.