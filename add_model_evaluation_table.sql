-- Migration: Add model_evaluation table for storing model performance metrics
-- Purpose: Track ML model evaluation metrics for forecasting models
-- This enables tracking and comparison of different models' performance

CREATE TABLE IF NOT EXISTS model_evaluation (
    id INT AUTO_INCREMENT PRIMARY KEY,
    model_name VARCHAR(100) NOT NULL COMMENT 'Name of the forecasting model (e.g., ARIMA, SARIMA, XGBoost)',
    vm_name VARCHAR(100) NOT NULL COMMENT 'Virtual machine/server identifier',
    metric_name VARCHAR(50) NOT NULL COMMENT 'Metric being evaluated (e.g., cpu, memory)',
    mae DECIMAL(10, 4) DEFAULT NULL COMMENT 'Mean Absolute Error',
    rmse DECIMAL(10, 4) DEFAULT NULL COMMENT 'Root Mean Square Error',
    mape DECIMAL(10, 4) DEFAULT NULL COMMENT 'Mean Absolute Percentage Error',
    r2 DECIMAL(10, 4) DEFAULT NULL COMMENT 'R-squared score',
    accuracy DECIMAL(10, 4) DEFAULT NULL COMMENT 'Model accuracy percentage',
    evaluation_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Date when the evaluation was performed',
    best_model BOOLEAN DEFAULT FALSE COMMENT 'Flag indicating if this is the best model for this VM and metric',
    
    -- Indexes for efficient querying
    INDEX idx_vm_metric (vm_name, metric_name),
    INDEX idx_model_name (model_name),
    INDEX idx_evaluation_date (evaluation_date),
    INDEX idx_best_model (best_model),
    
    -- Composite index for common query pattern
    INDEX idx_vm_metric_eval (vm_name, metric_name, evaluation_date)
    
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT = 'Stores model evaluation metrics for forecasting models, tracking performance and identifying best models';
