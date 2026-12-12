# Olist E-Commerce Sales Analysis | SQL, Python & Power BI

Analysis of the public Olist Brazilian e-commerce dataset: 99,441 orders placed between September 2016 and October 2018. This repo holds the SQL that builds the analysis tables, a Python notebook for the exploratory work, and the three pages of a Power BI report built on top of them.

![Sales Performance page of the Power BI report](images/Sales%20Performance.png)

## Key findings

- **R$ 15.84M of sales** (item price plus freight) from **99,441 orders** placed by **96,096 customers**, at an average order value of **R$ 159.33**. 90.1% of orders contain a single item.
- **Delivery is what moves satisfaction.** Orders that arrived on or before the estimated date average **4.29 / 5** in reviews. Late orders average **2.57 / 5**, orders never delivered average **1.75 / 5**. Average delivery time is 12.5 days, and 7,827 of 96,476 delivered orders (8.1%) arrived late.
- **Reviews are polarised.** Average score 4.09 / 5: 57.8% five-star, but one-star reviews (11.5%) outnumber two- and three-star reviews combined (11.4%).
- **Health and beauty is the biggest category** at R$ 1.44M (9.1% of sales), ahead of watches and gifts (R$ 1.31M, 8.2%) and bed, bath and table (R$ 1.24M, 7.8%).
- **São Paulo is most of the business:** 41,746 customers (42% of all customers) and R$ 5.92M of sales (37%). Rio de Janeiro (R$ 2.13M) and Minas Gerais (R$ 1.86M) follow.
- **Credit card dominates:** 75.2% of orders and 78.3% of value. Boleto (bank slip) is 19.5% of orders but only 17.9% of value.
- **Almost nobody comes back.** 2,997 of 96,096 customers (3.1%) placed more than one order.
- **610 of 32,951 products (1.85%) have no category**, and they carry R$ 213,663 of sales (1.35%).

Every number above comes from the CSVs in `data/`; the queries are in `Olist E-commerce.sql` and the notebook, and they match the dashboard screenshots.

## What's in the repo

| File | What it is |
| --- | --- |
| `Olist E-commerce.ipynb` | Exploratory notebook: table shapes, nulls, duplicate checks, distributions, payment mix, review scores, top states. Runs on the CSVs in `data/`. |
| `Olist E-commerce.sql` | T-SQL analysis script. Profiling queries, then a `DIM_` / `FACT_` view layer, then business queries for revenue, AOV, category and state performance, delivery flags and payment mix. |
| `setup_olistmart.sql` | Creates the `OlistMart` database, its eight tables, and bulk loads them from the CSVs. Run this before the analysis script. |
| `data/` | Where the CSVs go. They are not committed. See `data/README.md` for the download link and the file names. |
| `images/` | Screenshots of the three Power BI report pages. |

## The data

The [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle, licensed CC BY-NC-SA 4.0. It covers 99,441 orders from 4 September 2016 to 17 October 2018 across 73 product categories and 3,095 sellers.

Eight of the nine Kaggle files are used (the geolocation file is not). `data/README.md` lists the exact names this repo expects and the one-to-one mapping back to Kaggle's file names:

| File | Rows | Contents |
| --- | --- | --- |
| `Orders.csv` | 99,441 | Order status and the five order timestamps |
| `Order_Items.csv` | 112,650 | One row per item: price, freight, seller, product |
| `Customers.csv` | 99,441 | Customer id, unique customer id, city, state |
| `Order_Payments.csv` | 103,886 | One row per payment: type, installments, value |
| `Order_Reviews.csv` | 99,224 | Review score, comment, dates |
| `Products.csv` | 32,951 | Product attributes and category |
| `Sellers.csv` | 3,095 | Seller id, city, state |
| `Product_Category_Name_Translation.csv` | 71 | Portuguese to English category names |

## Run the notebook

Put the eight CSVs in `data/` (see `data/README.md`), then:

```
python -m pip install pandas numpy matplotlib seaborn jupyter
jupyter notebook "Olist E-commerce.ipynb"
```

The notebook reads from `data/` relative to itself, so it runs from any machine and from any folder. If a file is missing it stops with a message naming it.

## Run the SQL

The script is Microsoft SQL Server (T-SQL), written for SQL Server 2017 or later.

1. Download the CSVs and put them in one folder on the machine running SQL Server.
2. Open `setup_olistmart.sql`, set `@data_folder` to that folder, and execute. It creates `OlistMart`, the eight tables, and loads them, then prints a row count per table so you can check the load.
3. Open `Olist E-commerce.sql` and execute. It starts with `USE OlistMart;`.

If `BULK INSERT` is blocked on your server, use SSMS's Import Flat File wizard with the column types from the `CREATE TABLE` statements; the comments at the top of `setup_olistmart.sql` cover this.

## The Power BI report

Three pages, all built on the `OlistMart` tables:

- **Sales Performance**: order, revenue and AOV cards, average review score and average delivery days, revenue and orders by month, orders by status, and orders plus average review score by delivery flag.
- **Revenue and Products**: revenue by category, freight by category, and revenue against satisfaction by state.
- **Customer Intelligence**: order, revenue and customer cards, revenue by state, and revenue by payment type.

The `.pbix` file is not in this repo. The three images in `images/` are exported pages of the report, and the report file is available on request.

![Revenue and Products page](images/Revenue%20and%20Products.png)

![Customer Intelligence page](images/Customer%20intelligence.png)

## Notes on the charts and the numbers

Worth knowing before you read the screenshots:

- **The monthly chart is not a time series.** "Revenue and Orders By Month" puts the month name on the axis, so each point sums every year in the dataset. January to August are two years of orders (2017 and 2018) while September to December are mostly one year (2017 only, because the data ends on 17 October 2018 and only 16 orders fall in September 2018). That is why September and October look like a collapse: 4,305 and 4,959 orders against 8,000 to 10,800 for the other months. It is a missing-data artefact, not a drop in trade. To fix it in the report, put a year-month column on the axis instead of the month name.
- **"Orders By Month and Day" shows order status.** The bars are delivered (96.48K), shipped (1.11K), canceled (0.63K) and so on. The title says month and day; the visual is a status breakdown.
- **Amounts are Brazilian reais.** The dataset is priced in BRL and the report labels them with "$". R$ 15.84M, not US$ 15.84M.
- **Revenue here means item price plus freight.** Total payments in the payments table come to R$ 16.01M, a different measure that includes orders with no item rows.
- **Two AOVs, both right.** The dashboard's R$ 159.33 divides revenue by all 99,441 orders. The KPI query in `Olist E-commerce.sql` divides by the 98,666 orders that actually have item rows, which gives R$ 160.58.
- **The Customer Intelligence screenshot has a broken visual.** Power BI blocked the map ("Map and filled map visuals aren't enabled for your org"), so that panel is empty in the image.
- **The 610 uncategorised products are left as they are.** `Olist E-commerce.sql` contains, commented out, an experiment that reassigns them to health and beauty by price. It is not applied, and the category numbers above are from the unmodified table.

## Approach

- Profiled all eight tables first: shape, dtypes, nulls, duplicate keys, ranges. Duplicate checks are in the notebook and repeated in SQL. `Order_Payments` has 4,446 orders with more than one payment row and `Order_Reviews` has 814 repeated review ids; both are legitimate, so neither table was deduplicated at load time.
- Converted the timestamp columns, which arrive as text, and used them for delivery intervals and delivery flags.
- Reduced reviews to one row per order (the latest by creation date) before scoring, since an order can carry more than one review.
- Translated category names to English and rolled payments up to one row per order in the `DIM_Payments` view, so revenue and payment measures do not fan out.
- Checked the totals against the notebook and the report: the category and state revenue figures match to the cent, and the delivery flag counts (88,649 on time, 7,827 late, 2,965 not delivered) match the report tooltip.

## Tools

SQL Server (T-SQL), Python (pandas, matplotlib, seaborn), Power BI (Power Query, DAX).
