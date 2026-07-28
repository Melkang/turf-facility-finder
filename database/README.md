# Turf Facility Finder Database

## Purpose

This folder contains the plain MySQL 8.4 schema scripts for Turf Facility Finder.

Stage 2 creates the approved tables, primary keys, foreign keys, integrity constraints, and search indexes. It does not add application behavior or data.

The repository already used a `database/migrations` convention, so the ordered schema files remain in that folder rather than introducing a second `database/schema` convention.

## Requirements

- MySQL 8.4
- MySQL Workbench or the MySQL command-line client
- A MySQL account allowed to create the database, tables, constraints, and indexes

## Recommended Execution Order

Run these files in order:

1. `migrations/001_create_database.sql`
2. `migrations/002_create_core_tables.sql`
3. `migrations/003_create_evidence_tables.sql`
4. `migrations/004_create_opportunity_tables.sql`
5. `migrations/005_create_vendor_tables.sql`
6. `migrations/006_create_indexes.sql`

The table-creation scripts use `CREATE TABLE IF NOT EXISTS`. The index script checks `information_schema` before creating each search index, so the full sequence can be rerun during development.

If an older or incomplete schema already exists, run the reset script first. `CREATE TABLE IF NOT EXISTS` does not alter an existing table to match a newer definition.

## MySQL Workbench

1. Open MySQL Workbench.
2. Connect to your local MySQL server.
3. Open `migrations/001_create_database.sql`.
4. Run the entire file.
5. Open and run each remaining migration file in order.
6. Refresh the Schemas panel.
7. Confirm that `turf_facility_finder` and its 15 tables appear.

## Command Line

Use your own local MySQL username. The `-p` option prompts for the password without placing it in the command:

```bash
mysql -u your_username -p < database/migrations/001_create_database.sql
mysql -u your_username -p < database/migrations/002_create_core_tables.sql
mysql -u your_username -p < database/migrations/003_create_evidence_tables.sql
mysql -u your_username -p < database/migrations/004_create_opportunity_tables.sql
mysql -u your_username -p < database/migrations/005_create_vendor_tables.sql
mysql -u your_username -p < database/migrations/006_create_indexes.sql
```

## Resetting the Local Schema

`reset_database.sql` is destructive. It drops all 15 approved tables and deletes all data stored in them.

Run it only when an intentional local-development reset is needed:

```bash
mysql -u your_username -p < database/reset_database.sql
```

The reset script keeps the `turf_facility_finder` database itself. Run the six migration files again to recreate its tables and indexes.

## Important Integrity Notes

- `evidence.facility_area_id` is optional. Application code added in a later stage must confirm that a selected Facility Area belongs to the same Facility as the Evidence.
- `saved_leads.saved_by_user_id` references a User. Later application code must also confirm that the User belongs to the same Vendor through `vendor_users`.
- There is no unique constraint across `opportunity_score_id`, `reason_code`, and nullable `evidence_id`. MySQL allows multiple `NULL` values in a unique index, so that constraint would not reliably prevent duplicate evidence-free Reasons.
- High, Medium, and Low scoring thresholds are not implemented. The schema stores results and Reasons only.

## Stage Boundaries

Stage 2 includes:

- database and table creation scripts
- primary and foreign keys
- uniqueness and check constraints
- conservative delete and update behaviors
- essential relationship and search indexes
- a local-development reset script

Stage 2 does not include:

- sample or seed data
- imports or scraping
- APIs, Node.js, Express, or EJS
- authentication or password-handling workflows
- billing or payment behavior
- scoring calculations or recalculation jobs
- stored procedures, triggers, views, events, or scheduled jobs
