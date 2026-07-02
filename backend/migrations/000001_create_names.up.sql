CREATE TABLE IF NOT EXISTS names
(
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,

    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMP NULL
    );

CREATE INDEX idx_names_deleted_at
    ON names(deleted_at);