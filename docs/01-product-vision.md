# Turf Facility Finder

## Product Vision

Version: 1.2

---

## Mission

Turf Facility Finder is a lead generation platform designed specifically for synthetic turf vendors.

Its purpose is to help sales teams discover animal-related facilities that have outdoor or indoor spaces which may benefit from synthetic turf installation, replacement, expansion, or maintenance.

The application is not a consumer directory.

It is a sales intelligence platform focused on identifying commercial opportunities.

---

## Problem

Synthetic turf companies often rely on:

- referrals
- networking
- Google searches
- existing customers

Finding new commercial customers is time-consuming and inconsistent.

Sales representatives spend hours manually searching maps, websites, and social media looking for facilities that may be a good fit.

There is currently no search engine dedicated to discovering turf opportunities.

---

## Solution

Turf Facility Finder automatically identifies businesses that:

- serve animals
- maintain outdoor activity areas
- have grass, dirt, mulch, or worn surfaces
- may benefit from synthetic turf

The platform organizes physical facility locations into searchable leads with supporting evidence. It also connects multiple locations to the organization that operates them.

---

## Primary User

Synthetic Turf Vendor Company

Examples include:

- owners
- sales representatives
- business development teams
- franchise managers

---

## User Goals

A vendor user should be able to answer questions like:

"What dog daycare facilities exist within 25 miles?"

"Which facilities have the highest likelihood of needing turf?"

"Which facilities recently expanded?"

"Which businesses mention outdoor play yards?"

"Which businesses appear to have worn grass?"

---

## Core Value

Instead of searching manually for hours...

The salesperson receives an organized list of qualified opportunities.

---

## Lead Qualification Philosophy

The platform does not determine whether a business will purchase turf.

Instead it estimates the likelihood that the business could benefit from synthetic turf.

Every lead is supported by evidence.

Examples include:

- outdoor yard photos
- website descriptions
- customer reviews
- satellite imagery
- social media
- estimated facility-area size
- visible wear patterns

Evidence records what was discovered. Opportunity-score reasons interpret the relevant evidence, and an Opportunity Score summarizes those reasons as a simple rating. The main search-results page can continue to use only High, Medium, or Low opportunity badges. An Unrated evaluation should not display one of those badges. A future facility-details page may explain the rating under wording such as “Why this lead?” or “Opportunity signals.”

---

## Organizations, Facilities, and Facility Areas

An Organization is the business, municipal department, nonprofit, franchise operator, or other organization responsible for one or more locations.

A Facility is one searchable physical location. Every Facility belongs to one Organization, including an independent business with only one location.

A Facility Area is one indoor or outdoor part of a Facility, such as a play yard, exercise run, training area, sports area, or relief area. Surface type, estimated size, environment, and condition belong to the specific Facility Area rather than to the whole Facility.

A Facility may contain several areas with different surfaces and environments. Search-result cards show the total estimated animal-use area derived from measured, known Facility Areas. They show one known surface when only one is represented, Mixed when several known surfaces are represented, and Surface unknown when none is known.

---

## Vendor Access

A Vendor is the turf company using Turf Facility Finder. A User is an individual person who can log in on behalf of that company.

The MVP may begin with one User per Vendor, but the logical design supports more than one User without shared company passwords. Invitations, advanced permissions, role-management screens, and subscription billing are deferred.

---

## Facility Types

The first version uses the following approved Facility Types:

- Dog Daycare
- Dog Boarding
- Kennel
- Dog Training Center
- Canine Sports Facility
- Animal Shelter
- Animal Rescue
- Adoption Center
- Pet Resort
- Dog Park
- Mixed Animal Facility
- Other
- Unknown

`Other` means the Facility Type is known, but it does not fit one of the approved categories.

`Unknown` means the Facility Type has not been confirmed yet.

Wildlife Rehabilitation may be considered in a future version.

Excluded

- Pet Stores
- Grooming Salons
- Mobile Groomers
- Aquarium Stores
- Reptile Shops
- Veterinary Clinics without meaningful outdoor animal space

---

## Opportunity Signals

Positive indicators include:

- outdoor play yards
- agility equipment
- fenced exercise areas
- grass fields
- dirt paths
- muddy areas
- worn grass
- heavy foot traffic
- multiple dogs
- outdoor relief areas
- expansion announcements

Negative indicators include:

- indoor-only businesses
- office-only clinics
- no outdoor animal-use area
- apartment locations
- shopping mall units

---

## Approved First-Version Values

### Facility Status

- Active
- Temporarily Closed
- Permanently Closed
- Unknown

### Facility-Area Surface Type

- Grass
- Dirt
- Gravel
- Concrete
- Rubber
- Synthetic Turf
- Mixed
- Other
- Unknown

`Mixed` means two or more approved surfaces are present within one Facility Area. `Other` means the surface is known but not listed. `Unknown` means the surface has not been confirmed.

### Evidence Type

- Business Listing
- Website
- Review
- Photo
- Satellite Image
- Street View
- Social Media Post
- News Article
- Public Record
- Manual Observation
- Other

### Opportunity Rating

- High
- Medium
- Low
- Unrated

An Unrated result records that an evaluation did not yet have enough reliable information for a High, Medium, or Low rating. It does not add a fourth opportunity badge to the search-results page.

### Collection Method

- API
- Web Scrape
- Manual Research
- File Import
- User Submitted
- Other

Collection Method describes how information entered the database. For example, Google Maps is a Data Source, while API or Manual Research describes how information from Google Maps was collected.

---

## Long-Term Vision

Become the leading commercial search platform for discovering animal facility turf opportunities across North America.

Future capabilities include:

- AI lead scoring
- sales territory management
- CRM integrations
- route planning
- proposal generation
- before/after imagery
- historical lead tracking
- automated monitoring
- vendor dashboards
