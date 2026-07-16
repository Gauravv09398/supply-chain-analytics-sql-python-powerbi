import pandas as pd
from sqlalchemy import create_engine

# --- Update the password below with your actual MySQL root password ---
DB_USER = "root"
import getpass
DB_PASSWORD = getpass.getpass("123456 ")
DB_HOST = "localhost"
DB_PORT = "3306"
DB_NAME = "supply_chain_db"

engine = create_engine(f"mysql+mysqlconnector://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}")

# --- Load cleaned CSVs ---
customers = pd.read_csv("cleaned_data/customers.csv")
products = pd.read_csv("cleaned_data/products.csv")
orders = pd.read_csv("cleaned_data/orders.csv")
order_items = pd.read_csv("cleaned_data/order_items.csv")

# --- Rename columns to match MySQL table columns (snake_case) ---
customers.columns = ["customer_id", "customer_fname", "customer_lname", "customer_segment",
                     "customer_city", "customer_state", "customer_country",
                     "customer_street", "customer_zipcode"]

products.columns = ["product_card_id", "product_name", "product_price", "product_status",
                    "category_id", "category_name", "department_id", "department_name"]

orders.columns = ["order_id", "customer_id", "order_date", "order_status", "shipping_date",
                   "shipping_mode", "days_for_shipping_real", "days_for_shipment_scheduled",
                   "delivery_status", "late_delivery_risk", "order_city", "order_state",
                   "order_country", "order_region", "market", "latitude", "longitude"]

order_items.columns = ["order_item_id", "order_id", "product_card_id", "order_item_quantity",
                        "order_item_product_price", "order_item_discount",
                        "order_item_discount_rate", "order_item_profit_ratio", "sales",
                        "order_item_total", "order_profit_per_order", "benefit_per_order",
                        "sales_per_customer"]

# --- Convert date columns properly ---
orders["order_date"] = pd.to_datetime(orders["order_date"], errors="coerce")
orders["shipping_date"] = pd.to_datetime(orders["shipping_date"], errors="coerce")

# --- Load into MySQL in the correct order (parents before children) ---
customers.to_sql("customers", engine, if_exists="append", index=False)
print("Customers loaded:", len(customers))

products.to_sql("products", engine, if_exists="append", index=False)
print("Products loaded:", len(products))

orders.to_sql("orders", engine, if_exists="append", index=False)
print("Orders loaded:", len(orders))

order_items.to_sql("order_items", engine, if_exists="append", index=False)
print("Order items loaded:", len(order_items))

print("\nAll data loaded successfully into supply_chain_db!")