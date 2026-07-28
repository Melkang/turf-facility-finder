-- Turf Facility Finder
-- Stage 2: organizations, facility types, addresses, facilities,
-- facility areas, and contacts.

USE turf_facility_finder;

CREATE TABLE IF NOT EXISTS organizations (
    organization_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    organization_name VARCHAR(200) NOT NULL,
    website_url VARCHAR(500) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (organization_id),
    KEY idx_organizations_name (organization_name)
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS facility_types (
    facility_type_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    type_name VARCHAR(100) NOT NULL,
    description VARCHAR(500) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (facility_type_id),
    CONSTRAINT uq_facility_types_type_name UNIQUE (type_name)
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS addresses (
    address_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    address_line_1 VARCHAR(200) NULL,
    address_line_2 VARCHAR(200) NULL,
    city VARCHAR(100) NOT NULL,
    state_code VARCHAR(20) NOT NULL,
    postal_code VARCHAR(20) NULL,
    country_code CHAR(2) NOT NULL DEFAULT 'US',
    latitude DECIMAL(9,6) NULL,
    longitude DECIMAL(9,6) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (address_id),

    CONSTRAINT chk_addresses_country_code
        CHECK (CHAR_LENGTH(country_code) = 2),
    CONSTRAINT chk_addresses_latitude
        CHECK (latitude IS NULL OR latitude BETWEEN -90 AND 90),
    CONSTRAINT chk_addresses_longitude
        CHECK (longitude IS NULL OR longitude BETWEEN -180 AND 180)
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS facilities (
    facility_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    organization_id BIGINT UNSIGNED NOT NULL,
    facility_type_id BIGINT UNSIGNED NOT NULL,
    address_id BIGINT UNSIGNED NOT NULL,
    facility_name VARCHAR(200) NOT NULL,
    primary_website VARCHAR(500) NULL,
    primary_phone VARCHAR(50) NULL,
    google_place_id VARCHAR(255) NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'unknown',
    last_verified_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (facility_id),
    CONSTRAINT uq_facilities_address UNIQUE (address_id),
    CONSTRAINT uq_facilities_google_place_id UNIQUE (google_place_id),
    KEY idx_facilities_organization (organization_id),
    KEY idx_facilities_type_status (facility_type_id, status),

    CONSTRAINT chk_facilities_status
        CHECK (
            status IN (
                'active',
                'temporarily_closed',
                'permanently_closed',
                'unknown'
            )
        ),

    CONSTRAINT fk_facilities_organization
        FOREIGN KEY (organization_id)
        REFERENCES organizations (organization_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_facilities_facility_type
        FOREIGN KEY (facility_type_id)
        REFERENCES facility_types (facility_type_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_facilities_address
        FOREIGN KEY (address_id)
        REFERENCES addresses (address_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS facility_areas (
    facility_area_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    facility_id BIGINT UNSIGNED NOT NULL,
    area_name VARCHAR(150) NULL,
    area_type VARCHAR(40) NOT NULL DEFAULT 'unknown',
    environment_type VARCHAR(30) NOT NULL DEFAULT 'unknown',
    surface_type VARCHAR(30) NOT NULL DEFAULT 'unknown',
    estimated_area_sqft INT UNSIGNED NULL,
    synthetic_turf_present BOOLEAN NULL,
    fenced BOOLEAN NULL,
    covered BOOLEAN NULL,
    condition_rating VARCHAR(20) NOT NULL DEFAULT 'unknown',
    measurement_method VARCHAR(40) NOT NULL DEFAULT 'unknown',
    measurement_confidence VARCHAR(20) NOT NULL DEFAULT 'unknown',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (facility_area_id),
    KEY idx_facility_areas_facility (facility_id),

    CONSTRAINT chk_facility_areas_area_type
        CHECK (
            area_type IN (
                'play_yard',
                'exercise_run',
                'training_area',
                'sports_area',
                'relief_area',
                'unknown'
            )
        ),
    CONSTRAINT chk_facility_areas_environment
        CHECK (
            environment_type IN (
                'indoor',
                'outdoor',
                'covered_outdoor',
                'unknown'
            )
        ),
    CONSTRAINT chk_facility_areas_surface
        CHECK (
            surface_type IN (
                'grass',
                'synthetic_turf',
                'mixed',
                'gravel',
                'concrete',
                'rubber',
                'dirt',
                'other',
                'unknown'
            )
        ),
    CONSTRAINT chk_facility_areas_estimated_area
        CHECK (
            estimated_area_sqft IS NULL
            OR estimated_area_sqft > 0
        ),
    CONSTRAINT chk_facility_areas_turf_present
        CHECK (
            synthetic_turf_present IS NULL
            OR synthetic_turf_present IN (0, 1)
        ),
    CONSTRAINT chk_facility_areas_fenced
        CHECK (fenced IS NULL OR fenced IN (0, 1)),
    CONSTRAINT chk_facility_areas_covered
        CHECK (covered IS NULL OR covered IN (0, 1)),
    CONSTRAINT chk_facility_areas_condition
        CHECK (condition_rating IN ('good', 'fair', 'poor', 'unknown')),
    CONSTRAINT chk_facility_areas_measurement_method
        CHECK (
            measurement_method IN (
                'reported',
                'estimated_from_imagery',
                'estimated_from_map',
                'manual_measurement',
                'unknown'
            )
        ),
    CONSTRAINT chk_facility_areas_measurement_conf
        CHECK (
            measurement_confidence IN (
                'high',
                'medium',
                'low',
                'unknown'
            )
        ),

    CONSTRAINT fk_facility_areas_facility
        FOREIGN KEY (facility_id)
        REFERENCES facilities (facility_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS contacts (
    contact_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    facility_id BIGINT UNSIGNED NOT NULL,
    contact_name VARCHAR(150) NULL,
    job_title VARCHAR(150) NULL,
    email VARCHAR(254) NULL,
    phone VARCHAR(50) NULL,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (contact_id),
    KEY idx_contacts_facility (facility_id),

    CONSTRAINT chk_contacts_is_primary
        CHECK (is_primary IN (0, 1)),

    CONSTRAINT fk_contacts_facility
        FOREIGN KEY (facility_id)
        REFERENCES facilities (facility_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;
