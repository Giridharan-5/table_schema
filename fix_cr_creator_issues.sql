-- ============================================================
-- Migration: Fix CR Creator Issues
-- Date: 2026-09-20
-- Description: 
--   1. Add platform column to vm_details table
--   2. Create system user for automated CR creation
--   3. Add vm_name alias for VM_name column
-- ============================================================

USE cpcm;

-- ============================================================
-- 1. Add platform column to vm_details if not exists
-- ============================================================
ALTER TABLE vm_details 
ADD COLUMN IF NOT EXISTS platform VARCHAR(50) DEFAULT 'Unknown' 
COMMENT 'Platform type: Azure, Hyper-V, VMware, etc.';

-- Update platform based on existing hypervisor data
UPDATE vm_details 
SET platform = COALESCE(hypervisor, 'Unknown')
WHERE platform IS NULL OR platform = '';

-- ============================================================
-- 2. Create system user for automated CR creation
-- ============================================================

-- First, ensure we have a system role
INSERT IGNORE INTO roles (id, role_name, description) 
VALUES (99, 'system', 'System automated processes');

-- Create system user with ID=0 (or use next available ID if ID=0 not allowed)
-- Note: We'll use INSERT IGNORE to avoid errors if user already exists
INSERT IGNORE INTO users (id, username, email, password_hash, full_name, role_id, is_active)
VALUES (
    0,
    'CPCM_System',
    'system@cpcm.local',
    'SYSTEM_ACCOUNT_NO_LOGIN',  -- Invalid hash, cannot login
    'CPCM Automated System',
    99,
    1
);

-- If ID=0 is not allowed by MySQL, create with auto-increment and note the ID
-- Then update the CR creator to use this ID
INSERT IGNORE INTO users (username, email, password_hash, full_name, role_id, is_active)
SELECT 'CPCM_System', 'system@cpcm.local', 'SYSTEM_ACCOUNT_NO_LOGIN', 'CPCM Automated System', 99, 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM users WHERE username = 'CPCM_System');

-- Get the system user ID for reference
SELECT id, username, role_id 
FROM users 
WHERE username = 'CPCM_System';

-- ============================================================
-- 3. Add view or update queries to handle vm_name vs VM_name
-- ============================================================
-- Note: We'll handle this in the application code instead of DB
-- The column is VM_name (capital VM) not vm_name

-- ============================================================
-- Verification Queries
-- ============================================================

-- Verify platform column exists
SHOW COLUMNS FROM vm_details LIKE 'platform';

-- Verify system user exists
SELECT id, username, email, role_id, is_active 
FROM users 
WHERE username = 'CPCM_System';

-- Verify vm_details structure
DESCRIBE vm_details;

-- ============================================================
-- Rollback Instructions (if needed)
-- ============================================================
/*
-- Remove platform column
ALTER TABLE vm_details DROP COLUMN platform;

-- Remove system user
DELETE FROM users WHERE username = 'CPCM_System';

-- Remove system role
DELETE FROM roles WHERE role_name = 'system';
*/
