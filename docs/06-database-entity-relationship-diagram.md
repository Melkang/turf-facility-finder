# Entity Relationship Diagram (ERD)

Version: 1.2

## 1. Purpose

An **Entity Relationship Diagram (ERD)** shows the Stage 1 MVP tables and their connections.

This diagram matches `05-database-schema.md`, which is the main file to trust for exact logical database details. It does not include deferred tables such as general properties, custom saved lists, territories, billing, or CRM activity.

`PK` means primary key. `FK` means foreign key. `UK` means a logical unique key or part of a unique combination.

---

## 2. Relationship Details

- One Organization operates zero or many Facilities; each Facility belongs to one Organization.
- One Address may be assigned to zero or one Facility; each Facility has one Address.
- One Facility Type classifies zero or many Facilities; each Facility has one Facility Type.
- One Facility has zero or many Facility Areas, Contacts, Evidence records, Photos, and Opportunity Scores.
- Evidence may describe the Facility generally or one particular Facility Area.
- One Data Source may provide many Evidence and Photo records.
- One Opportunity Score has one or more Opportunity Score Reasons.
- One Score Reason may reference one Evidence record; one Evidence record may support many Reasons over time.
- One Vendor has zero or many Vendor User associations and Saved Leads.
- One User may have one Vendor User association for the MVP and may save many leads.
- One Facility may be saved by many Vendors through Saved Leads.

---

## 3. Entity Relationship Diagram

```mermaid
erDiagram
    ORGANIZATIONS ||--o{ FACILITIES : operates
    FACILITY_TYPES ||--o{ FACILITIES : classifies
    ADDRESSES ||--o| FACILITIES : assigned_to
    FACILITIES ||--o{ FACILITY_AREAS : contains
    FACILITIES ||--o{ CONTACTS : has
    FACILITIES ||--o{ EVIDENCE : has
    FACILITY_AREAS o|--o{ EVIDENCE : may_describe
    DATA_SOURCES ||--o{ EVIDENCE : provides
    FACILITIES ||--o{ PHOTOS : has
    DATA_SOURCES ||--o{ PHOTOS : provides
    FACILITIES ||--o{ OPPORTUNITY_SCORES : receives
    OPPORTUNITY_SCORES ||--|{ OPPORTUNITY_SCORE_REASONS : explains
    EVIDENCE o|--o{ OPPORTUNITY_SCORE_REASONS : may_support
    VENDORS ||--o{ VENDOR_USERS : authorizes
    USERS ||--o| VENDOR_USERS : belongs_through
    VENDORS ||--o{ SAVED_LEADS : saves
    FACILITIES ||--o{ SAVED_LEADS : is_saved_as
    USERS ||--o{ SAVED_LEADS : saved_by

    ORGANIZATIONS {
        bigint organization_id PK
        string organization_name
        string website_url
        datetime created_at
        datetime updated_at
    }

    FACILITY_TYPES {
        bigint facility_type_id PK
        string type_name UK
        string description
        datetime created_at
        datetime updated_at
    }

    ADDRESSES {
        bigint address_id PK
        string address_line_1
        string address_line_2
        string city
        string state_code
        string postal_code
        string country_code
        decimal latitude
        decimal longitude
        datetime created_at
        datetime updated_at
    }

    FACILITIES {
        bigint facility_id PK
        bigint organization_id FK
        bigint facility_type_id FK
        bigint address_id FK,UK
        string facility_name
        string primary_website
        string primary_phone
        string google_place_id UK
        string status
        datetime last_verified_at
        datetime created_at
        datetime updated_at
    }

    FACILITY_AREAS {
        bigint facility_area_id PK
        bigint facility_id FK
        string area_name
        string area_type
        string environment_type
        string surface_type
        int estimated_area_sqft
        boolean synthetic_turf_present
        boolean fenced
        boolean covered
        string condition_rating
        string measurement_method
        string measurement_confidence
        datetime created_at
        datetime updated_at
    }

    CONTACTS {
        bigint contact_id PK
        bigint facility_id FK
        string contact_name
        string job_title
        string email
        string phone
        boolean is_primary
        datetime created_at
        datetime updated_at
    }

    DATA_SOURCES {
        bigint data_source_id PK
        string source_name UK
        string collection_method UK
        string base_url
        datetime last_imported_at
        datetime created_at
        datetime updated_at
    }

    EVIDENCE {
        bigint evidence_id PK
        bigint facility_id FK
        bigint facility_area_id FK
        bigint data_source_id FK
        string evidence_type
        string description
        string source_url
        decimal confidence_score
        datetime observed_at
        datetime collected_at
        datetime created_at
        datetime updated_at
    }

    PHOTOS {
        bigint photo_id PK
        bigint facility_id FK
        bigint data_source_id FK
        string photo_url
        string caption
        datetime created_at
    }

    OPPORTUNITY_SCORES {
        bigint opportunity_score_id PK
        bigint facility_id FK
        decimal score
        string rating
        string score_version
        datetime calculated_at
        datetime created_at
        datetime updated_at
    }

    OPPORTUNITY_SCORE_REASONS {
        bigint opportunity_score_reason_id PK
        bigint opportunity_score_id FK
        bigint evidence_id FK
        string reason_code
        string reason_label
        decimal points
        datetime created_at
    }

    VENDORS {
        bigint vendor_id PK
        string company_name
        string subscription_status
        string subscription_plan
        datetime created_at
        datetime updated_at
    }

    USERS {
        bigint user_id PK
        string email UK
        string password_hash
        string first_name
        string last_name
        string status
        datetime created_at
        datetime updated_at
    }

    VENDOR_USERS {
        bigint vendor_id PK,FK
        bigint user_id PK,FK,UK
        string role
        datetime created_at
    }

    SAVED_LEADS {
        bigint saved_lead_id PK
        bigint vendor_id FK,UK
        bigint facility_id FK,UK
        bigint saved_by_user_id FK
        string notes
        datetime saved_at
    }
```

---

## 4. What the Diagram Confirms

- The old one-record physical-site model is not part of the MVP.
- Surface, environment, and estimated size belong to `facility_areas`.
- Organizations and physical Facilities are separate.
- Evidence, Score Reasons, and Opportunity Scores form an explainable three-layer model.
- Vendor companies and individual Users are separate and connect through `vendor_users`.
- Vendors and Facilities have a many-to-many saved relationship through `saved_leads`.
- The combination of `saved_leads.vendor_id` and `saved_leads.facility_id` is unique even though each column can appear in many other Saved Lead records.
- This remains a logical diagram. MySQL types, constraints, delete behaviors, and indexes are defined in the Stage 2 migration files.
