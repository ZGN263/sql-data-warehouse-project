# Data Architecture

The warehouse follows the **Medallion Architecture**. Data moves through three layers, each in its own schema of the `DataWarehouse` database.

```mermaid
flowchart LR
    subgraph SRC["Sources"]
        CRM["CRM<br/>3 CSV files"]
        ERP["ERP<br/>3 CSV files"]
    end
    subgraph DWH["SQL Server: DataWarehouse"]
        BRONZE["Bronze<br/>Raw data<br/>Tables"]
        SILVER["Silver<br/>Clean data<br/>Tables"]
        GOLD["Gold<br/>Business-ready data<br/>Views"]
    end
    USE["Consumers<br/>SQL analysis<br/>Reporting and BI"]
    CRM --> BRONZE
    ERP --> BRONZE
    BRONZE --> SILVER
    SILVER --> GOLD
    GOLD --> USE
```

## Layers

| | Bronze | Silver | Gold |
|---|---|---|---|
| **Purpose** | Keep the source data as it arrives | Clean and standardize the data | Provide data ready for analysis |
| **Objects** | Tables | Tables | Views |
| **Load** | `EXEC bronze.load_bronze` | `EXEC silver.load_silver` | No load, views read from Silver |
| **Load method** | Truncate and `BULK INSERT` | Truncate and insert | - |
| **Transformations** | None | Cleaning, standardization, derived columns | Integration and business logic |
| **Data model** | Same as the source | Same as the source | Star schema and reporting views |

## Main Silver Transformations

- Keep only the most recent record for each customer.
- Trim customer names and replace codes with readable values (for example `M` becomes `Married`).
- Split the product key into a category ID and a product key.
- Calculate the product end date from the start date of the next version.
- Convert integer dates to `DATE` and set invalid ones to `NULL`.
- Recalculate missing or incorrect sales amounts and prices.
- Set future birthdates to `NULL` and standardize gender and country values.

## Design Decisions

- **Full load:** Bronze and Silver are truncated and reloaded on every run.
- **Views in Gold:** no data is copied, so Gold always reflects the current Silver data.
- **No history:** `gold.dim_products` contains only the current version of each product.
