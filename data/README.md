# data/

The eight CSVs this repo needs are **not committed here**. They are the public Olist Brazilian e-commerce dataset:

**https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce**

Kaggle needs a free account to download. The dataset is licensed CC BY-NC-SA 4.0.

## What to put in this folder

Download the dataset, unzip it, and copy the eight files below into this folder under the names in the left column. The names match the table names used in `Olist E-commerce.sql` and `setup_olistmart.sql`, so nothing else needs renaming.

| Name in this folder | Name in the Kaggle download | Rows |
| --- | --- | --- |
| `Orders.csv` | `olist_orders_dataset.csv` | 99,441 |
| `Order_Items.csv` | `olist_order_items_dataset.csv` | 112,650 |
| `Customers.csv` | `olist_customers_dataset.csv` | 99,441 |
| `Order_Payments.csv` | `olist_order_payments_dataset.csv` | 103,886 |
| `Order_Reviews.csv` | `olist_order_reviews_dataset.csv` | 99,224 |
| `Products.csv` | `olist_products_dataset.csv` | 32,951 |
| `Sellers.csv` | `olist_sellers_dataset.csv` | 3,095 |
| `Product_Category_Name_Translation.csv` | `product_category_name_translation.csv` | 71 |

The ninth file in the Kaggle download, `olist_geolocation_dataset.csv`, is not used by the notebook or the SQL.

## Two things to know about the files

- They are UTF-8 and every field is quoted. `Order_Reviews.csv` has review comments with commas and line breaks inside the quotes, so it has more physical lines than it has rows. Read it with a real CSV parser (`pd.read_csv`, `BULK INSERT ... FORMAT = 'CSV'`), not with a text split.
- The row counts above are the published dataset's. If you get fewer rows after loading, quoting or the row terminator is the usual cause. `setup_olistmart.sql` ends with a check that compares loaded counts against these numbers.

## After the files are here

- Notebook: open `Olist E-commerce.ipynb` from the repo root and run it. It reads from `data/` relative to itself.
- SQL: point `@data_folder` in `setup_olistmart.sql` at the folder holding the CSVs, then run that script, then `Olist E-commerce.sql`.
