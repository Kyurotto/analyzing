USE logoguard;

-- If you already ran documentation/schema.sql before Phase 4, apply this once.
-- Default '' keeps the ALTER safe on tables that already have users; those users must reset their password.
ALTER TABLE users ADD COLUMN password_hash VARCHAR(255) NOT NULL DEFAULT '' AFTER name;
