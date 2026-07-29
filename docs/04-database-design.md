# Database Design Decisions

Version: 1.2

## Purpose

This file explains why the Stage 1 logical database is organized the way it is.

Turf Facility Finder helps turf vendors find animal-related Facilities that may benefit from synthetic turf. `05-database-schema.md` is the main file to trust for exact table names, field names, and relationships.

**MVP** means the smallest useful first version of the project.

---

## Goals for the Stage 1 MVP Schema

The logical database should:

- distinguish an operating Organization from each physical Facility
- store surface and size facts for individual Facility Areas
- keep Evidence, Score Reasons, and Opportunity Scores explainable
- separate Vendor companies from individual Users
- support one simple saved-leads collection per Vendor
- support city and state filtering first and radius search later
- stay small enough to understand and translate into MySQL after approval

These decisions add a small number of tables now. The tradeoff is worthwhile because they avoid difficult restructuring when the first multi-location organization, multi-area facility, explainable score, or multi-user vendor is added.

---

## How the Data Is Organized

### Organizations and Facilities Have Different Jobs

`organizations` stores the operating business or organization. `facilities` stores searchable physical locations.

Example:

```text
Organization: Paws & Play Pet Resorts
Facility: Paws & Play – Easton
Facility: Paws & Play – Bethlehem
```

Every Facility belongs to one Organization, even when the Organization has only one location. This supports multi-location lead signals without adding parent companies, subsidiaries, franchise contracts, ownership history, or headquarters management.

Lead opportunities are mainly evaluated at the Facility and Facility Area levels because installation conditions vary by location and area.

---

### One Address Is Assigned to Each Facility

The MVP gives each Facility one Address through `facilities.address_id`. That Address is not shared with another Facility.

The Address uses `address_line_1`, `address_line_2`, `city`, `state_code`, `postal_code`, and `country_code` so location names are consistent. City and state filtering can be implemented first.

Latitude and longitude are stored now even though radius search is deferred. Coordinates are stable location facts, and storing them before radius searching avoids changing the Address structure later.

State and radius preferences should be tested with a real turf vendor before advanced territory modeling is finalized. Vendor territories, GIS polygons, drive-time calculations, county boundaries, ZIP-code territories, and map-provider-specific schemas are deferred.

---

### Facility Areas Replace the Old Property Record

The earlier design allowed only one broad site record per Facility. That would force a Facility with an indoor rubber training room and an outdoor grass play yard into one surface, size, and environment.

`facility_areas` stores each relevant area separately. Surface type, environment, estimated size, condition, fencing, covering, measurement method, and measurement confidence therefore describe the correct physical area.

One Facility may have many Facility Areas. Search-result cards may still stay compact:

- displayed total estimated animal-use area sums measured, known animal-use Areas across indoor, outdoor, and covered-outdoor environments
- `area_type = unknown` is excluded, and a missing total displays as Size unknown
- one known surface displays its surface, several known surfaces display Mixed, and no known surface displays Surface unknown

Those are calculated display summaries, not new Facility-level surface or size fields.

The old `properties` table is replaced rather than retained. Parking, parcel size, and general building-level property data are deferred until vendor testing shows that they improve lead discovery.

---

### Evidence, Score Reasons, and Scores Form Three Layers

The scoring model is intentionally simple and explainable:

1. `evidence` records what was discovered, where it was found, when it was observed or collected, and research confidence.
2. `opportunity_score_reasons` interprets relevant Evidence as a named positive or negative signal.
3. `opportunity_scores` summarizes those Reasons into a numeric score when available and a High, Medium, Low, or Unrated rating.

A Score Reason may reference one Evidence record. One Evidence record may support several Score Reasons over time.

The main search-results page only needs High, Medium, or Low opportunity badges. An Unrated evaluation or a Facility without a Score does not show one of those badges. When a Facility has several Scores, the newest `calculated_at` is current; the highest `opportunity_score_id` breaks an equal-time tie. A future Facility details page may show Score Reasons under “Why this lead?”, “Opportunity signals”, or “Reasons for this rating.”

Automated calculations, machine learning, AI-generated explanations, vendor-specific scoring, recalculation jobs, historical score-run tables, and scoring configuration interfaces are deferred.

---

### Evidence Can Describe a Facility Area

Every Evidence record belongs to a Facility. `evidence.facility_area_id` is optional:

- empty means the Evidence describes the Facility generally
- present means the Evidence describes one particular Facility Area

When present, the Facility Area must belong to the same Facility. This keeps the model understandable while allowing evidence such as “the rear play yard has worn grass” to support an area-specific fact and a Score Reason.

Each Evidence and Photo identifies a Data Source. The Data Source stores the general provider and collection method. `evidence.source_url` stores the exact page or item when one exists.

---

### Vendors and Users Have Different Jobs

`vendors` stores the turf company and its subscription state. `users` stores an individual person's login identity. `vendor_users` connects them and records a simple role.

This prevents shared company passwords and allows more than one User later. The logical structure supports many Users per Vendor, but the initial MVP may limit each Vendor to one User and each User to one Vendor.

Employee invitations, advanced permissions, role-management interfaces, subscription billing, and payment processing are deferred.

---

### Saved Leads Belong to the Vendor

`saved_leads` connects a Vendor to a saved Facility and records which User saved it. The unique combination of `vendor_id` and `facility_id` prevents duplicate saves for the same company.

This creates one simple saved-leads collection per Vendor. A separate `saved_lists` table is not needed for the MVP.

Custom lists, folders, pipelines, contact history, assignments, reminders, won/lost stages, and CRM activity tracking are deferred.

---

### Contacts and Users Are Not the Same

`contacts` stores public contact information for people or contact points at a lead Facility. `users` stores people authorized to log in to Turf Facility Finder.

Keeping them separate prevents a Facility manager discovered during research from being treated as an application account.

Search-result cards use only `facilities.primary_phone`. They do not search Contact records for an alternative number. When the Facility phone is missing, the card displays Phone unavailable. Detailed Contact information belongs on a future Facility details page.

---

## Relationship Overview

```text
Organization
└── Facilities
    ├── Address
    ├── Facility Type
    ├── Facility Areas
    ├── Contacts
    ├── Photos ── Data Source
    ├── Evidence ── Data Source
    │   └── optional Facility Area
    └── Opportunity Scores
        └── Opportunity Score Reasons ── optional Evidence

Vendor
├── Vendor Users ── Users
└── Saved Leads ── Facilities
```

---

## Decisions to Remember

### Decision 001: One Organization can operate many Facilities

Every Facility has one Organization, including single-location businesses.

### Decision 002: One physical location gets one Facility record

Different locations can have different Addresses, Facility Areas, Evidence, and scores.

### Decision 003: One Facility has one Address for the MVP

The Facility references its Address. City and state filtering comes first; coordinates prepare for later radius search.

### Decision 004: Facility Areas own turf-related physical facts

Surface, environment, estimated size, and condition are not assigned to the whole Facility.

### Decision 005: Missing area research stays unknown

Use an approved `unknown` value or an optional empty value as documented. Do not replace missing research with zero, an empty string, or a made-up fact.

### Decision 006: Scores remain separate and explainable

Scores can change. Each score has Reasons, and Reasons may reference Evidence.

### Decision 007: Vendor companies are separate from individual Users

Company access and subscription state belong to Vendors. Login identity belongs to Users.

### Decision 008: Saved Leads are Vendor-scoped

One Vendor cannot save the same Facility twice. Custom lists are deferred.

### Decision 009: Closed Facilities remain research records

A closed Facility should normally use `temporarily_closed` or `permanently_closed` rather than being removed. This reduces duplicate rediscovery.

### Decision 010: Stage 1 remains a logical design

MySQL data types, indexes, deletion actions, migrations, seed data, Express routes, EJS templates, JavaScript, APIs, and authentication behavior are Stage 2 or later implementation decisions.

---

## Explicitly Deferred

- parent companies, subsidiaries, franchise agreements, and ownership history
- parcel, parking, and general building/property records
- custom saved lists, folders, pipelines, and CRM activity
- employee invitations, advanced permissions, and role-management screens
- subscription billing, payment processing, and pricing behavior
- vendor territories, GIS polygons, radius-search behavior, and drive-time calculations
- automated imports, scraping, map APIs, and satellite-image analysis
- automated scoring, score-factor configuration, recalculation jobs, machine learning, and AI explanations
- outreach, notifications, proposals, and installation or maintenance history

---

## Simple Rule to Follow

Store each fact at the Organization, Facility, or Facility Area level where it belongs; record the supporting Evidence; explain the Score Reasons; and keep Vendor companies separate from their Users.
