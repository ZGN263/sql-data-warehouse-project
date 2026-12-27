# Data Model

The Gold layer is a **star schema**: one fact table with sales, connected to a customer and a product dimension.

```mermaid
erDiagram
    dim_customers ||--o{ fact_sales : "customer_key"
    dim_products ||--o{ fact_sales : "product_key"
    dim_customers {
        int customer_key PK
        int customer_id
        nvarchar customer_number
        nvarchar first_name
        nvarchar last_name
        nvarchar country
        nvarchar marital_status
        nvarchar gender
        date birthdate
        date create_date
    }
    fact_sales {
        nvarchar order_number
        int product_key FK
        int customer_key FK
        date order_date
        date shipping_date
        date due_date
        int sales_amount
        int quantity
        int price
    }
    dim_products {
        int product_key PK
        int product_id
        nvarchar product_number
        nvarchar product_name
        nvarchar category_id
        nvarchar category
        nvarchar subcategory
        nvarchar maintenance
        int cost
        nvarchar product_line
        date start_date
    }
```

## Notes

- **Grain:** one row in `fact_sales` is one product line of a sales order.
- **Sales rule:** `sales_amount = quantity * price`.
- **Keys:** the objects are views, so SQL Server does not enforce the keys. `tests/quality_checks_gold.SQL` checks that they are unique and that every sale matches both dimensions.
- **Surrogate keys** are generated with `ROW_NUMBER()` each time a view is read. They can change when the data changes, so use `customer_number` and `product_number` to identify records outside the warehouse.

See the [data catalog](data_catalog.md) for a description of every column.
