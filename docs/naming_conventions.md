# Naming Conventions

These are the naming rules used for schemas, tables, views, columns, and stored procedures in the warehouse.

## General Rules

- Use `snake_case`: lowercase letters with underscores between words.
- Use English names.
- Do not use SQL reserved words as object names.

## Tables and Views

| Layer | Pattern | Example |
|---|---|---|
| Bronze | `<source>_<entity>` | `bronze.crm_cust_info` |
| Silver | `<source>_<entity>` | `silver.erp_loc_a101` |
| Gold | `<type>_<entity>` | `gold.dim_customers` |

- `<source>` is the source system: `crm` or `erp`.
- In Bronze and Silver, `<entity>` keeps the table name of the source system.
- In Gold, `<entity>` is a clear business name.

### Gold Types

| Prefix | Meaning | Example |
|---|---|---|
| `dim_` | Dimension | `gold.dim_products` |
| `fact_` | Fact | `gold.fact_sales` |
| `report_` | Reporting view | `gold.report_customers` |

## Columns

| Type | Pattern | Example |
|---|---|---|
| Surrogate key | `<entity>_key` | `customer_key` |
| Source ID | `<entity>_id` | `customer_id` |
| Source business code | `<entity>_number` | `product_number` |
| Warehouse metadata | `dwh_<name>` | `dwh_create_date` |

Bronze and Silver keep the column names of the source system. Gold renames them to business names.

## Stored Procedures

Procedures that load a layer are named `load_<layer>`, for example `bronze.load_bronze` and `silver.load_silver`.
