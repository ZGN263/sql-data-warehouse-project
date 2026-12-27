# Data Flow

This diagram shows where each table and view gets its data from.

```mermaid
flowchart LR
    subgraph S["Sources"]
        f1["cust_info.csv"]
        f2["prd_info.csv"]
        f3["sales_details.csv"]
        f4["CUST_AZ12.csv"]
        f5["LOC_A101.csv"]
        f6["PX_CAT_G1V2.csv"]
    end
    subgraph B["Bronze"]
        b1["crm_cust_info"]
        b2["crm_prd_info"]
        b3["crm_sales_details"]
        b4["erp_cust_az12"]
        b5["erp_loc_a101"]
        b6["erp_px_cat_g1v2"]
    end
    subgraph V["Silver"]
        s1["crm_cust_info"]
        s2["crm_prd_info"]
        s3["crm_sales_details"]
        s4["erp_cust_az12"]
        s5["erp_loc_a101"]
        s6["erp_px_cat_g1v2"]
    end
    subgraph G["Gold"]
        g1["dim_customers"]
        g2["dim_products"]
        g3["fact_sales"]
        r1["report_customers"]
        r2["report_products"]
    end
    f1 --> b1 --> s1 --> g1
    f4 --> b4 --> s4 --> g1
    f5 --> b5 --> s5 --> g1
    f2 --> b2 --> s2 --> g2
    f6 --> b6 --> s6 --> g2
    f3 --> b3 --> s3 --> g3
    g1 --> g3
    g2 --> g3
    g1 --> r1
    g3 --> r1
    g2 --> r2
    g3 --> r2
```

`gold.fact_sales` reads the two dimension views to look up their surrogate keys.

## How the Sources Are Joined

| Gold view | Main table | Joined with | Join |
|---|---|---|---|
| `dim_customers` | `silver.crm_cust_info` | `silver.erp_cust_az12` | `cst_key = cid` |
| `dim_customers` | `silver.crm_cust_info` | `silver.erp_loc_a101` | `cst_key = cid` |
| `dim_products` | `silver.crm_prd_info` | `silver.erp_px_cat_g1v2` | `cat_id = id` |
| `fact_sales` | `silver.crm_sales_details` | `gold.dim_products` | `sls_prd_key = product_number` |
| `fact_sales` | `silver.crm_sales_details` | `gold.dim_customers` | `sls_cust_id = customer_id` |

## Run Order

1. `scripts/init_database.sql`
2. Bronze: `ddl.bronze.SQL`, then `proc_load_bronze.SQL`, then `EXEC bronze.load_bronze`
3. Silver: `ddl.silver.SQL`, then `proc_load_bronze.SQL` in the `silver` folder, then `EXEC silver.load_silver`
4. Gold: `ddl_gold.sql`, then `report_customers.sql` and `report_products.sql`
5. Checks in `tests/` and queries in `scripts/analytics/`

> **Warning:** `init_database.sql` drops and recreates the `DataWarehouse` database if it already exists.
