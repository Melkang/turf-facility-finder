-- Turf Facility Finder
-- Stage 3 manually assigned fictional opportunity scores.
-- These records demonstrate explanations; they do not implement scoring logic.
-- Development IDs:
--   opportunity_scores:        8001-8006
--   opportunity_score_reasons: 9001-9020

USE turf_facility_finder;

START TRANSACTION;

INSERT INTO opportunity_scores (
    opportunity_score_id,
    facility_id,
    score,
    rating,
    score_version,
    calculated_at,
    created_at,
    updated_at
)
VALUES
    (
        8001, 4001, 85.00, 'high', 'manual_sample_v1',
        '2026-07-15 12:00:00',
        '2026-07-15 12:00:00',
        '2026-07-15 12:00:00'
    ),
    (
        8002, 4002, 55.00, 'medium', 'manual_sample_v1',
        '2026-07-15 12:00:00',
        '2026-07-15 12:00:00',
        '2026-07-15 12:00:00'
    ),
    (
        8003, 4003, 25.00, 'low', 'manual_sample_v1',
        '2026-07-15 12:00:00',
        '2026-07-15 12:00:00',
        '2026-07-15 12:00:00'
    ),
    (
        8004, 4004, 80.00, 'high', 'manual_sample_v1',
        '2026-07-15 12:00:00',
        '2026-07-15 12:00:00',
        '2026-07-15 12:00:00'
    ),
    (
        8005, 4005, 45.00, 'medium', 'manual_sample_v1',
        '2026-07-15 12:00:00',
        '2026-07-15 12:00:00',
        '2026-07-15 12:00:00'
    ),
    (
        8006, 4006, NULL, 'unrated', 'manual_sample_v1',
        '2026-07-15 12:00:00',
        '2026-07-15 12:00:00',
        '2026-07-15 12:00:00'
    );

INSERT INTO opportunity_score_reasons (
    opportunity_score_reason_id,
    opportunity_score_id,
    evidence_id,
    reason_code,
    reason_label,
    points,
    created_at
)
VALUES
    (
        9001, 8001, 7001, 'LARGE_PLAY_AREA',
        'Large animal-use play area', 25.00, '2026-07-15 12:05:00'
    ),
    (
        9002, 8001, 7001, 'NATURAL_GRASS_PRESENT',
        'Natural grass surface is present', 20.00, '2026-07-15 12:05:00'
    ),
    (
        9003, 8001, 7002, 'MUD_OR_DRAINAGE_CONCERN',
        'Mud or drainage concern was observed', 25.00,
        '2026-07-15 12:05:00'
    ),
    (
        9004, 8001, 7003, 'MULTI_LOCATION_ORGANIZATION',
        'Organization operates multiple locations', 15.00,
        '2026-07-15 12:05:00'
    ),
    (
        9005, 8002, 7004, 'LARGE_PLAY_AREA',
        'Large animal-use play area', 20.00, '2026-07-15 12:05:00'
    ),
    (
        9006, 8002, 7004, 'MIXED_SURFACE_PRESENT',
        'Mixed surface is present', 15.00, '2026-07-15 12:05:00'
    ),
    (
        9007, 8002, 7005, 'EXISTING_TURF_MAINTENANCE',
        'Existing turf may need future maintenance', 5.00,
        '2026-07-15 12:05:00'
    ),
    (
        9008, 8002, 7006, 'MULTI_LOCATION_ORGANIZATION',
        'Organization operates multiple locations', 15.00,
        '2026-07-15 12:05:00'
    ),
    (
        9009, 8003, 7007, 'ANIMAL_TRAINING_USE',
        'Area supports regular animal training use', 20.00,
        '2026-07-15 12:05:00'
    ),
    (
        9010, 8003, 7008, 'SMALL_OUTDOOR_RELIEF_AREA',
        'Small outdoor relief area offers limited potential', 10.00,
        '2026-07-15 12:05:00'
    ),
    (
        9011, 8003, 7007, 'INDOOR_RUBBER_PRIMARY_AREA',
        'Primary activity area is indoor rubber', -5.00,
        '2026-07-15 12:05:00'
    ),
    (
        9012, 8004, 7009, 'LARGE_PLAY_AREA',
        'Large animal-use play area', 25.00, '2026-07-15 12:05:00'
    ),
    (
        9013, 8004, 7009, 'NATURAL_GRASS_PRESENT',
        'Natural grass surface is present', 20.00, '2026-07-15 12:05:00'
    ),
    (
        9014, 8004, 7010, 'MUD_OR_DRAINAGE_CONCERN',
        'Mud or drainage concern was observed', 20.00,
        '2026-07-15 12:05:00'
    ),
    (
        9015, 8004, 7011, 'RECENT_EXPANSION',
        'Recent expansion may create new surface needs', 15.00,
        '2026-07-15 12:05:00'
    ),
    (
        9016, 8005, 7012, 'LARGE_PLAY_AREA',
        'Large animal-use play area', 25.00, '2026-07-15 12:05:00'
    ),
    (
        9017, 8005, 7012, 'MIXED_SURFACE_PRESENT',
        'Mixed surface is present', 15.00, '2026-07-15 12:05:00'
    ),
    (
        9018, 8005, 7013, 'HIGH_TRAFFIC_PUBLIC_USE',
        'Public dog park may receive frequent traffic', 5.00,
        '2026-07-15 12:05:00'
    ),
    (
        9019, 8006, 7014, 'SURFACE_UNKNOWN',
        'Area surface could not be confirmed', 0.00,
        '2026-07-15 12:05:00'
    ),
    (
        9020, 8006, 7014, 'INSUFFICIENT_EVIDENCE',
        'Available evidence is insufficient for a rating', 0.00,
        '2026-07-15 12:05:00'
    );

COMMIT;
