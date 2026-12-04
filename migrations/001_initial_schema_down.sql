-- Migration 001: Initial Database Schema
-- Direction: DOWN

BEGIN;

DROP TABLE IF EXISTS tasks;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS tenants;

COMMIT;