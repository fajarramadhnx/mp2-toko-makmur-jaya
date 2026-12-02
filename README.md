# Mini Project 2 — Data Cleaning & Sales Dashboard

**Toko Makmur Jaya | Fajar Ramadhan | 2025**

A data analytics mini project focused on cleaning retail transaction data with PostgreSQL and presenting sales performance through dashboards.

## Project overview

The project transforms raw transaction records into a cleaned sales dataset and summarizes store performance for January–December 2025.

The workflow covers duplicate detection and removal, missing-value profiling and treatment, date and text standardization, numeric data cleaning, validation, joining transaction data with product and branch reference tables, and dashboard analysis.

## Repository contents

```text
.
├── README.md
├── Mini-Project-2-Report.pdf
├── images/
│   ├── sales-summary-dashboard.webp
│   └── member-vs-non-member-dashboard.webp
└── sql/
    └── mini-project-2-data-cleaning.sql
```

## Data cleaning results

| Metric | Result |
|---|---:|
| Raw transaction rows | 2,020 |
| Clean transaction rows | 2,000 |
| Duplicate rows removed | 20 |
| Date format | YYYY-MM-DD, converted to DATE |
| Unit price | Cleaned and converted to NUMERIC(15,2) |

Missing customer names were labeled `Non-member`; missing product categories were filled from the product reference table; missing payment methods were filled using the mode (`Tunai`).

## Dashboard highlights

- Total revenue: **Rp36,311,075**
- Transactions: **2,000**
- Period: **January–December 2025**

| Customer status | Revenue | Transactions |
|---|---:|---:|
| Member | Rp19,213,850 | 1,108 |
| Non-member | Rp17,097,225 | 892 |

Member customers contributed more revenue and transactions. The report recommends maintaining member loyalty and encouraging non-members to join.

## Dashboard previews

### Sales summary

![Sales summary dashboard](images/sales-summary-dashboard.webp)

### Member vs. non-member

![Member vs non-member dashboard](images/member-vs-non-member-dashboard.webp)

## SQL workflow

The PostgreSQL script expects the following source tables to exist in the database:

- `mp2_transaksi_raw`
- `produk`
- `cabang`

It creates `mp2_transaksi_bersih` and the final table `mp2_penjualan_bersih`.

> The supplied materials did not include the source datasets or a live dashboard URL. The repository includes the SQL workflow, PDF report, and dashboard screenshots.

## Tools

- PostgreSQL / SQL — data profiling, cleaning, transformation, and validation
- Dashboard visualization — sales performance reporting

## Deliverables

- [Project report](Mini-Project-2-Report.pdf)
- [SQL data cleaning script](sql/mini-project-2-data-cleaning.sql)
- Dashboard previews in [`images/`](images/)

---

Created by **Fajar Ramadhan**.
