-- Turf Facility Finder
-- Stage 2: additional search-oriented indexes.
--
-- MySQL 8.4 does not support CREATE INDEX IF NOT EXISTS. Each block checks
-- information_schema first so this file can be run repeatedly during
-- development without failing when an index already exists.

USE turf_facility_finder;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'addresses'
          AND index_name = 'idx_addresses_state_city'
    ) = 0,
    'CREATE INDEX idx_addresses_state_city ON addresses (state_code, city)',
    'SELECT ''idx_addresses_state_city already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'addresses'
          AND index_name = 'idx_addresses_city'
    ) = 0,
    'CREATE INDEX idx_addresses_city ON addresses (city)',
    'SELECT ''idx_addresses_city already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'addresses'
          AND index_name = 'idx_addresses_postal_code'
    ) = 0,
    'CREATE INDEX idx_addresses_postal_code ON addresses (postal_code)',
    'SELECT ''idx_addresses_postal_code already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'facilities'
          AND index_name = 'idx_facilities_name'
    ) = 0,
    'CREATE INDEX idx_facilities_name ON facilities (facility_name)',
    'SELECT ''idx_facilities_name already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'facility_areas'
          AND index_name = 'idx_facility_areas_surface_area'
    ) = 0,
    'CREATE INDEX idx_facility_areas_surface_area ON facility_areas (surface_type, estimated_area_sqft)',
    'SELECT ''idx_facility_areas_surface_area already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'facility_areas'
          AND index_name = 'idx_facility_areas_area_type'
    ) = 0,
    'CREATE INDEX idx_facility_areas_area_type ON facility_areas (area_type)',
    'SELECT ''idx_facility_areas_area_type already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'facility_areas'
          AND index_name = 'idx_facility_areas_environment'
    ) = 0,
    'CREATE INDEX idx_facility_areas_environment ON facility_areas (environment_type)',
    'SELECT ''idx_facility_areas_environment already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'facility_areas'
          AND index_name = 'idx_facility_areas_estimated_area'
    ) = 0,
    'CREATE INDEX idx_facility_areas_estimated_area ON facility_areas (estimated_area_sqft)',
    'SELECT ''idx_facility_areas_estimated_area already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'contacts'
          AND index_name = 'idx_contacts_email'
    ) = 0,
    'CREATE INDEX idx_contacts_email ON contacts (email)',
    'SELECT ''idx_contacts_email already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'data_sources'
          AND index_name = 'idx_data_sources_collection_method'
    ) = 0,
    'CREATE INDEX idx_data_sources_collection_method ON data_sources (collection_method)',
    'SELECT ''idx_data_sources_collection_method already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'evidence'
          AND index_name = 'idx_evidence_type'
    ) = 0,
    'CREATE INDEX idx_evidence_type ON evidence (evidence_type)',
    'SELECT ''idx_evidence_type already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'evidence'
          AND index_name = 'idx_evidence_observed_at'
    ) = 0,
    'CREATE INDEX idx_evidence_observed_at ON evidence (observed_at)',
    'SELECT ''idx_evidence_observed_at already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'opportunity_scores'
          AND index_name = 'idx_opportunity_scores_rating_score'
    ) = 0,
    'CREATE INDEX idx_opportunity_scores_rating_score ON opportunity_scores (rating, score)',
    'SELECT ''idx_opportunity_scores_rating_score already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'opportunity_score_reasons'
          AND index_name = 'idx_score_reasons_reason_code'
    ) = 0,
    'CREATE INDEX idx_score_reasons_reason_code ON opportunity_score_reasons (reason_code)',
    'SELECT ''idx_score_reasons_reason_code already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'vendors'
          AND index_name = 'idx_vendors_company_name'
    ) = 0,
    'CREATE INDEX idx_vendors_company_name ON vendors (company_name)',
    'SELECT ''idx_vendors_company_name already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'vendors'
          AND index_name = 'idx_vendors_subscription_status'
    ) = 0,
    'CREATE INDEX idx_vendors_subscription_status ON vendors (subscription_status)',
    'SELECT ''idx_vendors_subscription_status already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;

SET @index_sql = IF(
    (
        SELECT COUNT(*)
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = 'saved_leads'
          AND index_name = 'idx_saved_leads_vendor_saved_at'
    ) = 0,
    'CREATE INDEX idx_saved_leads_vendor_saved_at ON saved_leads (vendor_id, saved_at)',
    'SELECT ''idx_saved_leads_vendor_saved_at already exists'' AS message'
);
PREPARE index_statement FROM @index_sql;
EXECUTE index_statement;
DEALLOCATE PREPARE index_statement;
