"""
Retail Sales BI Pipeline -- ETL Script
Author : Viswas Kalyanam
GitHub : https://github.com/vishu3883

Steps:
    1. Extract   -- Load raw CSVs
    2. Transform -- Validate, cleanse, enrich, build DateKey
    3. Load      -- Write cleaned output to data/transformed/
"""

import pandas as pd
import os
import logging

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")
log = logging.getLogger(__name__)

DATA_DIR   = os.path.join(os.path.dirname(__file__), "../data")
OUTPUT_DIR = os.path.join(os.path.dirname(__file__), "../data/transformed")
os.makedirs(OUTPUT_DIR, exist_ok=True)


# ── STEP 1: EXTRACT ────────────────────────────────────────────────────────
def extract():
    log.info("EXTRACT: Loading source files...")
    sales     = pd.read_csv(f"{DATA_DIR}/fact_sales.csv")
    products  = pd.read_csv(f"{DATA_DIR}/dim_products.csv")
    customers = pd.read_csv(f"{DATA_DIR}/dim_customers.csv")
    log.info(f"  {len(sales)} sales | {len(products)} products | {len(customers)} customers")
    return sales, products, customers


# ── STEP 2: TRANSFORM ──────────────────────────────────────────────────────
def build_date_dim(dates):
    unique = pd.to_datetime(dates).dt.normalize().unique()
    rows = []
    for d in sorted(unique):
        rows.append({
            "DateKey"  : int(d.strftime("%Y%m%d")),
            "FullDate" : d.strftime("%Y-%m-%d"),
            "Year"     : d.year,
            "Quarter"  : d.quarter,
            "Month"    : d.month,
            "MonthName": d.strftime("%B"),
            "Week"     : int(d.strftime("%U")),
            "DayOfWeek": d.strftime("%A"),
            "IsWeekend": int(d.weekday() >= 5)
        })
    return pd.DataFrame(rows)


def transform(sales, products, customers):
    log.info("TRANSFORM: Cleaning and enriching data...")

    # Remove invalid rows
    sales = sales[sales["TotalRevenue"] > 0]
    sales = sales[sales["Quantity"] > 0]
    sales = sales.dropna(subset=["ProductID", "CustomerID"])

    # Strip whitespace from text columns
    for df in [sales, products, customers]:
        for col in df.select_dtypes("object").columns:
            df[col] = df[col].str.strip()

    # Add DateKey column
    sales["OrderDate"] = pd.to_datetime(sales["OrderDate"])
    sales["DateKey"]   = sales["OrderDate"].dt.strftime("%Y%m%d").astype(int)

    # Add GrossMargin column
    cost_map = products.set_index("ProductID")["UnitCost"]
    sales["GrossMargin"] = (
        sales["TotalRevenue"] - sales["Quantity"] * sales["ProductID"].map(cost_map)
    ).round(2)

    # Flag returns
    sales["IsReturn"] = (sales["Status"] == "Returned").astype(int)

    # Build date dimension table
    dim_date = build_date_dim(sales["OrderDate"])

    log.info(f"  {len(sales)} clean rows | {len(dim_date)} unique dates")
    return sales, products, customers, dim_date


# ── STEP 3: LOAD ───────────────────────────────────────────────────────────
def load(sales, products, customers, dim_date):
    log.info("LOAD: Writing output files...")
    sales.to_csv(     f"{OUTPUT_DIR}/fact_sales_clean.csv",    index=False)
    products.to_csv(  f"{OUTPUT_DIR}/dim_products_clean.csv",  index=False)
    customers.to_csv( f"{OUTPUT_DIR}/dim_customers_clean.csv", index=False)
    dim_date.to_csv(  f"{OUTPUT_DIR}/dim_date.csv",            index=False)
    log.info("  Done -- files saved in data/transformed/")


# ── MAIN ───────────────────────────────────────────────────────────────────
if __name__ == "__main__":
    log.info("=== Retail Sales ETL Pipeline START ===")
    sales, products, customers = extract()
    sales, products, customers, dim_date = transform(sales, products, customers)
    load(sales, products, customers, dim_date)
    log.info("=== Pipeline COMPLETE ===")