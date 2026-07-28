-- Turf Facility Finder
-- Stage 3 fictional Vendor, User, membership, and Saved Leads.
-- Development IDs:
--   vendors:     10001
--   users:       11001
--   saved_leads: 12001-12002

USE turf_facility_finder;

START TRANSACTION;

INSERT INTO vendors (
    vendor_id,
    company_name,
    subscription_status,
    subscription_plan,
    created_at,
    updated_at
)
VALUES (
    10001,
    'Northline Pet Turf Works',
    'active',
    'regional_mvp',
    '2026-07-16 09:00:00',
    '2026-07-16 09:00:00'
);

INSERT INTO users (
    user_id,
    email,
    password_hash,
    first_name,
    last_name,
    status,
    created_at,
    updated_at
)
VALUES (
    11001,
    'avery.sample@northlineturf.example',
    'NOT_A_FUNCTIONAL_HASH__STAGE3_DEVELOPMENT_ONLY',
    'Avery',
    'Sample',
    'active',
    '2026-07-16 09:05:00',
    '2026-07-16 09:05:00'
);

INSERT INTO vendor_users (
    vendor_id,
    user_id,
    role,
    created_at
)
VALUES (
    10001,
    11001,
    'owner',
    '2026-07-16 09:10:00'
);

INSERT INTO saved_leads (
    saved_lead_id,
    vendor_id,
    facility_id,
    saved_by_user_id,
    notes,
    saved_at
)
VALUES
    (
        12001,
        10001,
        4001,
        11001,
        'Review outdoor-yard estimate before outreach.',
        '2026-07-18 10:00:00'
    ),
    (
        12002,
        10001,
        4002,
        11001,
        'Potential multi-location introduction.',
        '2026-07-18 10:05:00'
    );

COMMIT;
