# Fashion & Retail — Customer Retention Analysis

**SQL · Python (pandas) · Data Visualization · RFM Segmentation**

An end-to-end customer retention analysis for a fashion retail business. The project takes raw transaction data, builds an **RFM (Recency, Frequency, Monetary) segmentation model** in SQL, and turns it into an actionable retention dashboard that identifies which customers drive value, which are at risk of churning, and where marketing spend should go.

---

## Business problem

A fashion retailer wants to reduce customer churn and focus retention spend where it matters. Treating every customer the same wastes budget — the business needs to know **who its most valuable customers are, who is slipping away, and which products and channels drive revenue.**

## What this project does

1. **Cleans and models** ~1,950 transactions across 400 customers (Jan 2024 – Dec 2025).
2. **Scores every customer** on Recency, Frequency, and Monetary value using SQL window functions (`NTILE` quartiles).
3. **Segments customers** into actionable buckets — Champions, Loyal, At Risk, Can't Lose Them, Hibernating, and more.
4. **Answers key business questions** (revenue by category, channel performance, seasonality, repeat vs one-time customers).
5. **Visualizes** the findings in a retention dashboard.

---

## Key findings

| Insight | Detail |
|---|---|
| **Value is highly concentrated** | "Champions" are ~36% of customers but drive **~67% of total customer value** — retaining them is the top priority. |
| **A clear at-risk group exists** | "At Risk (was valuable)" and "Can't Lose Them" customers spent well historically but haven't purchased recently — the prime targets for a win-back campaign. |
| **Outerwear & Footwear lead revenue** | The two highest-grossing categories, useful for inventory and promotion planning. |
| **Repeat customers dominate revenue** | Most revenue comes from repeat buyers, confirming retention (not just acquisition) is the growth lever. |

## The retention segments

Customers are bucketed by their combined RFM scores so the business can act on each group:

- **Champions** — bought recently, often, and spend the most → reward and keep.
- **Loyal Customers** — consistent buyers → upsell and nurture.
- **At Risk / Can't Lose Them** — high past value but gone quiet → **win-back campaigns**.
- **Needs Attention** — slipping → re-engage before they churn.
- **New / Promising** — recent first-timers → onboard and convert to loyal.
- **Hibernating / Lost** — low recency and value → low-cost reactivation only.

---

## Tech stack

- **SQL** (`sql/01_rfm_segmentation.sql`, `sql/02_business_questions.sql`) — RFM scoring with `NTILE` window functions, CTEs, and `CASE` segment logic. Written in standard SQL (SQLite / BigQuery compatible).
- **Python / pandas** (`python/rfm_analysis.py`) — runs the SQL against the data, builds the segment summary, and renders the dashboard with matplotlib.
- **Dataset** (`data/transactions.csv`) — a realistic simulated retail transaction table (order, customer, category, channel, region, date, price).

## How to run

```bash
pip install pandas matplotlib
python python/rfm_analysis.py
```

Outputs are written to `dashboard/`:
- `retention_dashboard.png` — the visual dashboard
- `rfm_segments.csv` — every customer with their RFM scores and segment
- `segment_summary.csv` — aggregated value by segment

## Dashboard

![Retention Dashboard](dashboard/retention_dashboard.png)

---

## Repository structure

```
fashion-retail-retention/
├── data/
│   └── transactions.csv          # raw transaction data
├── sql/
│   ├── 01_rfm_segmentation.sql   # RFM scoring + segment logic
│   └── 02_business_questions.sql # category, channel, trend, retention queries
├── python/
│   └── rfm_analysis.py           # runs the analysis + builds the dashboard
├── dashboard/
│   ├── retention_dashboard.png
│   ├── rfm_segments.csv
│   └── segment_summary.csv
└── README.md
```

## Notes

The dataset is **simulated** for demonstration and privacy, but it is generated with realistic purchasing patterns (loyal vs one-time customers, seasonality, category price ranges) so the segmentation behaves like it would on real retail data. The SQL and analysis logic transfer directly to a production transaction table.
