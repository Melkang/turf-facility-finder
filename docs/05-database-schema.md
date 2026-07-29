# Turf Facility Finder

## Database Schema

Version: 1.2

Status: Stage 1 logical design approved and translated into Stage 2 MySQL schema scripts

---

## 1. Purpose

This is the main planning document for the Turf Facility Finder database. It defines the Stage 1 MVP tables, logical columns, keys, and relationships.

This file is not SQL. It does not create MySQL tables, migrations, sample records, application routes, authentication, or scoring automation.

If two database documents disagree, use this file as the correct Stage 1 version. The Domain Model, Data Dictionary, Database Design Decisions, and ERD should match it.

**MVP** means the smallest useful first version of the project.

---

## 2. Main Database Goals

The logical schema should:

- connect multiple physical Facilities to one operating Organization
- give every Facility one Address and one Facility Type
- store turf facts for individual Facility Areas
- preserve Evidence and explain each Opportunity Score through Score Reasons
- separate Vendor companies from individual Users
- give each Vendor one simple saved-leads collection
- support city and state filtering before advanced territory or radius features
- remain understandable and ready to translate into MySQL after approval

---

## 3. Naming and Logical-Key Standards

- Table and column names use lowercase snake_case.
- Table names use plural nouns.
- A primary key uniquely identifies one record.
- A foreign key points to an existing record in another table.
- A unique rule prevents a value or combination from being repeated.
- Timestamps ending in `_at` record when an event occurred.
- Optional booleans may distinguish true, false, and not yet confirmed.

This Stage 1 document uses logical types such as identifier, short text, whole number, decimal number, boolean, URL, and date/time. The MySQL-specific types and constraints are defined separately in the Stage 2 migration files.

---

## 4. Current Stage 1 MVP Table List

The tables appear in practical dependency order:

1. `organizations`
2. `facility_types`
3. `addresses`
4. `facilities`
5. `facility_areas`
6. `contacts`
7. `data_sources`
8. `evidence`
9. `photos`
10. `opportunity_scores`
11. `opportunity_score_reasons`
12. `vendors`
13. `users`
14. `vendor_users`
15. `saved_leads`

---

## 5. Relationship Overview

```text
Organization
└── Facilities
    ├── Address
    ├── Facility Type
    ├── Facility Areas
    ├── Contacts
    ├── Photos ── Data Source
    ├── Evidence ── Data Source
    │   └── optionally describes a Facility Area
    └── Opportunity Scores
        └── Opportunity Score Reasons ── optional supporting Evidence

Vendor
├── Vendor Users ── Users
└── Saved Leads ── Facilities
```

---

## 6. Table Definitions

### `organizations`

#### Purpose

Stores the business, company, municipal department, nonprofit, franchise operator, or other organization responsible for one or more physical Facilities.

#### Columns

| Column | Logical type | Required | Key / relationship |
| --- | --- | --- | --- |
| organization_id | identifier | Yes | Primary key |
| organization_name | short text | Yes | — |
| website_url | URL | No | — |
| created_at | date/time | Yes | — |
| updated_at | date/time | Yes | — |

#### Rules

- One Organization may operate many Facilities.
- Every Facility belongs to one Organization.
- Single-location independent businesses still receive an Organization record.
- Parent companies, subsidiaries, franchise agreements, ownership history, and headquarters management are not modeled.

---

### `facility_types`

#### Purpose

Stores the approved list of Facility categories so names remain consistent.

#### Columns

| Column | Logical type | Required | Key / relationship |
| --- | --- | --- | --- |
| facility_type_id | identifier | Yes | Primary key |
| type_name | short text | Yes | Unique |
| description | long text | No | — |
| created_at | date/time | Yes | — |
| updated_at | date/time | Yes | — |

#### Approved values

Dog Daycare, Dog Boarding, Kennel, Dog Training Center, Canine Sports Facility, Animal Shelter, Animal Rescue, Adoption Center, Pet Resort, Dog Park, Mixed Animal Facility, Other, and Unknown.

---

### `addresses`

#### Purpose

Stores a physical location assigned to one Facility.

#### Columns

| Column | Logical type | Required | Key / relationship |
| --- | --- | --- | --- |
| address_id | identifier | Yes | Primary key |
| address_line_1 | short text | No | — |
| address_line_2 | short text | No | — |
| city | short text | Yes | — |
| state_code | short text | Yes | — |
| postal_code | short text | No | — |
| country_code | short text | Yes | — |
| latitude | decimal number | No | From -90 through 90 when present |
| longitude | decimal number | No | From -180 through 180 when present |
| created_at | date/time | Yes | — |
| updated_at | date/time | Yes | — |

#### Rules

- Each Facility has one Address for the MVP.
- `facilities.address_id` is unique so an Address is not shared by multiple Facilities.
- Address lines and postal code may be missing for locations such as parks.
- City and state filtering may be implemented first.
- Coordinates support a future radius search but do not create a territory or GIS model.

---

### `facilities`

#### Purpose

Stores one searchable physical location that may be a turf sales opportunity.

#### Columns

| Column | Logical type | Required | Key / relationship |
| --- | --- | --- | --- |
| facility_id | identifier | Yes | Primary key |
| organization_id | identifier | Yes | Foreign key to `organizations.organization_id` |
| facility_type_id | identifier | Yes | Foreign key to `facility_types.facility_type_id` |
| address_id | identifier | Yes | Unique foreign key to `addresses.address_id` |
| facility_name | short text | Yes | — |
| primary_website | URL | No | Location-specific website |
| primary_phone | short text | No | Public location phone and the only phone source for search-result cards |
| google_place_id | short text | No | Unique when present |
| status | controlled text | Yes | `active`, `temporarily_closed`, `permanently_closed`, or `unknown` |
| last_verified_at | date/time | No | — |
| created_at | date/time | Yes | — |
| updated_at | date/time | Yes | — |

#### Rules

- One record represents one physical location.
- The Organization represents the operator; the Facility represents the searchable location.
- A Facility may have many Facility Areas, Contacts, Evidence records, Photos, Opportunity Scores, and Saved Leads.
- Lead opportunities are mainly evaluated at the Facility and Facility Area levels.
- A search-result card uses `primary_phone` directly. If it is empty, the card displays Phone unavailable rather than substituting a Contact record.

---

### `facility_areas`

#### Purpose

Stores individual indoor or outdoor areas within a Facility that may represent separate turf installation, replacement, repair, or maintenance opportunities.

#### Columns

| Column | Logical type | Required | Key / relationship |
| --- | --- | --- | --- |
| facility_area_id | identifier | Yes | Primary key |
| facility_id | identifier | Yes | Foreign key to `facilities.facility_id` |
| area_name | short text | No | — |
| area_type | controlled text | Yes | See approved values |
| environment_type | controlled text | Yes | See approved values |
| surface_type | controlled text | Yes | See approved values |
| estimated_area_sqft | whole number | No | Greater than zero when present |
| synthetic_turf_present | boolean | No | True, false, or not confirmed |
| fenced | boolean | No | True, false, or not confirmed |
| covered | boolean | No | True, false, or not confirmed |
| condition_rating | controlled text | Yes | See approved values |
| measurement_method | controlled text | Yes | See approved values |
| measurement_confidence | controlled text | Yes | See approved values |
| created_at | date/time | Yes | — |
| updated_at | date/time | Yes | — |

#### Approved values

- `area_type`: `play_yard`, `exercise_run`, `training_area`, `sports_area`, `relief_area`, `unknown`
- `environment_type`: `indoor`, `outdoor`, `covered_outdoor`, `unknown`
- `surface_type`: `grass`, `synthetic_turf`, `mixed`, `gravel`, `concrete`, `rubber`, `dirt`, `other`, `unknown`
- `condition_rating`: `good`, `fair`, `poor`, `unknown`
- `measurement_method`: `reported`, `estimated_from_imagery`, `estimated_from_map`, `manual_measurement`, `unknown`
- `measurement_confidence`: `high`, `medium`, `low`, `unknown`

#### Rules

- One Facility may have many Facility Areas.
- Each Facility Area belongs to one Facility.
- Surface and estimated size belong to the specific Facility Area, not the whole Facility.
- One Facility may have several surfaces and both indoor and outdoor areas.
- Parcel size, parking, and general building-level property data are deferred.

---

### `contacts`

#### Purpose

Stores public contact information associated with a lead Facility.

#### Columns

| Column | Logical type | Required | Key / relationship |
| --- | --- | --- | --- |
| contact_id | identifier | Yes | Primary key |
| facility_id | identifier | Yes | Foreign key to `facilities.facility_id` |
| contact_name | short text | No | — |
| job_title | short text | No | — |
| email | short text | No | — |
| phone | short text | No | — |
| is_primary | boolean | Yes | — |
| created_at | date/time | Yes | — |
| updated_at | date/time | Yes | — |

#### Rules

- One Facility may have many Contacts.
- At least one of contact name, email, or phone should be present.
- Contacts at lead Facilities are separate from application Users.

---

### `data_sources`

#### Purpose

Stores where imported information, Photos, or Evidence came from.

#### Columns

| Column | Logical type | Required | Key / relationship |
| --- | --- | --- | --- |
| data_source_id | identifier | Yes | Primary key |
| source_name | short text | Yes | Unique with `collection_method` |
| collection_method | controlled text | Yes | Unique with `source_name` |
| base_url | URL | No | — |
| last_imported_at | date/time | No | — |
| created_at | date/time | Yes | — |
| updated_at | date/time | Yes | — |

#### Approved collection methods

`api`, `web_scrape`, `manual_research`, `file_import`, `user_submitted`, and `other`.

---

### `evidence`

#### Purpose

Stores what was observed, where it was found, when it was observed or collected, confidence, and source attribution.

#### Columns

| Column | Logical type | Required | Key / relationship |
| --- | --- | --- | --- |
| evidence_id | identifier | Yes | Primary key |
| facility_id | identifier | Yes | Foreign key to `facilities.facility_id` |
| facility_area_id | identifier | No | Foreign key to `facility_areas.facility_area_id` |
| data_source_id | identifier | Yes | Foreign key to `data_sources.data_source_id` |
| evidence_type | controlled text | Yes | See approved values |
| description | long text | Yes | What was observed |
| source_url | URL | No | Exact supporting page or item |
| confidence_score | decimal number | Yes | From 0 through 100 |
| observed_at | date/time | No | When the condition or event was observed |
| collected_at | date/time | Yes | When it entered the research record |
| created_at | date/time | Yes | — |
| updated_at | date/time | Yes | — |

#### Approved evidence types

`business_listing`, `website`, `review`, `photo`, `satellite_image`, `street_view`, `social_media_post`, `news_article`, `public_record`, `manual_observation`, and `other`.

#### Rules

- One Facility may have many Evidence records.
- Evidence may describe the Facility generally or one particular Facility Area.
- When `facility_area_id` is present, the referenced Facility Area must belong to the same Facility.
- Each Evidence record identifies one Data Source.
- One Evidence record may support many Opportunity Score Reasons over time.

---

### `photos`

#### Purpose

Stores publicly available image references associated with a Facility.

#### Columns

| Column | Logical type | Required | Key / relationship |
| --- | --- | --- | --- |
| photo_id | identifier | Yes | Primary key |
| facility_id | identifier | Yes | Foreign key to `facilities.facility_id` |
| data_source_id | identifier | Yes | Foreign key to `data_sources.data_source_id` |
| photo_url | URL | Yes | — |
| caption | short text | No | — |
| created_at | date/time | Yes | — |

#### Rules

- One Facility may have many Photos.
- Each Photo points to one Data Source.

---

### `opportunity_scores`

#### Purpose

Stores the summarized result of an evaluation for a Facility.

#### Columns

| Column | Logical type | Required | Key / relationship |
| --- | --- | --- | --- |
| opportunity_score_id | identifier | Yes | Primary key |
| facility_id | identifier | Yes | Foreign key to `facilities.facility_id` |
| score | decimal number | No | From 0 through 100 when present |
| rating | controlled text | Yes | `high`, `medium`, `low`, or `unrated` |
| score_version | short text | Yes | Version of the interpretation used |
| calculated_at | date/time | Yes | — |
| created_at | date/time | Yes | — |
| updated_at | date/time | Yes | — |

#### Rules

- One Facility may have many Opportunity Scores.
- The newest `calculated_at` value is the current summarized evaluation.
- When two Scores have the same `calculated_at`, the highest `opportunity_score_id` is current.
- An `unrated` record may have no numeric score.
- High, Medium, and Low thresholds still require product-owner approval before automated scoring is designed.

---

### `opportunity_score_reasons`

#### Purpose

Stores individual reasons that contributed to a Facility's Opportunity Score and connects those Reasons to supporting Evidence when available.

#### Columns

| Column | Logical type | Required | Key / relationship |
| --- | --- | --- | --- |
| opportunity_score_reason_id | identifier | Yes | Primary key |
| opportunity_score_id | identifier | Yes | Foreign key to `opportunity_scores.opportunity_score_id` |
| evidence_id | identifier | No | Foreign key to `evidence.evidence_id` |
| reason_code | short text | Yes | Stable code |
| reason_label | short text | Yes | Human-readable explanation |
| points | signed number | Yes | Positive, zero, or negative contribution |
| created_at | date/time | Yes | — |

#### Example reason codes

- `NATURAL_GRASS_PRESENT`
- `LARGE_PLAY_AREA`
- `MUD_OR_DRAINAGE_CONCERN`
- `EXISTING_TURF_REPLACEMENT`
- `RECENT_EXPANSION`
- `MULTI_LOCATION_ORGANIZATION`
- `STALE_EVIDENCE`
- `SURFACE_UNKNOWN`

Example:

```text
reason_code = LARGE_PLAY_AREA
reason_label = Large animal-use play area
points = 20
```

#### Rules

- One Opportunity Score has one or more Opportunity Score Reasons.
- Each Reason belongs to one Opportunity Score.
- A Reason may reference one Evidence record.
- One Evidence record may support multiple Reasons over time.
- Evidence records what was discovered, Reasons interpret it, and the Opportunity Score summarizes it.

---

### `vendors`

#### Purpose

Stores a turf company that uses Turf Facility Finder.

#### Columns

| Column | Logical type | Required | Key / relationship |
| --- | --- | --- | --- |
| vendor_id | identifier | Yes | Primary key |
| company_name | short text | Yes | — |
| subscription_status | controlled text | Yes | `active` or `inactive` for MVP access |
| subscription_plan | short text | No | Reserved for later billing design |
| created_at | date/time | Yes | — |
| updated_at | date/time | Yes | — |

#### Rules

- The customer and subscription relationship belongs to the Vendor company.
- Subscription billing and payment processing are deferred.

---

### `users`

#### Purpose

Stores an individual person who can log in to Turf Facility Finder.

#### Columns

| Column | Logical type | Required | Key / relationship |
| --- | --- | --- | --- |
| user_id | identifier | Yes | Primary key |
| email | short text | Yes | Unique |
| password_hash | short text | Yes | — |
| first_name | short text | Yes | — |
| last_name | short text | Yes | — |
| status | controlled text | Yes | `active` or `inactive` |
| created_at | date/time | Yes | — |
| updated_at | date/time | Yes | — |

#### Rules

- Login credentials belong to an individual User, not to the Vendor company.
- Shared company passwords are not part of the design.
- Stage 1 defines fields only; authentication and password-handling code are not implemented.

---

### `vendor_users`

#### Purpose

Associates individual Users with the Vendor company they are authorized to access.

#### Columns

| Column | Logical type | Required | Key / relationship |
| --- | --- | --- | --- |
| vendor_id | identifier | Yes | Composite primary key; foreign key to `vendors.vendor_id` |
| user_id | identifier | Yes | Composite primary key; unique foreign key to `users.user_id` for the MVP |
| role | controlled text | Yes | `owner`, `admin`, or `member` |
| created_at | date/time | Yes | — |

#### Rules

- One Vendor can have many Users through Vendor Users.
- One User belongs to one Vendor for the MVP.
- The initial application may limit each Vendor to one User.
- Employee invitations, advanced permissions, and role-management interfaces are deferred.

---

### `saved_leads`

#### Purpose

Stores Facilities a Vendor has saved for later review.

#### Columns

| Column | Logical type | Required | Key / relationship |
| --- | --- | --- | --- |
| saved_lead_id | identifier | Yes | Primary key |
| vendor_id | identifier | Yes | Foreign key to `vendors.vendor_id` |
| facility_id | identifier | Yes | Foreign key to `facilities.facility_id` |
| saved_by_user_id | identifier | Yes | Foreign key to `users.user_id` |
| notes | long text | No | — |
| saved_at | date/time | Yes | — |

#### Rules

- One Vendor may save many Facilities.
- One Facility may be saved by many Vendors.
- One User may save many leads on behalf of the User's Vendor.
- The combination of `vendor_id` and `facility_id` is unique.
- `saved_by_user_id` must identify a User associated with `vendor_id`.
- The MVP uses one saved-leads collection per Vendor; there is no `saved_lists` table.

---

## 7. Complete Foreign-Key Summary

| Child column | Parent column |
| --- | --- |
| `facilities.organization_id` | `organizations.organization_id` |
| `facilities.facility_type_id` | `facility_types.facility_type_id` |
| `facilities.address_id` | `addresses.address_id` |
| `facility_areas.facility_id` | `facilities.facility_id` |
| `contacts.facility_id` | `facilities.facility_id` |
| `evidence.facility_id` | `facilities.facility_id` |
| `evidence.facility_area_id` | `facility_areas.facility_area_id` |
| `evidence.data_source_id` | `data_sources.data_source_id` |
| `photos.facility_id` | `facilities.facility_id` |
| `photos.data_source_id` | `data_sources.data_source_id` |
| `opportunity_scores.facility_id` | `facilities.facility_id` |
| `opportunity_score_reasons.opportunity_score_id` | `opportunity_scores.opportunity_score_id` |
| `opportunity_score_reasons.evidence_id` | `evidence.evidence_id` |
| `vendor_users.vendor_id` | `vendors.vendor_id` |
| `vendor_users.user_id` | `users.user_id` |
| `saved_leads.vendor_id` | `vendors.vendor_id` |
| `saved_leads.facility_id` | `facilities.facility_id` |
| `saved_leads.saved_by_user_id` | `users.user_id` |

---

## 8. Logical Unique Rules

- `facility_types.type_name`
- `facilities.address_id`
- `facilities.google_place_id` when present
- combination of `data_sources.source_name` and `data_sources.collection_method`
- `users.email`
- `vendor_users.user_id` for the MVP one-Vendor-per-User rule
- combination of `saved_leads.vendor_id` and `saved_leads.facility_id`

---

## 9. Search and Display Decisions

- Initial location filters may use `addresses.state_code` and `addresses.city`.
- Future radius search may use `addresses.latitude` and `addresses.longitude`.
- A card's total estimated animal-use area sums non-empty `facility_areas.estimated_area_sqft` values for `play_yard`, `exercise_run`, `training_area`, `sports_area`, and `relief_area`.
- Indoor, outdoor, and covered-outdoor Areas are included; `area_type = unknown` is excluded.
- When no included Area has a size, the card displays Size unknown.
- The surface summary ignores `surface_type = unknown` when a known surface exists.
- One distinct known surface displays that surface, several known surfaces display Mixed, and no known surface displays Surface unknown.
- The main search-results page uses only High, Medium, or Low opportunity badges.
- An Unrated evaluation or a Facility without a Score does not show one of those opportunity badges.
- Result cards use only `facilities.primary_phone`; missing values display as Phone unavailable, and detailed Contacts are deferred to a Facility details page.
- A future details page may show Score Reasons as “Why this lead?”, “Opportunity signals”, or “Reasons for this rating.”
- Missing area size, surface, coordinates, score, phone, or website must not be replaced with made-up values.

---

## 10. Deferred Tables and Features

The following are not part of the current MVP schema:

- `properties` or another general property table
- `saved_lists`, custom folders, or list-sharing tables
- parent-company, subsidiary, franchise, ownership-history, or headquarters tables
- parcel, parking, and building-level property fields
- territory, county-boundary, ZIP-code territory, GIS polygon, drive-time, or map-provider schemas
- employee invitations, permission rules, role-management screens, or shared passwords
- billing, payment, pricing, invoice, or subscription-event tables
- lead pipelines, assignments, contact history, reminders, won/lost stages, or CRM activity
- scoring-factor configuration, score-run history, or recalculation-job tables
- social profiles, search history, visits, proposals, outreach, or notification tables
- automated imports, scraping, satellite analysis, machine learning, or AI-generated explanations

The data needs for deferred features should be revisited only after the initial search and saved-lead workflow is tested with a real turf vendor.
