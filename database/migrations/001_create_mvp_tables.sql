CREATE TABLE facility_types (
    facility_type_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    type_name VARCHAR(100) NOT NULL,
    description TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (facility_type_id),
    UNIQUE KEY uq_facility_types_type_name (type_name)
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE facilities (
    facility_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    facility_name VARCHAR(255) NOT NULL,
    facility_type_id BIGINT UNSIGNED NOT NULL,
    primary_website VARCHAR(500) NULL,
    primary_phone VARCHAR(30) NULL,
    google_place_id VARCHAR(255) NULL,
    status ENUM(
        'Active',
        'Temporarily Closed',
        'Permanently Closed',
        'Unknown'
    ) NOT NULL,
    last_verified_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (facility_id),
    UNIQUE KEY uq_facilities_google_place_id (google_place_id),
    KEY idx_facilities_facility_name (facility_name),
    KEY idx_facilities_status_facility_type_id (
        status,
        facility_type_id
    ),
    KEY idx_facilities_facility_type_id (facility_type_id),

    CONSTRAINT fk_facilities_facility_type
        FOREIGN KEY (facility_type_id)
        REFERENCES facility_types (facility_type_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE addresses (
    address_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    facility_id BIGINT UNSIGNED NOT NULL,
    street VARCHAR(255) NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20) NULL,
    country VARCHAR(100) NOT NULL,
    latitude DECIMAL(9,6) NOT NULL,
    longitude DECIMAL(9,6) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (address_id),
    UNIQUE KEY uq_addresses_facility_id (facility_id),
    KEY idx_addresses_state_city (state, city),
    KEY idx_addresses_latitude_longitude (latitude, longitude),

    CONSTRAINT chk_addresses_latitude
        CHECK (latitude BETWEEN -90 AND 90),
    CONSTRAINT chk_addresses_longitude
        CHECK (longitude BETWEEN -180 AND 180),

    CONSTRAINT fk_addresses_facility
        FOREIGN KEY (facility_id)
        REFERENCES facilities (facility_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE properties (
    property_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    facility_id BIGINT UNSIGNED NOT NULL,
    estimated_play_area_sqft INT UNSIGNED NULL,
    surface_type ENUM(
        'Grass',
        'Dirt',
        'Mulch',
        'Gravel',
        'Concrete',
        'Synthetic Turf',
        'Mixed',
        'Other',
        'Unknown'
    ) NOT NULL DEFAULT 'Unknown',
    synthetic_turf_present BOOLEAN NULL,
    fenced_area BOOLEAN NULL,
    parking_available BOOLEAN NULL,
    outdoor_space BOOLEAN NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (property_id),
    UNIQUE KEY uq_properties_facility_id (facility_id),
    KEY idx_properties_surface_type_play_area (
        surface_type,
        estimated_play_area_sqft
    ),

    CONSTRAINT fk_properties_facility
        FOREIGN KEY (facility_id)
        REFERENCES facilities (facility_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE data_sources (
    data_source_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    source_name VARCHAR(100) NOT NULL,
    collection_method ENUM(
        'API',
        'Web Scrape',
        'Manual Research',
        'File Import',
        'User Submitted',
        'Other'
    ) NOT NULL,
    base_url VARCHAR(500) NULL,
    last_imported_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (data_source_id),
    UNIQUE KEY uq_data_sources_name_method (
        source_name,
        collection_method
    )
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE photos (
    photo_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    facility_id BIGINT UNSIGNED NOT NULL,
    photo_url VARCHAR(500) NOT NULL,
    data_source_id BIGINT UNSIGNED NOT NULL,
    caption VARCHAR(255) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (photo_id),
    KEY idx_photos_facility_id (facility_id),
    KEY idx_photos_data_source_id (data_source_id),

    CONSTRAINT fk_photos_facility
        FOREIGN KEY (facility_id)
        REFERENCES facilities (facility_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,
    CONSTRAINT fk_photos_data_source
        FOREIGN KEY (data_source_id)
        REFERENCES data_sources (data_source_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE evidence (
    evidence_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    facility_id BIGINT UNSIGNED NOT NULL,
    data_source_id BIGINT UNSIGNED NOT NULL,
    evidence_type ENUM(
        'Business Listing',
        'Website',
        'Review',
        'Photo',
        'Satellite Image',
        'Street View',
        'Social Media Post',
        'News Article',
        'Public Record',
        'Manual Observation',
        'Other'
    ) NOT NULL,
    description TEXT NOT NULL,
    source_url VARCHAR(1000) NULL,
    confidence_score DECIMAL(5,2) NOT NULL,
    collected_at DATETIME NOT NULL,

    PRIMARY KEY (evidence_id),
    KEY idx_evidence_facility_collected_at (
        facility_id,
        collected_at
    ),
    KEY idx_evidence_data_source_id (data_source_id),

    CONSTRAINT chk_evidence_confidence_score
        CHECK (confidence_score BETWEEN 0 AND 100),

    CONSTRAINT fk_evidence_facility
        FOREIGN KEY (facility_id)
        REFERENCES facilities (facility_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,
    CONSTRAINT fk_evidence_data_source
        FOREIGN KEY (data_source_id)
        REFERENCES data_sources (data_source_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE opportunity_scores (
    score_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    facility_id BIGINT UNSIGNED NOT NULL,
    opportunity_score DECIMAL(5,2) NOT NULL,
    rating ENUM('High', 'Medium', 'Low') NOT NULL,
    confidence_score DECIMAL(5,2) NOT NULL,
    scoring_method VARCHAR(100) NOT NULL,
    calculated_at DATETIME NOT NULL,

    PRIMARY KEY (score_id),
    KEY idx_opportunity_scores_facility_calculated_at (
        facility_id,
        calculated_at
    ),

    CONSTRAINT chk_opportunity_scores_score
        CHECK (opportunity_score BETWEEN 0 AND 100),
    CONSTRAINT chk_opportunity_scores_confidence
        CHECK (confidence_score BETWEEN 0 AND 100),

    CONSTRAINT fk_opportunity_scores_facility
        FOREIGN KEY (facility_id)
        REFERENCES facilities (facility_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;
