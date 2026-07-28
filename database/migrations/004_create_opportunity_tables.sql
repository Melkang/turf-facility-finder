-- Turf Facility Finder
-- Stage 2: summarized opportunity scores and explainable reasons.
-- This file stores scoring results only; it does not calculate them.

USE turf_facility_finder;

CREATE TABLE IF NOT EXISTS opportunity_scores (
    opportunity_score_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    facility_id BIGINT UNSIGNED NOT NULL,
    score DECIMAL(6,2) NULL,
    rating VARCHAR(20) NOT NULL DEFAULT 'unrated',
    score_version VARCHAR(50) NOT NULL,
    calculated_at DATETIME NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (opportunity_score_id),
    KEY idx_opportunity_scores_facility_date (facility_id, calculated_at),

    CONSTRAINT chk_opportunity_scores_score
        CHECK (score IS NULL OR score BETWEEN 0 AND 100),
    CONSTRAINT chk_opportunity_scores_rating
        CHECK (rating IN ('high', 'medium', 'low', 'unrated')),

    CONSTRAINT fk_opportunity_scores_facility
        FOREIGN KEY (facility_id)
        REFERENCES facilities (facility_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS opportunity_score_reasons (
    opportunity_score_reason_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    opportunity_score_id BIGINT UNSIGNED NOT NULL,
    evidence_id BIGINT UNSIGNED NULL,
    reason_code VARCHAR(75) NOT NULL,
    reason_label VARCHAR(200) NOT NULL,
    points DECIMAL(6,2) NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (opportunity_score_reason_id),
    KEY idx_score_reasons_score (opportunity_score_id),
    KEY idx_score_reasons_evidence (evidence_id),

    CONSTRAINT fk_score_reasons_score
        FOREIGN KEY (opportunity_score_id)
        REFERENCES opportunity_scores (opportunity_score_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_score_reasons_evidence
        FOREIGN KEY (evidence_id)
        REFERENCES evidence (evidence_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE = InnoDB
  DEFAULT CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;

-- No unique constraint is applied to
-- (opportunity_score_id, reason_code, evidence_id).
-- MySQL permits repeated NULL values in unique indexes, so such a
-- constraint would not reliably prevent duplicate reasons without evidence.
