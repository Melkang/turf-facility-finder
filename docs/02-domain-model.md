# Turf Facility Finder

## Domain Model

Version: 1.2

---

## Purpose

This file is a simple map of the main types of information in Turf Facility Finder and how they connect.

In database terms, these types of information are called **entities**. Most entities will become database tables later.

`05-database-schema.md` is the main file to trust if two database documents disagree. **MVP** means the smallest useful first version of the project.

---

## MVP Domain

```text
Organization
└── Facilities
    ├── Address
    ├── Facility Type
    ├── Facility Areas
    ├── Contacts
    ├── Photos ── Data Source
    ├── Evidence ── Data Source
    │   └── optionally describes one Facility Area
    └── Opportunity Scores
        └── Opportunity Score Reasons ── optional supporting Evidence

Vendor
├── Vendor Users ── Users
└── Saved Leads ── Facilities
```

An Organization represents the operating business. A Facility represents a searchable physical location. Facility and Facility Area records are the main levels at which turf opportunities are evaluated.

---

## Organization

An Organization stores the business, municipal department, nonprofit, franchise operator, or other organization responsible for one or more Facilities.

Example:

- Organization: Paws & Play Pet Resorts
- Facility: Paws & Play – Easton
- Facility: Paws & Play – Bethlehem

One Organization can operate many Facilities. Every Facility belongs to one Organization, including an independently owned business with only one location.

Parent-company hierarchies, subsidiaries, franchise agreements, ownership history, headquarters management, and corporate account management are not part of the MVP.

---

## Facility

A Facility represents one physical location that may be a synthetic turf sales opportunity.

A Facility:

- belongs to one Organization
- belongs to one Facility Type
- has one Address for the MVP
- may have many Facility Areas
- may have many Contacts
- may have many Photos
- may have many Evidence records
- may have many Opportunity Scores

Location-specific information belongs to the Facility. Organization-wide information belongs to the Organization.

---

## Facility Type

A Facility Type groups similar Facilities and prevents spelling variations.

Examples include Dog Daycare, Dog Boarding, Kennel, Animal Shelter, Pet Resort, Dog Park, Other, and Unknown.

One Facility Type may classify many Facilities. Each Facility uses one Facility Type.

---

## Address

An Address stores one Facility's physical location. It includes address lines, city, state code, postal code, country code, latitude, and longitude.

Each Facility has one Address for the MVP, and an Address is not shared by multiple Facilities. City and state filtering can be implemented first. Latitude and longitude are stored now so future radius searching does not require an address redesign.

Vendor territory tables, GIS polygons, drive-time calculations, county boundaries, ZIP-code territories, and map-provider-specific fields are deferred.

---

## Facility Area

A Facility Area is one indoor or outdoor area within a Facility that may have a separate installation, replacement, repair, or maintenance opportunity.

Examples include:

- play yard
- exercise run
- training area
- sports area
- relief area

Each Facility Area belongs to one Facility. One Facility may have several Facility Areas with different surface types, sizes, environments, conditions, or turf needs.

Surface type and estimated area belong to the Facility Area, not to the whole Facility. A search-result card calculates total estimated animal-use area by summing non-empty `estimated_area_sqft` values for known animal-use Area Types. Indoor, outdoor, and covered-outdoor Areas are included; only `area_type = unknown` is excluded.

For the surface badge, `unknown` is ignored when a known surface exists. One known surface displays that surface, several known surfaces display Mixed, and no known surface displays Surface unknown.

Parcel size, parking, and general building-level property data are deferred until vendor testing shows that they are useful.

---

## Contact

A Contact stores public contact information for a Facility, such as a manager, general office, phone number, or email address.

One Facility may have many Contacts. Contacts are people or public contact points at a lead Facility; they are different from Users who log in to Turf Facility Finder. Search-result cards use only `facilities.primary_phone`; detailed Contact records are reserved for a future Facility details page.

---

## Photo

A Photo stores a link to publicly available imagery connected to a Facility and identifies its Data Source.

One Facility may have many Photos. One Data Source may provide many Photos.

---

## Evidence

Evidence records what was discovered about a Facility, where it was found, when it was observed, and how confident the researcher is in the finding.

Each Evidence record:

- belongs to one Facility
- may describe one specific Facility Area
- points to one Data Source
- may support multiple Opportunity Score Reasons over time

Examples include a review mentioning a muddy yard, imagery showing worn grass, or a website announcing an expansion.

---

## Data Source

A Data Source identifies the general provider or website where information came from and how it entered the project.

Examples include Google Maps, a business website, OpenStreetMap, a public directory, or manual research. The exact page or item belongs in `evidence.source_url`.

---

## Opportunity Score

An Opportunity Score stores the summarized result of a Facility evaluation. It includes a numeric score when available, a High, Medium, Low, or Unrated rating, a score version, and a calculation date.

A Facility may have multiple Opportunity Scores over time. The score with the newest `calculated_at` value is the current summary. If two Scores have the same `calculated_at` value, the one with the highest `opportunity_score_id` is used.

---

## Opportunity Score Reason

An Opportunity Score Reason stores one reason that contributed positive or negative points to an Opportunity Score.

Examples include:

- `NATURAL_GRASS_PRESENT`
- `LARGE_PLAY_AREA`
- `MUD_OR_DRAINAGE_CONCERN`
- `EXISTING_TURF_REPLACEMENT`
- `RECENT_EXPANSION`
- `MULTI_LOCATION_ORGANIZATION`
- `STALE_EVIDENCE`
- `SURFACE_UNKNOWN`

One Opportunity Score has one or more Opportunity Score Reasons. A reason may point to one supporting Evidence record.

The explainable model has three layers:

1. Evidence records what was discovered.
2. Opportunity Score Reasons interpret relevant Evidence.
3. Opportunity Scores summarize the reasons into a simple rating.

The search-results page can remain simple and show only High, Medium, or Low opportunity badges. An Unrated evaluation does not show one of those badges. A future Facility details page may show the reasons under “Why this lead?”, “Opportunity signals”, or “Reasons for this rating.”

---

## Vendor

A Vendor is a turf company that uses Turf Facility Finder. Subscription status and plan belong to the Vendor company, not to an individual login.

One Vendor may have many authorized Users through Vendor Users. The MVP may initially allow only one User per Vendor.

---

## User

A User is an individual person who can log in. Login credentials and personal names belong to the User.

For the MVP, one User belongs to one Vendor through Vendor Users. Shared company passwords are not part of the design.

Employee invitations, advanced permissions, role-management interfaces, and subscription billing are deferred.

---

## Saved Lead

A Saved Lead connects a Vendor to a Facility that the Vendor wants to review later. It records which User saved the lead, optional notes, and when it was saved.

One Vendor may save many Facilities, and one Facility may be saved by many Vendors. The same Facility cannot be saved more than once by the same Vendor.

The MVP uses one simple saved-leads collection per Vendor. Custom lists, folders, pipelines, assignments, reminders, contact history, won/lost stages, and CRM activity are deferred.

---

## Future Domain

The following ideas are not part of the Stage 1 MVP schema:

- custom saved lists and folders
- vendor territory tables
- employee invitation and role-management screens
- subscription billing
- CRM pipelines and activity history
- search history
- social profiles
- visits and proposals
- automated scoring or recalculation jobs
- AI-generated explanations
- GIS polygons and drive-time calculations
- installation and maintenance history

Leaving these out keeps the logical model focused on the first lead-discovery workflow.
