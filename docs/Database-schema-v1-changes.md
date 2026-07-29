# Database Schema Change History

This file is a short history of the decisions made while revising the first database draft.

## Pre-Stage 4 Facility Type Reference Correction

### What changed

- Expanded the Facility Type reference seed from six records to all thirteen approved MVP values.
- Kept the existing Facility Type IDs unchanged.
- Added Kennel, Canine Sports Facility, Animal Rescue, Adoption Center, Pet Resort, Other, and Unknown.
- Updated sample-data verification to expect thirteen Facility Types.

### Scope confirmation

- The six fictional Facilities continue to use their existing types.
- No Facility was reclassified.
- No table, column, key, or relationship changed.
- The Facility Type filter remains part of Stage 4.

---

## Pre-Stage 4 Display Decisions

### What changed

- Defined displayed size as total estimated animal-use area across measured, known play yards, exercise runs, training areas, sports areas, and relief areas.
- Included indoor, outdoor, and covered-outdoor Areas in that total and excluded only `area_type = unknown`.
- Defined Size unknown for Facilities without an included Area measurement.
- Defined the surface summary as one known surface, Mixed for several known surfaces, or Surface unknown when none is known.
- Defined the current Opportunity Score as the newest `calculated_at`, with the highest `opportunity_score_id` as an equal-time tie-breaker.
- Confirmed that Unrated or missing Scores do not display High, Medium, or Low badges.
- Confirmed that result cards use only `facilities.primary_phone`; detailed Contacts remain deferred to a Facility details page.

### Scope confirmation

- These are display and future query rules. No database table, migration, seed record, or score was changed.
- Node.js, Express, EJS, database connection code, and other Stage 4 implementation have not started.

---

## Stage 3 Fictional Development Data

### What changed

- The original Stage 3 sample dataset used six of the approved Facility Types and added four reusable fictional Data Sources. The remaining seven approved Facility Type reference records were added during the Pre-Stage 4 correction.
- Added three fictional Organizations, six fictional Facilities, six unique Addresses, ten Facility Areas, and three general Contacts.
- Added fourteen fictional Evidence records.
- Added six manually assigned Opportunity Scores and twenty Evidence-linked Score Reasons.
- Added one fictional Vendor, one fictional User, one Vendor User relationship, and two Saved Leads.
- Added read-only count, relationship, score-alignment, and duplicate checks.
- Documented the reset, schema, seed, and validation execution order.

### Scope confirmation

- Every Stage 3 record is fictional and safe for local development.
- No real business listing, personal data, review quote, or private address was used.
- No scraping, API import, CSV import, or data-cleaning workflow was used.
- Scores were assigned manually for development testing; no automated scoring was implemented.
- No Node.js, Express, EJS, authentication workflow, or Stage 4 backend work was started.

---

## Stage 2 MySQL Implementation

### What changed

- Replaced the obsolete all-in-one migration with six dependency-ordered MySQL 8.4 migration files.
- Added database creation using `utf8mb4` and `utf8mb4_0900_ai_ci`.
- Implemented all 15 approved MVP tables with InnoDB.
- Added `BIGINT UNSIGNED AUTO_INCREMENT` primary keys and matching unsigned foreign keys.
- Added controlled-value, coordinate, confidence, score, positive-area, and Boolean `CHECK` constraints.
- Added the approved unique rules for Facility Types, Facility Addresses, Google Place IDs, Data Sources, User emails, Vendor membership, and Vendor-saved Facilities.
- Added conservative `RESTRICT`, `CASCADE`, and `SET NULL` delete behaviors based on record ownership.
- Added relationship indexes and rerunnable search-oriented index creation.
- Added a destructive local-development reset script and beginner-friendly database instructions.

### Scope confirmation

- No sample or seed data was added.
- No imports, scraping, APIs, Express, EJS, or frontend JavaScript were added.
- No authentication, password workflow, subscription billing, or payment behavior was implemented.
- No scoring calculations, stored procedures, triggers, views, events, or background jobs were added.

The Stage 1 documents remain the source of truth for logical column names and controlled values. The Stage 2 scripts supply the MySQL data types, constraints, indexes, and delete behaviors.

---

## Stage 1 Architecture Update — Version 1.2

### What changed

- Added `organizations` so one operating business can be connected to several physical `facilities`.
- Added the required `facilities.organization_id` foreign key.
- Changed the one-Address relationship so each Facility references one unique `addresses` record through `facilities.address_id`.
- Replaced `properties` with `facility_areas`.
- Moved surface, environment, estimated size, fencing, covering, condition, and measurement details to individual Facility Areas.
- Removed `parking_available` and did not add another general property table.
- Added optional `evidence.facility_area_id` so Evidence can describe the Facility generally or one particular Facility Area.
- Revised `opportunity_scores` to store the summarized score, rating, score version, and evaluation time.
- Added `opportunity_score_reasons` so each score preserves understandable positive or negative reasons and may link those reasons to Evidence.
- Added `vendors`, `users`, and `vendor_users` so the turf company is separate from individual login accounts.
- Added `contacts` for public contacts at lead Facilities and kept those records separate from application Users.
- Moved `saved_leads` into the current MVP schema and scoped saves to the Vendor company.
- Added the logical unique rule for `saved_leads.vendor_id` plus `saved_leads.facility_id`.
- Removed `saved_lists` from the MVP design in favor of one simple saved-leads collection per Vendor.
- Updated the Domain Model, Data Dictionary, Database Design Decisions, logical schema, ERD, product vision, and README to use the same names and relationships.

### Why it changed

The earlier design treated each location as an unrelated business, allowed only one broad physical-site record, stored scores without individual reasons, and did not yet model Vendor access. The revised model supports multi-location Organizations, multiple turf-relevant areas per Facility, explainable ratings, and company-level saved leads without adding a full CRM.

These changes add a small number of tables now and reduce difficult restructuring later.

### Renamed, replaced, added, or removed

- Replaced: `properties` → `facility_areas`
- Added: `organizations`
- Added: `contacts`
- Added: `opportunity_score_reasons`
- Added to the current MVP: `vendors`, `users`, `vendor_users`, and `saved_leads`
- Removed from the current MVP: `saved_lists` and the old `properties` entity
- Revised: `addresses`, `facilities`, `evidence`, and `opportunity_scores`

### Deliberately deferred

- parent-company, subsidiary, franchise, ownership-history, and headquarters modeling
- parcel, parking, and general building/property data
- custom saved lists, folders, pipelines, assignments, reminders, stages, and CRM activity
- employee invitations, advanced permissions, role-management screens, billing, and payment processing
- vendor territories, GIS polygons, drive-time calculations, county or ZIP-code territory tables, and map-provider schemas
- automated scoring, score configuration, recalculation jobs, machine learning, and AI-generated explanations
- Express, EJS, JavaScript, APIs, authentication, MySQL DDL, migrations, and sample data

No Stage 2 implementation is included in this architecture update.

---

## Version 1.1

### What changed

- Made `05-database-schema.md` the main file to trust for table names, field names, and relationships.
- Updated the other database documents to use the same names as the schema.
- Removed `opportunity_rating` and other scoring fields from `facilities`.
- Moved geographic coordinates to `addresses`.
- Moved physical-site fields to `properties`.
- Allowed each Facility to have several Opportunity Scores so older scores can be kept.
- Made primary-key and foreign-key names consistent, including `data_source_id`.
- Changed internal IDs from UUID-style values to MySQL-generated `BIGINT UNSIGNED AUTO_INCREMENT` primary keys.
- Changed matching foreign keys to `BIGINT UNSIGNED`.
- Replaced examples such as `fac_8f32a` with simple numeric IDs such as `1042`.
- Moved Vendors, Contacts, Search history, Social Profiles, and Saved Leads out of the first database version.
- Updated the ERD so it shows every first-version table and leaves out future tables.
- Set the approved first-version Facility Types to Dog Daycare, Dog Boarding, Kennel, Dog Training Center, Canine Sports Facility, Animal Shelter, Animal Rescue, Adoption Center, Pet Resort, Dog Park, Mixed Animal Facility, Other, and Unknown.
- Defined `Other` as a known type outside the approved categories and `Unknown` as a type that has not been confirmed.
- Added the optional `evidence.source_url` field to store the exact page, review, image, or record supporting an Evidence item.
- Kept `data_sources.base_url` for the general source website and documented the difference between the two URL fields.
- Changed Address and Property relationships from required one-to-one to optional one-to-one. A Facility may have zero or one of each while research is incomplete.
- Required `UNIQUE (facility_id)` on `addresses` and `properties` so a Facility cannot have duplicate child records.
- Made `addresses.street` and `addresses.postal_code` optional for locations without a normal mailing address.
- Documented that `NULL` means “not confirmed” for optional Property Boolean fields, while `FALSE` means the feature was checked and is not present.
- Approved Facility Status values: Active, Temporarily Closed, Permanently Closed, and Unknown.
- Approved Surface Type values: Grass, Dirt, Mulch, Gravel, Concrete, Synthetic Turf, Mixed, Other, and Unknown.
- Approved Evidence Type values: Business Listing, Website, Review, Photo, Satellite Image, Street View, Social Media Post, News Article, Public Record, Manual Observation, and Other.
- Approved Opportunity Rating values: High, Medium, and Low. No score record means the Facility has not been scored yet.
- Renamed `data_sources.source_type` to `collection_method` because the values describe how information entered the database.
- Approved Collection Method values: API, Web Scrape, Manual Research, File Import, User Submitted, and Other.
- Replaced the free-text `photos.source` field with the `photos.data_source_id` foreign key.
- Added `created_at` and `updated_at` to `data_sources`.
- Changed `properties.estimated_play_area_sqft` to `INT UNSIGNED` and clarified that it may describe an indoor or outdoor animal activity area.
- Required `properties.surface_type` and set `Unknown` as its planned SQL default.
- Added value limits for coordinates, Opportunity Scores, and confidence scores.
- Added timestamp defaults, unique constraints, search indexes, and restrictive foreign-key rules for the future SQL.
- Documented how the server-rendered interface should display missing Address, Property, score, and contact values.
