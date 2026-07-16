import pandas as pd

df = pd.read_csv("raw_data/DataCoSupplyChainDataset.csv", encoding="latin-1")
print("Rows:", df.shape[0])
print("Columns:", df.shape[1])
print(df.columns.tolist())