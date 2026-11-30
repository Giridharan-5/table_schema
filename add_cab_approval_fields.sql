-- Migration: Add CAB (Change Advisory Board) approval fields to cr_approvals table
-- This adds a two-stage approval process:
-- Stage 1: User submits CR -> Pending CAB Approval
-- Stage 2: CAB approves -> CR created in ServiceNow -> Pending Implementation
-- Stage 3: Implementation (manual by admin/engineer)

-- Add CAB approval fields
ALTER TABLE cr_approvals
    ADD COLUMN cab_approval_status ENUM('pending', 'approved', 'rejected', 'auto_approved') DEFAULT 'pending' AFTER approval_status;

ALTER TABLE cr_approvals
    ADD COLUMN cab_approved_by INT AFTER cab_approval_status;

ALTER TABLE cr_approvals
    ADD COLUMN cab_approved_by_username VARCHAR(100) AFTER cab_approved_by;

ALTER TABLE cr_approvals
    ADD COLUMN cab_approval_notes TEXT AFTER cab_approved_by_username;

ALTER TABLE cr_approvals
    ADD COLUMN cab_approved_at TIMESTAMP NULL AFTER cab_approval_notes;

ALTER TABLE cr_approvals
    ADD COLUMN implementation_status ENUM('not_started', 'pending', 'in_progress', 'completed', 'failed') DEFAULT 'not_started' AFTER cab_approved_at;

-- Add foreign key for CAB approver
ALTER TABLE cr_approvals
    ADD CONSTRAINT fk_cab_approver 
    FOREIGN KEY (cab_approved_by) REFERENCES users(id) ON DELETE SET NULL;

-- Add indexes for efficient queries
-- CREATE INDEX idx_cab_approval_status ON cr_approvals (cab_approval_status, created_at);
-- CREATE INDEX idx_implementation_status ON cr_approvals (implementation_status, updated_at);

-- Update existing approval_status values to reflect new workflow
-- Existing 'pending' records should have CAB approval pending
UPDATE cr_approvals 
SET cab_approval_status = 'pending', 
    implementation_status = 'not_started'
WHERE approval_status = 'pending' AND cab_approval_status IS NULL;

-- Existing 'approved' and 'auto_approved' should have CAB approved and implementation pending
UPDATE cr_approvals 
SET cab_approval_status = 'approved', 
    implementation_status = 'pending'
WHERE approval_status IN ('approved', 'auto_approved') 
  AND cab_approval_status IS NULL 
  AND change_sys_id IS NOT NULL;

-- Comments for documentation
ALTER TABLE cr_approvals 
    MODIFY COLUMN approval_status ENUM('pending', 'auto_approved', 'approved', 'rejected') NOT NULL DEFAULT 'pending' 
    COMMENT 'Overall approval status of the CR request';

ALTER TABLE cr_approvals 
    MODIFY COLUMN cab_approval_status ENUM('pending', 'approved', 'rejected', 'auto_approved') DEFAULT 'pending' 
    COMMENT 'CAB (Change Advisory Board) approval status - must be approved before CR is created in ServiceNow';

ALTER TABLE cr_approvals 
    MODIFY COLUMN implementation_status ENUM('not_started', 'pending', 'in_progress', 'completed', 'failed') DEFAULT 'not_started' 
    COMMENT 'Implementation status - tracks manual implementation by admin/engineer after CR is created';
