-- Compliance Management System SQL Schema

CREATE SCHEMA comp_g8;

-- Example table
CREATE TABLE comp_g8.policies (
    policy_id SERIAL PRIMARY KEY,
    policy_name VARCHAR(255) NOT NULL,
    description TEXT
);

-- Add more tables, constraints, views, and queries here...
