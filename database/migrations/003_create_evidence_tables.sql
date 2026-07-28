-- Turf Facility Finder
-- Stage 2: data sources, evidence, and photo references.

USE turf_facility_finder;

CREATE TABLE IF NOT EXISTS data_sources (
    data_source_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    source_name VARCHAR(150) NOT NULL,
    collection_method VARCHAR(30) NOT NULL,
    base_url VARCHAR(500) NULL,
    last_imported_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (data_source_id),
    CONSTRAINT uq_data_sources_name_method
        UNIQUE (source_name, collection_method),

    CONSTRAINT chk_data_sources_collection_method
        CHECK (
            collection_method IN (
                'api',
                'web_scrape',
                'manual_research',
                'file_import',
                'user_submitted',
                'other'
            )
        )
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS evidence (
    evidence_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    facility_id BIGINT UNSIGNED NOT NULL,
    facility_area_id BIGINT UNSIGNED NULL,
    data_source_id BIGINT UNSIGNED NOT NULL,
    evidence_type VARCHAR(40) NOT NULL,
    description TEXT NOT NULL,
    source_url VARCHAR(1000) NULL,
    confidence_score DECIMAL(5,2) NOT NULL,
    observed_at DATETIME NULL,
    collected_at DATETIME NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (evidence_id),
    KEY idx_evidence_facility_collected (facility_id, collected_at),
    KEY idx_evidence_facility_area (facility_area_id),
    KEY idx_evidence_data_source (data_source_id),

    CONSTRAINT chk_evidence_type
        CHECK (
            evidence_type IN (
                'business_listing',
                'website',
                'review',
                'photo',
                'satellite_image',
                'street_view',
                'social_media_post',
                'news_article',
                'public_record',
                'manual_observation',
                'other'
            )
        ),
    CONSTRAINT chk_evidence_confidence
        CHECK (confidence_score BETWEEN 0 AND 100),

    CONSTRAINT fk_evidence_facility
        FOREIGN KEY (facility_id)
        REFERENCES facilities (facility_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_evidence_facility_area
        FOREIGN KEY (facility_area_id)
        REFERENCES facility_areas (facility_area_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    CONSTRAINT fk_evidence_data_source
        FOREIGN KEY (data_source_id)
        REFERENCES data_sources (data_source_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS photos (
    photo_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    facility_id BIGINT UNSIGNED NOT NULL,
    data_source_id BIGINT UNSIGNED NOT NULL,
    photo_url VARCHAR(1000) NOT NULL,
    caption VARCHAR(500) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (photo_id),
    KEY idx_photos_facility (facility_id),
    KEY idx_photos_data_source (data_source_id),

    CONSTRAINT fk_photos_facility
        FOREIGN KEY (facility_id)
        REFERENCES facilities (facility_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_photos_data_source
        FOREIGN KEY (data_source_id)
        REFERENCES data_sources (data_source_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;
