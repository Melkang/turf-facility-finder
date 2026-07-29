# Turf Facility Finder Database

## Purpose

This folder contains the plain MySQL 8.4 schema scripts for Turf Facility Finder.

Stage 2 creates the approved tables, primary keys, foreign keys, integrity constraints, and search indexes.

Stage 3 adds a small, entirely fictional development dataset for testing relationships, filters, opportunity explanations, and Saved Leads. It is not production data.

The repository already used a `database/migrations` convention, so the ordered schema files remain in that folder rather than introducing a second `database/schema` convention.

## Requirements

- MySQL 8.4
- MySQL Workbench or the MySQL command-line client
- A MySQL account allowed to create the database, tables, constraints, and indexes

## Recommended Execution Order

### Schema

Run these files in order:

1. `migrations/001_create_database.sql`
2. `migrations/002_create_core_tables.sql`
3. `migrations/003_create_evidence_tables.sql`
4. `migrations/004_create_opportunity_tables.sql`
5. `migrations/005_create_vendor_tables.sql`
6. `migrations/006_create_indexes.sql`

### Fictional development data

After the schema files succeed, run:

1. `seeds/001_facility_types.sql`
2. `seeds/002_sample_facilities.sql`
3. `seeds/003_sample_evidence.sql`
4. `seeds/004_sample_opportunity_scores.sql`
5. `seeds/005_sample_vendor_data.sql`
6. `verifications/verify_sample_data.sql`

The Facility Type seed loads all thirteen approved reference values. The six fictional Facilities use six of those values; the remaining values are available for future Facility records and filtering.

The table-creation scripts use `CREATE TABLE IF NOT EXISTS`. The index script checks `information_schema` before creating each search index, so the full sequence can be rerun during development.

If an older, incomplete, or previously seeded schema exists, run the reset script first. `CREATE TABLE IF NOT EXISTS` does not alter an existing table to match a newer definition.

The seed files use explicit development IDs and are intentionally reset-based. Do not repeatedly apply them to an already seeded database. Visible duplicate-key errors are preferred over silently skipped data.

## MySQL Workbench

1. Open MySQL Workbench.
2. Connect to your local MySQL server.
3. Open `migrations/001_create_database.sql`.
4. Run the entire file.
5. Open and run each remaining migration file in order.
6. Open and run the five seed files in order.
7. Open and run `verifications/verify_sample_data.sql`.
8. Confirm that each count reports `PASS` and the mismatch queries return no rows.
9. Refresh the Schemas panel.
10. Confirm that `turf_facility_finder` and its 15 tables appear.

## Command Line

Use your own local MySQL username. The `-p` option prompts for the password without placing it in the command:

```bash
mysql -u your_username -p < database/migrations/001_create_database.sql
mysql -u your_username -p < database/migrations/002_create_core_tables.sql
mysql -u your_username -p < database/migrations/003_create_evidence_tables.sql
mysql -u your_username -p < database/migrations/004_create_opportunity_tables.sql
mysql -u your_username -p < database/migrations/005_create_vendor_tables.sql
mysql -u your_username -p < database/migrations/006_create_indexes.sql
mysql -u your_username -p < database/seeds/001_facility_types.sql
mysql -u your_username -p < database/seeds/002_sample_facilities.sql
mysql -u your_username -p < database/seeds/003_sample_evidence.sql
mysql -u your_username -p < database/seeds/004_sample_opportunity_scores.sql
mysql -u your_username -p < database/seeds/005_sample_vendor_data.sql
mysql -u your_username -p < database/verifications/verify_sample_data.sql
```

## Resetting the Local Schema

`reset_database.sql` is destructive. It drops all 15 approved tables and deletes all data stored in them.

Run it only when an intentional local-development reset is needed:

```bash
mysql -u your_username -p < database/reset_database.sql
```

The reset script keeps the `turf_facility_finder` database itself. To rebuild the fictional development dataset:

1. Run `reset_database.sql`.
2. Run all six migration files.
3. Run all five seed files.
4. Run `verify_sample_data.sql`.

## Important Integrity Notes

- `evidence.facility_area_id` is optional. Application code added in a later stage must confirm that a selected Facility Area belongs to the same Facility as the Evidence.
- `saved_leads.saved_by_user_id` references a User. Later application code must also confirm that the User belongs to the same Vendor through `vendor_users`.
- There is no unique constraint across `opportunity_score_id`, `reason_code`, and nullable `evidence_id`. MySQL allows multiple `NULL` values in a unique index, so that constraint would not reliably prevent duplicate evidence-free Reasons.
- High, Medium, and Low scoring thresholds are not implemented. The schema stores results and Reasons only.
- All Stage 3 organizations, facilities, addresses, contacts, evidence, scores, Vendor data, and User data are fictional.
- The seeded opportunity scores are manually assigned development values. They are not produced by an automated scoring system.
- The seeded `password_hash` is an explicitly nonfunctional placeholder because authentication has not been designed or implemented.

## Stage Boundaries

Stage 2 includes:

- database and table creation scripts
- primary and foreign keys
- uniqueness and check constraints
- conservative delete and update behaviors
- essential relationship and search indexes
- a local-development reset script

Stage 3 includes:

- thirteen approved Facility Type reference values, six of which are used by the fictional Facilities
- six fictional facilities in Pennsylvania, New Jersey, and New York
- Facility Areas with varied surfaces, environments, and estimated sizes
- fictional Evidence and manually assigned explainable ratings
- one fictional Vendor and User
- two fictional Saved Leads
- read-only validation queries

Stage 2 and Stage 3 do not include:

- imports or scraping
- APIs, Node.js, Express, or EJS
- authentication or password-handling workflows
- billing or payment behavior
- scoring calculations or recalculation jobs
- stored procedures, triggers, views, events, or scheduled jobs
