# Power BI DAX Measures — Retail Sales Dashboard
**Author:** Viswas Kalyanam | [LinkedIn](https://www.linkedin.com/in/viswas-kalyanam) | [GitHub](https://github.com/vishu3883)

---

## Core Revenue

```dax
Total Revenue =
CALCULATE(
    SUMX(fact_sales, fact_sales[TotalRevenue]),
    fact_sales[Status] = "Completed"
)

Revenue MoM % =
VAR CurrentMonth = [Total Revenue]
VAR PrevMonth = CALCULATE([Total Revenue], DATEADD(dim_date[FullDate], -1, MONTH))
RETURN DIVIDE(CurrentMonth - PrevMonth, PrevMonth, 0)

Revenue YoY % =
VAR CurrentYear = [Total Revenue]
VAR PrevYear = CALCULATE([Total Revenue], SAMEPERIODLASTYEAR(dim_date[FullDate]))
RETURN DIVIDE(CurrentYear - PrevYear, PrevYear, 0)

Revenue 3M Rolling Avg =
CALCULATE(
    [Total Revenue],
    DATESINPERIOD(dim_date[FullDate], LASTDATE(dim_date[FullDate]), -3, MONTH)
)
```

## Units & Orders

```dax
Total Units Sold =
CALCULATE(SUM(fact_sales[Quantity]), fact_sales[Status] = "Completed")

Total Orders =
CALCULATE(COUNTROWS(fact_sales), fact_sales[Status] = "Completed")

Avg Order Value =
DIVIDE([Total Revenue], [Total Orders], 0)
```

## Returns & Discounts

```dax
Return Rate % =
VAR Returns = CALCULATE(COUNTROWS(fact_sales), fact_sales[Status] = "Returned")
VAR Total   = COUNTROWS(fact_sales)
RETURN DIVIDE(Returns, Total, 0)

Avg Discount % = AVERAGE(fact_sales[Discount])

Revenue Lost (Discounts) =
SUMX(fact_sales, fact_sales[Quantity] * fact_sales[UnitPrice] * fact_sales[Discount])
```

## Row-Level Security (RLS)

```dax
[Region] = USERPRINCIPALNAME()
```

## KPI Targets

```dax
Revenue Target = 1000000

Revenue vs Target % =
DIVIDE([Total Revenue], [Revenue Target], 0)
```