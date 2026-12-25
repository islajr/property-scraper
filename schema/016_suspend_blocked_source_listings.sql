-- Private Property (privateproperty.ng) added a cloudflare gateway to curb bot activity
-- This migration ensures that all active listings are marked as 'SUSPENDED' and necessary tables are updated

-- 1. Add new column to the scraped listings table
ALTER TABLE raw_data.scraped_listings
    ADD COLUMN IF NOT EXISTS status_reason TEXT;

-- 2. Update 'listing status' and 'status_reason' columns
WITH changed AS (
    UPDATE raw_data.scraped_listings
    SET listing_status = 'SUSPENDED',
        status_reason = 'privateproperty cloudflare protection enabled and blocks bot activity'
    WHERE source = 'privateproperty' 
        AND listing_status IN ('ACTIVE', 'SUSPENDED')
        AND status_reason IS DISTINCT FROM 
            'privateproperty cloudflare protection enabled and blocks bot activity'
    RETURNING id, price_kobo
)


-- 3. Add new entry to listing_history
INSERT INTO raw_data.listing_history
    (listing_id, event_type, old_value, new_value, event_date, notes, old_pricing, new_pricing, price_comparable)
SELECT id, 'SOURCE_BLOCKED', price_kobo, price_kobo, DATE '2026-12-17', 
        'ACTIVE -> SUSPENDED: source blocked by cloudflare; price is last observed, unchanged; last health check at event_date', 
        NULL, NULL, FALSE
FROM changed;