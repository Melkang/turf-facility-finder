-- Turf Facility Finder
-- Stage 2: vendor companies, users, memberships, and saved leads.
-- These tables prepare for later access workflows; they do not implement
-- authentication, invitations, permissions, or subscription billing.

USE turf_facility_finder;

CREATE TABLE IF NOT EXISTS vendors (
    vendor_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    company_name VARCHAR(200) NOT NULL,
    subscription_status VARCHAR(30) NOT NULL DEFAULT 'inactive',
    subscription_plan VARCHAR(100) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (vendor_id),

    CONSTRAINT chk_vendors_subscription_status
        CHECK (subscription_status IN ('active', 'inactive'))
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS users (
    user_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    email VARCHAR(254) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'inactive',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (user_id),
    CONSTRAINT uq_users_email UNIQUE (email),

    CONSTRAINT chk_users_status
        CHECK (status IN ('active', 'inactive'))
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS vendor_users (
    vendor_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'member',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (vendor_id, user_id),
    CONSTRAINT uq_vendor_users_user UNIQUE (user_id),

    CONSTRAINT chk_vendor_users_role
        CHECK (role IN ('owner', 'admin', 'member')),

    CONSTRAINT fk_vendor_users_vendor
        FOREIGN KEY (vendor_id)
        REFERENCES vendors (vendor_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_vendor_users_user
        FOREIGN KEY (user_id)
        REFERENCES users (user_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS saved_leads (
    saved_lead_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    vendor_id BIGINT UNSIGNED NOT NULL,
    facility_id BIGINT UNSIGNED NOT NULL,
    saved_by_user_id BIGINT UNSIGNED NOT NULL,
    notes TEXT NULL,
    saved_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (saved_lead_id),
    CONSTRAINT uq_saved_leads_vendor_facility
        UNIQUE (vendor_id, facility_id),
    KEY idx_saved_leads_facility (facility_id),
    KEY idx_saved_leads_user (saved_by_user_id),

    CONSTRAINT fk_saved_leads_vendor
        FOREIGN KEY (vendor_id)
        REFERENCES vendors (vendor_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_saved_leads_facility
        FOREIGN KEY (facility_id)
        REFERENCES facilities (facility_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_saved_leads_user
        FOREIGN KEY (saved_by_user_id)
        REFERENCES users (user_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;
