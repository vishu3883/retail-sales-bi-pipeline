# Retail Sales BI Pipeline

![Python](https://img.shields.io/badge/Python-3.11-blue?logo=python)
![Power BI](https://img.shields.io/badge/Power%20BI-DAX%20%7C%20RLS-yellow?logo=powerbi)
![CI/CD](https://img.shields.io/badge/CI%2FCD-GitHub%20Actions-green?logo=githubactions)
![SQL Server](https://img.shields.io/badge/SQL%20Server-Star%20Schema-red?logo=microsoftsqlserver)

An end-to-end Business Intelligence and Data Engineering project showcasing ETL pipeline development, Star Schema modeling, SQL analytics, DAX measures, and CI/CD automation.

## Project Structure
retail-sales-bi-pipeline/
├── data/
│   ├── fact_sales.csv
│   ├── dim_products.csv
│   └── dim_customers.csv
├── sql/
│   ├── 01_create_schema.sql
│   └── 02_analytical_queries.sql
├── etl/
│   └── etl_pipeline.py
├── docs/
│   └── dax_measures.md
├── .github/workflows/
│   └── etl_ci.yml
├── requirements.txt
└── README.md

## Tech Stack

| Layer | Technology |
|---|---|
| ETL | Python, pandas |
| Data Warehouse | SQL Server, Star Schema |
| Analytics | T-SQL, Window Functions, RFM |
| Visualization | Power BI, DAX, RLS |
| CI/CD | GitHub Actions |

## Quick Start

git clone https://github.com/vishu3883/retail-sales-bi-pipeline.git
cd retail-sales-bi-pipeline
pip install -r requirements.txt
python3 etl/etl_pipeline.py

## Key Highlights

- Star Schema with fact_sales linked to dim_products, dim_customers, dim_date
- ETL Pipeline with validation, cleansing, gross margin calculation
- SQL Analytics with YoY trends, RFM segmentation, return rate analysis
- DAX Measures including MoM, YoY, 3-month rolling average and RLS
- GitHub Actions CI/CD runs ETL automatically on every push

## Author

Viswas Kalyanam — PL-300 Certified Power BI Developer

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-blue?logo=linkedin)](https://www.linkedin.com/in/viswas-kalyanam)
[![GitHub](https://img.shields.io/badge/GitHub-vishu3883-black?logo=github)](https://github.com/vishu3883)