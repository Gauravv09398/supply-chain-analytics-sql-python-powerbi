import pandas as pd

pd.set_option("display.max_columns", None)

df = pd.read_csv("raw_data/DataCoSupplyChainDataset.csv", encoding="latin-1")

print("Shape:", df.shape)
print("\n--- Column names ---")
print(df.columns.tolist())
print("\n--- Data types ---")
print(df.dtypes)
print("\n--- Null counts (columns with nulls only) ---")
nulls = df.isnull().sum()
print(nulls[nulls > 0])
print("\n--- Duplicate rows ---")
print(df.duplicated().sum())