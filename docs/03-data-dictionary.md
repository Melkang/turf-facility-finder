# Turf Facility Finder

## Data Dictionary

Version: 1.2

---

## Purpose

Use this file to look up what each logical database field means, what kind of value it stores, whether it is required, and how it connects to other records.

`05-database-schema.md` is the main file to trust if two database documents disagree. This is a logical design, not MySQL table-creation syntax.

## How to Read the Tables

- **Column** is the planned snake_case field name.
- **Logical type** describes the value without selecting a MySQL type.
- **Required** tells whether every record must have a value.
- **Key** identifies a primary key (PK), foreign key (FK), unique rule (UQ), or no key (—).
- **Purpose / accepted values** explains the field and lists controlled values where appropriate.

---

## Entity: Organization (`organizations`)

Stores the business, municipal department, nonprofit, franchise operator, or other organization responsible for one or more physical Facilities.

| Column | Logical type | Required | Key | Purpose / accepted values |
| --- | --- | --- | --- | --- |
| organization_id | identifier | Yes | PK | Unique Organization identifier |
| organization_name | short text | Yes | — | Operating business or organization name |
| website_url | URL | No | — | Organization-level website |
| created_at | date/time | Yes | — | Record creation time |
| updated_at | date/time | Yes | — | Most recent record update |

Every Facility belongs to one Organization, including a single-location independent business.

---

## Entity: Facility Type (`facility_types`)

Stores the approved list of Facility categories.

| Column | Logical type | Required | Key | Purpose / accepted values |
| --- | --- | --- | --- | --- |
| facility_type_id | identifier | Yes | PK | Unique Facility Type identifier |
| type_name | short text | Yes | UQ | Approved category name |
| description | long text | No | — | Optional beginner-friendly explanation |
| created_at | date/time | Yes | — | Record creation time |
| updated_at | date/time | Yes | — | Most recent record update |

Approved first-version values are Dog Daycare, Dog Boarding, Kennel, Dog Training Center, Canine Sports Facility, Animal Shelter, Animal Rescue, Adoption Center, Pet Resort, Dog Park, Mixed Animal Facility, Other, and Unknown.

---

## Entity: Address (`addresses`)

Stores one physical location that can be assigned to one Facility.

| Column | Logical type | Required | Key | Purpose / accepted values |
| --- | --- | --- | --- | --- |
| address_id | identifier | Yes | PK | Unique Address identifier |
| address_line_1 | short text | No | — | Street address or location description |
| address_line_2 | short text | No | — | Suite, unit, building, or other second line |
| city | short text | Yes | — | City used for initial location filtering |
| state_code | short text | Yes | — | State or region code used for initial filtering |
| postal_code | short text | No | — | ZIP or postal code |
| country_code | short text | Yes | — | Country code; use a consistent standard when implemented |
| latitude | decimal number | No | — | Coordinate from -90 through 90 for future radius search |
| longitude | decimal number | No | — | Coordinate from -180 through 180 for future radius search |
| created_at | date/time | Yes | — | Record creation time |
| updated_at | date/time | Yes | — | Most recent record update |

Each Facility has one Address for the MVP. `facilities.address_id` is unique so the same Address cannot be assigned to more than one Facility.

City and state filtering can be implemented first. Coordinates are stored before radius searching is implemented so the Address structure will not need to change later.

---

## Entity: Facility (`facilities`)

Stores one searchable physical location that may be a synthetic turf sales opportunity.

| Column | Logical type | Required | Key | Purpose / accepted values |
| --- | --- | --- | --- | --- |
| facility_id | identifier | Yes | PK | Unique Facility identifier |
| organization_id | identifier | Yes | FK | References `organizations.organization_id` |
| facility_type_id | identifier | Yes | FK | References `facility_types.facility_type_id` |
| address_id | identifier | Yes | FK, UQ | References `addresses.address_id`; one Address per Facility and no sharing |
| facility_name | short text | Yes | — | Location name, such as Paws & Play – Easton |
| primary_website | URL | No | — | Location-specific website when different or more useful than the Organization website |
| primary_phone | short text | No | — | Public location phone number and the only phone source for search-result cards |
| google_place_id | short text | No | UQ | External Google Maps Place ID when known |
| status | controlled text | Yes | — | `active`, `temporarily_closed`, `permanently_closed`, or `unknown` |
| last_verified_at | date/time | No | — | Most recent Facility verification |
| created_at | date/time | Yes | — | Record creation time |
| updated_at | date/time | Yes | — | Most recent record update |

The Organization is the operating business. The Facility is the physical location. Turf opportunities are mainly evaluated at the Facility and Facility Area levels.

---

## Entity: Facility Area (`facility_areas`)

Stores an individual indoor or outdoor area within a Facility that may represent a separate turf opportunity.

| Column | Logical type | Required | Key | Purpose / accepted values |
| --- | --- | --- | --- | --- |
| facility_area_id | identifier | Yes | PK | Unique Facility Area identifier |
| facility_id | identifier | Yes | FK | References `facilities.facility_id` |
| area_name | short text | No | — | Human-readable label such as Rear Play Yard |
| area_type | controlled text | Yes | — | `play_yard`, `exercise_run`, `training_area`, `sports_area`, `relief_area`, or `unknown` |
| environment_type | controlled text | Yes | — | `indoor`, `outdoor`, `covered_outdoor`, or `unknown` |
| surface_type | controlled text | Yes | — | `grass`, `synthetic_turf`, `mixed`, `gravel`, `concrete`, `rubber`, `dirt`, `other`, or `unknown` |
| estimated_area_sqft | whole number | No | — | Estimated area in square feet; greater than zero when present |
| synthetic_turf_present | boolean | No | — | True, false, or not yet confirmed |
| fenced | boolean | No | — | True, false, or not yet confirmed |
| covered | boolean | No | — | True, false, or not yet confirmed |
| condition_rating | controlled text | Yes | — | `good`, `fair`, `poor`, or `unknown` |
| measurement_method | controlled text | Yes | — | `reported`, `estimated_from_imagery`, `estimated_from_map`, `manual_measurement`, or `unknown` |
| measurement_confidence | controlled text | Yes | — | `high`, `medium`, `low`, or `unknown` |
| created_at | date/time | Yes | — | Record creation time |
| updated_at | date/time | Yes | — | Most recent record update |

One Facility may have many Facility Areas. Surface, environment, condition, and estimated size describe the area, not the whole Facility.

A result card displays total estimated animal-use area. It sums non-empty `estimated_area_sqft` values for `play_yard`, `exercise_run`, `training_area`, `sports_area`, and `relief_area` records across indoor, outdoor, and covered-outdoor environments. It excludes `area_type = unknown`. If no included Area has a size, the card displays Size unknown.

For the result-card surface badge, `surface_type = unknown` is ignored when at least one known surface exists. One distinct known surface displays that surface. More than one distinct known surface displays Mixed. When no known surface exists, the card displays Surface unknown. These size and surface summaries are calculated display values, not separate stored Facility facts.

---

## Entity: Contact (`contacts`)

Stores public contact information associated with a lead Facility.

| Column | Logical type | Required | Key | Purpose / accepted values |
| --- | --- | --- | --- | --- |
| contact_id | identifier | Yes | PK | Unique Contact identifier |
| facility_id | identifier | Yes | FK | References `facilities.facility_id` |
| contact_name | short text | No | — | Person or contact-point name |
| job_title | short text | No | — | Role such as General Manager |
| email | short text | No | — | Public email address |
| phone | short text | No | — | Public phone number |
| is_primary | boolean | Yes | — | Whether this is the preferred Facility contact |
| created_at | date/time | Yes | — | Record creation time |
| updated_at | date/time | Yes | — | Most recent record update |

At least one of `contact_name`, `email`, or `phone` should be present. Contacts at lead Facilities are not application Users. Search-result cards do not use Contact records as phone-number fallbacks; they use only `facilities.primary_phone`. Detailed Contacts are deferred to a Facility details page.

---

## Entity: Data Source (`data_sources`)

Stores the provider and collection method for imported or researched information.

| Column | Logical type | Required | Key | Purpose / accepted values |
| --- | --- | --- | --- | --- |
| data_source_id | identifier | Yes | PK | Unique Data Source identifier |
| source_name | short text | Yes | UQ with `collection_method` | Provider such as Google Maps or a business website |
| collection_method | controlled text | Yes | UQ with `source_name` | `api`, `web_scrape`, `manual_research`, `file_import`, `user_submitted`, or `other` |
| base_url | URL | No | — | General provider website |
| last_imported_at | date/time | No | — | Most recent import from this source |
| created_at | date/time | Yes | — | Record creation time |
| updated_at | date/time | Yes | — | Most recent record update |

`data_sources.base_url` identifies the general provider. `evidence.source_url` identifies the exact supporting page or item.

---

## Entity: Evidence (`evidence`)

Stores what was observed, where it was found, when it was observed or collected, its source attribution, and confidence.

| Column | Logical type | Required | Key | Purpose / accepted values |
| --- | --- | --- | --- | --- |
| evidence_id | identifier | Yes | PK | Unique Evidence identifier |
| facility_id | identifier | Yes | FK | References `facilities.facility_id` |
| facility_area_id | identifier | No | FK | Optionally references `facility_areas.facility_area_id` |
| data_source_id | identifier | Yes | FK | References `data_sources.data_source_id` |
| evidence_type | controlled text | Yes | — | `business_listing`, `website`, `review`, `photo`, `satellite_image`, `street_view`, `social_media_post`, `news_article`, `public_record`, `manual_observation`, or `other` |
| description | long text | Yes | — | What was observed |
| source_url | URL | No | — | Exact page, image, review, or record where it was found |
| confidence_score | decimal number | Yes | — | Research confidence from 0 through 100 |
| observed_at | date/time | No | — | When the underlying condition or event was observed, if known |
| collected_at | date/time | Yes | — | When the Evidence entered the research record |
| created_at | date/time | Yes | — | Record creation time |
| updated_at | date/time | Yes | — | Most recent record update |

When `facility_area_id` is present, that Facility Area must belong to the same Facility identified by `facility_id`.

---

## Entity: Photo (`photos`)

Stores a publicly available image reference associated with a Facility.

| Column | Logical type | Required | Key | Purpose / accepted values |
| --- | --- | --- | --- | --- |
| photo_id | identifier | Yes | PK | Unique Photo identifier |
| facility_id | identifier | Yes | FK | References `facilities.facility_id` |
| data_source_id | identifier | Yes | FK | References `data_sources.data_source_id` |
| photo_url | URL | Yes | — | Exact image location |
| caption | short text | No | — | Optional image description |
| created_at | date/time | Yes | — | Record creation time |

One Facility and one Data Source may each relate to many Photos.

---

## Entity: Opportunity Score (`opportunity_scores`)

Stores the summarized result of one Facility evaluation.

| Column | Logical type | Required | Key | Purpose / accepted values |
| --- | --- | --- | --- | --- |
| opportunity_score_id | identifier | Yes | PK | Unique Opportunity Score identifier |
| facility_id | identifier | Yes | FK | References `facilities.facility_id` |
| score | decimal number | No | — | Numeric summary from 0 through 100; may be empty when unrated |
| rating | controlled text | Yes | — | `high`, `medium`, `low`, or `unrated` |
| score_version | short text | Yes | — | Version label for the interpretation used |
| calculated_at | date/time | Yes | — | Evaluation time |
| created_at | date/time | Yes | — | Record creation time |
| updated_at | date/time | Yes | — | Most recent record update |

A Facility may have multiple Opportunity Scores. The newest `calculated_at` value identifies the current summarized evaluation. When two Scores have the same `calculated_at`, the Score with the highest `opportunity_score_id` is current.

Search-result cards display a badge only when the current rating is `high`, `medium`, or `low`. An `unrated` current Score or a Facility with no Score displays no opportunity badge.

---

## Entity: Opportunity Score Reason (`opportunity_score_reasons`)

Stores one reason that contributed to an Opportunity Score and optionally links it to supporting Evidence.

| Column | Logical type | Required | Key | Purpose / accepted values |
| --- | --- | --- | --- | --- |
| opportunity_score_reason_id | identifier | Yes | PK | Unique Opportunity Score Reason identifier |
| opportunity_score_id | identifier | Yes | FK | References `opportunity_scores.opportunity_score_id` |
| evidence_id | identifier | No | FK | Optionally references `evidence.evidence_id` |
| reason_code | short text | Yes | — | Stable machine-readable code |
| reason_label | short text | Yes | — | Beginner-friendly explanation |
| points | signed number | Yes | — | Positive, zero, or negative contribution |
| created_at | date/time | Yes | — | Record creation time |

Example codes include `NATURAL_GRASS_PRESENT`, `LARGE_PLAY_AREA`, `MUD_OR_DRAINAGE_CONCERN`, `EXISTING_TURF_REPLACEMENT`, `RECENT_EXPANSION`, `MULTI_LOCATION_ORGANIZATION`, `STALE_EVIDENCE`, and `SURFACE_UNKNOWN`.

Evidence records what was discovered. Score Reasons interpret the Evidence. Opportunity Scores summarize the Reasons.

---

## Entity: Vendor (`vendors`)

Stores a turf company that uses Turf Facility Finder.

| Column | Logical type | Required | Key | Purpose / accepted values |
| --- | --- | --- | --- | --- |
| vendor_id | identifier | Yes | PK | Unique Vendor company identifier |
| company_name | short text | Yes | — | Turf company name |
| subscription_status | controlled text | Yes | — | MVP access state: `active` or `inactive` |
| subscription_plan | short text | No | — | Plan label reserved for later billing work |
| created_at | date/time | Yes | — | Record creation time |
| updated_at | date/time | Yes | — | Most recent record update |

The customer and subscription relationship belongs to the Vendor. Billing behavior is deferred.

---

## Entity: User (`users`)

Stores one individual person who can log in to the application.

| Column | Logical type | Required | Key | Purpose / accepted values |
| --- | --- | --- | --- | --- |
| user_id | identifier | Yes | PK | Unique User identifier |
| email | short text | Yes | UQ | Individual login email |
| password_hash | short text | Yes | — | One-way password representation; never a shared company password |
| first_name | short text | Yes | — | User's first name |
| last_name | short text | Yes | — | User's last name |
| status | controlled text | Yes | — | `active` or `inactive` |
| created_at | date/time | Yes | — | Record creation time |
| updated_at | date/time | Yes | — | Most recent record update |

This document defines the logical field only. Authentication and password-handling code are not part of Stage 1.

---

## Entity: Vendor User (`vendor_users`)

Associates Users with the Vendor company they may access.

| Column | Logical type | Required | Key | Purpose / accepted values |
| --- | --- | --- | --- | --- |
| vendor_id | identifier | Yes | PK, FK | References `vendors.vendor_id`; part of the composite primary key |
| user_id | identifier | Yes | PK, FK, UQ | References `users.user_id`; one Vendor per User in the MVP |
| role | controlled text | Yes | — | `owner`, `admin`, or `member` |
| created_at | date/time | Yes | — | Association creation time |

One Vendor can have many Users in the logical design. The initial MVP may limit each Vendor to one User, and each User belongs to only one Vendor. Invitation screens, advanced permissions, and role-management interfaces are deferred.

---

## Entity: Saved Lead (`saved_leads`)

Stores Facilities a Vendor has saved for later review.

| Column | Logical type | Required | Key | Purpose / accepted values |
| --- | --- | --- | --- | --- |
| saved_lead_id | identifier | Yes | PK | Unique Saved Lead identifier |
| vendor_id | identifier | Yes | FK, UQ with `facility_id` | References `vendors.vendor_id` |
| facility_id | identifier | Yes | FK, UQ with `vendor_id` | References `facilities.facility_id` |
| saved_by_user_id | identifier | Yes | FK | References `users.user_id` |
| notes | long text | No | — | Optional Vendor note |
| saved_at | date/time | Yes | — | When the lead was saved |

The unique combination of `vendor_id` and `facility_id` prevents a Vendor from saving the same Facility twice. `saved_by_user_id` must identify a User associated with that Vendor.

The MVP has one simple saved-leads collection per Vendor. There is no current `saved_lists` entity.

---

## Deferred Data

The Stage 1 MVP schema does not include:

- parcel size, parking, or general building/property records
- custom saved lists, folders, or lead pipelines
- contact history, lead assignment, reminders, or won/lost stages
- vendor territory, county, ZIP-code, GIS polygon, or drive-time tables
- employee invitations or advanced role configuration
- subscription billing records
- scoring-factor configuration, score-run, or recalculation-job tables
- social profiles, search history, CRM activity, installation history, or maintenance history
