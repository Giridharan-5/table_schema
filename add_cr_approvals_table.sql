-- Migration: Add CR approvals table for tracking change request approval workflow
-- This table tracks CR creation requests and their approval status

CREATE TABLE IF NOT EXISTS cr_approvals (
    id INT AUTO_INCREMENT PRIMARY KEY,
    
    -- User who requested the CR
    user_id INT NOT NULL,
    username VARCHAR(100) NOT NULL,
    user_role VARCHAR(50) NOT NULL,
    
    -- Server and resource information
    server_id VARCHAR(100) NOT NULL,
    resource_type VARCHAR(50) NOT NULL,
    vm_name VARCHAR(255),
    
    -- Recommendation details
    decision VARCHAR(50),
    scale_percent INT DEFAULT 0,
    current_cpu INT,
    current_ram INT,
    recommended_cpu INT,
    recommended_ram INT,
    
    -- Approval workflow status
    approval_status ENUM('pending', 'auto_approved', 'approved', 'rejected') NOT NULL DEFAULT 'pending',
    
    -- ServiceNow CR details (populated after CR is created)
    change_sys_id VARCHAR(100),
    change_number VARCHAR(100),
    
    -- Admin who approved/rejected (if applicable)
    approved_by INT,
    approved_by_username VARCHAR(100),
    approval_notes TEXT,
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    approved_at TIMESTAMP NULL,
    
    -- Link to pipeline state
    run_id INT,
    
    INDEX idx_server_resource (server_id, resource_type),
    INDEX idx_user (user_id),
    INDEX idx_approval_status (approval_status),
    INDEX idx_created_at (created_at),
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (approved_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Add index for finding pending approvals
CREATE INDEX idx_pending_approvals ON cr_approvals (approval_status, created_at);
