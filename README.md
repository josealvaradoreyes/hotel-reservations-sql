# Hotel Reservations Database (SQL)

Relational database for a hotel management system: guests, rooms, reservations, amenities, room-service orders, invoicing, promotional offers and Costa Rica's address hierarchy (province › canton › district).

Built as the final project of **Database I** at Universidad Internacional de las Américas (Costa Rica). The model was designed in **MySQL Workbench** and the XML/JSON reports were written in **SQL Server**.

![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?logo=mysql&logoColor=white)
![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-CC2927?logo=microsoftsqlserver&logoColor=white)
![Tables](https://img.shields.io/badge/tables-26-informational)
![Normal form](https://img.shields.io/badge/normal%20form-3NF-success)

## Highlights

- **26 tables in third normal form** with 25 foreign keys: lookup catalogs, a 1:1 `Persona` › `Cliente` specialization, a many-to-many bridge table for room amenities, and composite keys for the province › canton › district hierarchy.
- **Integrity in the database, not only in the app:** `CHECK` constraints reject check-out dates before check-in, line subtotals that don't equal quantity × unit price, negative costs and invalid offer dates.
- **Data exchange formats:** a billing report exported as **XML** (`FOR XML PATH`) and a top-customers ranking exported as **nested JSON** (`FOR JSON PATH` in SQL Server, `JSON_OBJECT` in MySQL).
- **Analytics layer:** a reusable view plus queries for occupancy rate, **RevPAR**, revenue by room type, gross margin by product category and customer lifetime value, using CTEs and window functions (`RANK`, `SUM() OVER`).
- **Data-quality checks** that must return zero rows: order totals vs. line items, invoices vs. orders, prices vs. cost + margin, and double-booked rooms.

## Entity-relationship diagram

![ER diagram](docs/er_diagram.png)

Full column-level documentation: [`docs/diccionario_de_datos.md`](docs/diccionario_de_datos.md).

## Repository structure

```
sql/
  01_schema.sql              DDL: database, 26 tables, keys and constraints (MySQL)
  02_seed.sql                Sample data, 5+ rows per entity (fictitious)
  03_reports_sqlserver.sql   REQ08 billing report in XML, REQ09 top customers in JSON (T-SQL)
  04_reports_mysql.sql       REQ09 JSON report rewritten for MySQL
  05_analytics.sql           Analytical view, KPIs and data-quality checks
docs/
  er_diagram.png             ER diagram generated from the live schema
  diccionario_de_datos.md    Data dictionary (Spanish)
output/
  req08_reporte_facturacion.xml
  req09_top_clientes.json
```

## How to run

MySQL 8.0 or MariaDB 10.5+:

```bash
mysql -u root -p < sql/01_schema.sql
mysql -u root -p < sql/02_seed.sql
mysql -u root -p < sql/04_reports_mysql.sql
mysql -u root -p -t < sql/05_analytics.sql
```

`03_reports_sqlserver.sql` runs in SQL Server once the same tables and data are loaded there.

## Sample results

**Revenue by room type** (`05_analytics.sql`, Q1)

| Room type | Reservations | Nights | Revenue (₡) | % of total |
|---|---:|---:|---:|---:|
| Suite Presidencial | 1 | 3 | 450,000 | 28.0 |
| Suite Junior | 1 | 5 | 400,000 | 24.9 |
| Habitación Familiar | 1 | 4 | 380,000 | 23.7 |
| Habitación Doble | 1 | 4 | 200,000 | 12.5 |
| Habitación Sencilla | 1 | 5 | 175,000 | 10.9 |

**Top customers in JSON** (`04_reports_mysql.sql`, excerpt)

```json
{
  "TopClientes": [
    {
      "Cedula": 105050505,
      "Nombre": "Luis",
      "Total_Facturado": 60000.0,
      "Reservas": [
        { "Reservacion": 5, "Noches": 4, "Tipo_Habitacion": "Habitación Familiar", "Tarifa_Base": 95000.0 }
      ]
    }
  ]
}
```

## Design improvements over the course version

After the course, I reviewed the model and fixed these issues:

| Issue in the original model | Fix |
|---|---|
| `Reservacion` used the room number as its primary key, so each room could only ever be booked once | `Reservacion` is now the primary key, with an index on room + dates |
| The reservation pointed to a single amenity, so it could not have more than one | `Reservacion_Amenidad` became a many-to-many bridge table |
| `Direccion` had a 7-column composite primary key | Surrogate key `Id_Direccion` (auto-increment) |
| Phone numbers stored as `INT` | `VARCHAR(15)`: phones are identifiers, not quantities |
| `DECIMAL` columns without precision; order total stored as `INT` | `DECIMAL(12,2)` for money, `DECIMAL(5,2)` for percentages |
| Sale prices below product cost in the sample data | Costs aligned so price = cost × (1 + margin) |
| No validation rules | `CHECK` constraints for dates, quantities, subtotals and margins |

The original queries for the XML and JSON reports were lost, so I rewrote them to reproduce the output documented in the project report.

## Team

- **José Daniel Alvarado Reyes** (team lead): contact entities (phone, email, address), reservations, sample-data script; post-course redesign, analytics and documentation
- Sebastián Álvarez Blanco: customer, product, service-order, invoice and offer entities
- Emanuel Trejos Moraga: XML/JSON reports and data dictionary

Course professor: Olman Núñez Peralta.
