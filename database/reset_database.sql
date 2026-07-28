-- WARNING: This script deletes all Turf Facility Finder tables and data.
-- Use it only for intentional local-development resets.

USE turf_facility_finder;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS saved_leads;
DROP TABLE IF EXISTS vendor_users;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS vendors;
DROP TABLE IF EXISTS opportunity_score_reasons;
DROP TABLE IF EXISTS opportunity_scores;
DROP TABLE IF EXISTS photos;
DROP TABLE IF EXISTS evidence;
DROP TABLE IF EXISTS data_sources;
DROP TABLE IF EXISTS contacts;
DROP TABLE IF EXISTS facility_areas;
DROP TABLE IF EXISTS facilities;
DROP TABLE IF EXISTS addresses;
DROP TABLE IF EXISTS facility_types;
DROP TABLE IF EXISTS organizations;

SET FOREIGN_KEY_CHECKS = 1;
