"""
Fashion & Retail Customer Retention Analysis
--------------------------------------------
Loads the transaction data, runs RFM (Recency, Frequency, Monetary)
segmentation in both SQL (via SQLite) and pandas, and exports a
segment summary plus a dashboard image.

Run:  python python/rfm_analysis.py
"""
import os
import sqlite3
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "data", "transactions.csv")
SQL_RFM = os.path.join(ROOT, "sql", "01_rfm_segmentation.sql")
OUT_DIR = os.path.join(ROOT, "dashboard")
os.makedirs(OUT_DIR, exist_ok=True)

def load_data():
    df = pd.read_csv(DATA, parse_dates=["order_date"])
    return df

def run_rfm_sql(df):
    """Run the RFM segmentation SQL against an in-memory SQLite DB."""
    con = sqlite3.connect(":memory:")
    df.to_sql("transactions", con, index=False)
    with open(SQL_RFM) as f:
        query = f.read()
    result = pd.read_sql_query(query, con)
    con.close()
    return result

def main():
    df = load_data()
    print(f"Loaded {len(df):,} transactions, {df.customer_id.nunique()} customers.")

    rfm = run_rfm_sql(df)
    rfm.to_csv(os.path.join(OUT_DIR, "rfm_segments.csv"), index=False)

    # Segment summary
    summary = (rfm.groupby("segment")
                  .agg(customers=("customer_id", "count"),
                       avg_monetary=("monetary", "mean"),
                       avg_frequency=("frequency", "mean"),
                       total_value=("monetary", "sum"))
                  .sort_values("total_value", ascending=False)
                  .round(2))
    print("\nSegment summary:")
    print(summary)
    summary.to_csv(os.path.join(OUT_DIR, "segment_summary.csv"))

    # ---- Dashboard figure ----
    fig, axes = plt.subplots(2, 2, figsize=(14, 9))
    fig.suptitle("Fashion & Retail — Customer Retention Dashboard",
                 fontsize=16, fontweight="bold")

    # 1. Customers per segment
    seg_counts = summary["customers"].sort_values()
    axes[0, 0].barh(seg_counts.index, seg_counts.values, color="#4C72B0")
    axes[0, 0].set_title("Customers by Retention Segment")
    axes[0, 0].set_xlabel("Customers")

    # 2. Revenue by category
    cat = (df.groupby("category")["line_total"].sum()
             .sort_values(ascending=True))
    axes[0, 1].barh(cat.index, cat.values, color="#55A868")
    axes[0, 1].set_title("Revenue by Product Category")
    axes[0, 1].set_xlabel("Revenue ($)")

    # 3. Monthly revenue trend
    monthly = (df.set_index("order_date")
                 .resample("ME")["line_total"].sum())
    axes[1, 0].plot(monthly.index, monthly.values, marker="o", color="#C44E52")
    axes[1, 0].set_title("Monthly Revenue Trend")
    axes[1, 0].set_ylabel("Revenue ($)")
    axes[1, 0].tick_params(axis="x", rotation=45)

    # 4. Total value share by segment (where the money is)
    val = summary["total_value"].sort_values(ascending=False)
    axes[1, 1].pie(val.values, labels=val.index, autopct="%1.0f%%",
                   startangle=90, textprops={"fontsize": 8})
    axes[1, 1].set_title("Share of Total Customer Value by Segment")

    plt.tight_layout(rect=[0, 0, 1, 0.96])
    out = os.path.join(OUT_DIR, "retention_dashboard.png")
    plt.savefig(out, dpi=120)
    print(f"\nDashboard saved -> {out}")

if __name__ == "__main__":
    main()
