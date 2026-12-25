-- Dog Ville — schema (PostgreSQL)

CREATE TABLE users (
    id            SERIAL PRIMARY KEY,
    username      VARCHAR(64) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    display_name  VARCHAR(128) NOT NULL DEFAULT '',
    bio           TEXT NOT NULL DEFAULT '',
    is_admin      BOOLEAN NOT NULL DEFAULT FALSE,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE products (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(128) NOT NULL,
    price       NUMERIC(10,2) NOT NULL,
    description TEXT NOT NULL DEFAULT ''
);

CREATE TABLE appointments (
    id        SERIAL PRIMARY KEY,
    name      VARCHAR(128) NOT NULL,
    email     VARCHAR(128) NOT NULL,
    pet_name  VARCHAR(128) NOT NULL,
    service   VARCHAR(64) NOT NULL,
    slot      VARCHAR(32) NOT NULL
);

CREATE TABLE staff (
    id    SERIAL PRIMARY KEY,
    name  VARCHAR(128) NOT NULL,
    role  VARCHAR(64) NOT NULL,
    note  TEXT NOT NULL DEFAULT ''
);
