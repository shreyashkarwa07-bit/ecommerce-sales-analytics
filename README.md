# E-Commerce Sales and Customer Analytics

An end-to-end analysis of a Brazilian online marketplace, from raw CSV files to a PostgreSQL database, SQL analysis and an interactive Power BI dashboard.

**Tools:** PostgreSQL 18, pgAdmin 4, SQL (joins, CTEs, window functions), Power BI Desktop

## Dashboard

![Dashboard overview](dashboard_overview.png.png)

![Dashboard filtered by state](dashboard_filtered.png.png)

## Business question

Where does the marketplace earn its revenue, which customers matter most, and what should the business do to grow repeat sales?

## Dataset

Brazilian E-Commerce Public Dataset by Olist, from Kaggle (about 100K orders placed between 2016 and 2018).
Source: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
Licence: CC BY-NC-SA 4.0. The raw files are not included in this repository because of their size. Download them from the link above.

Five tables were used: customers, orders, order items, products and category translation.

## Approach

1. **Load:** created five tables in PostgreSQL and imported the CSV files with pgAdmin.
2. **Clean and check data quality:**
   - removed a header row that was imported as data
   - checked for duplicate orders, customers and order items
   - checked for missing values and for order items without a matching order
   - checked the date range and logic (no delivery before purchase)
   - added primary keys
3. **Model:** built a view, `sales_clean`, covering delivered orders only. It joins orders, customers, items, products and English category names, and labels missing categories as "unknown". Revenue is item price, with freight excluded.
4. **Analyse in SQL:** monthly revenue, top categories, top states, month-over-month growth (window function), KPIs, delivery performance and RFM customer segmentation.
5. **Visualise:** loaded the views into Power BI, linked the tables on customer ID and built the dashboard.

## Key results

| Metric | Value |
|---|---|
| Total revenue (delivered orders) | R$13.22M |
| Orders | about 96K |
| Unique customers | about 93K |
| Average order value | R$137.04 |
| Repeat customers | 3.0% |
| Average delivery time | 12.5 days |
| Late deliveries | 8.1% |

**Top categories by revenue**

| Category | Revenue (R$) |
|---|---|
| Health and beauty | 1,233,131.72 |
| Watches and gifts | 1,166,176.98 |
| Bed, bath and table | 1,023,434.76 |

**Top states by revenue**

| State | Revenue (R$) |
|---|---|
| SP | 5,067,633.16 |
| RJ | 1,759,651.13 |
| MG | 1,552,481.83 |

## Insights

- **Revenue is concentrated geographically.** São Paulo (SP) alone brings in about 38% of revenue, and the top three states bring in about 63%.
- **Revenue is spread across categories.** The top three categories make up about 26% of revenue, so there is no single dependency on one product line.
- **Two customer segments drive most of the revenue.** Using RFM segmentation, Champions (31.6% of revenue) and At-risk high-value customers (30.6%) together generate about 62% of revenue.
- **The At-risk high-value group is a win-back opportunity.** These customers spent heavily but have not bought recently.
- **Very few customers return.** Only 3.0% of customers ordered more than once, which is why the Loyal segment is small.
- **Delivery is mostly on time.** Average delivery is 12.5 days, and 8.1% of orders arrived after the estimated date.

## Recommendations

1. Run a win-back campaign (discounts or reminders) aimed at the At-risk high-value segment.
2. Introduce follow-up offers and loyalty incentives after a first purchase to lift the 3.0% repeat rate.
3. Invest in marketing and logistics outside São Paulo, where demand is much lower.
4. Investigate the causes of late deliveries, starting with the slowest states and sellers.

## Data notes

- Only delivered orders are included, so cancelled orders do not count as revenue.
- 2016 has very few orders, so early month-over-month growth percentages look extreme.
- Most customers order only once, so the Loyal RFM segment is small.
- Revenue is item price in Brazilian reais (BRL); freight is excluded.

## Repository structure

```
ecommerce-sales-analytics/
├── 01_Analysis.sql          (all queries, with comments)
├── ecommerce_dashboard.pbix (Power BI dashboard)
├── sales_clean.csv          (cleaned sales data)
├── rfm_segments.csv         (RFM customer segments)
├── dashboard_overview.png.png
├── dashboard_filtered.png.png
└── README.md
```

## How to reproduce

1. Download the dataset from Kaggle and create a PostgreSQL database called `olist`.
2. Run `01_Analysis.sql` section by section (create tables, import the CSV files with Header on, then run the checks and views).
3. Export `sales_clean` and `rfm_segments` as CSV files, or use the ones in `Data/processed`.
4. Open `ecommerce_dashboard.pbix` in Power BI Desktop and refresh the data source paths if asked.

## Author

Shreyash Karwa | linkedin.com/in/shreyashkarwa
