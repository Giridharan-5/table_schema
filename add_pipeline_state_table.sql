-- Migration: Add pipeline_state table for persistent state storage
-- Purpose: Replace in-memory state_store dictionary with database-backed storage
-- This ensures state persists across application restarts

CREATE TABLE IF NOT EXISTS pipeline_state (
    id INT AUTO_INCREMENT PRIMARY KEY,
    state_key VARCHAR(255) NOT NULL UNIQUE,
    server_id VARCHAR(100) NOT NULL,
    resource_type VARCHAR(50) NOT NULL,
    status VARCHAR(50) NOT NULL,
    run_id INT,
    state_data JSON NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_server_resource (server_id, resource_type),
    INDEX idx_state_key (state_key),
    INDEX idx_run_id (run_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Add comment for documentation
ALTER TABLE pipeline_state COMMENT = 'Stores complete pipeline state for each server/resource combination, enabling state persistence across application restarts';
