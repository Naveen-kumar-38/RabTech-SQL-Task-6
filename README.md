# Production Database Migration & Backup Strategy Capstone

## 1. Project Overview

This project implements a production-style PostgreSQL database architecture with version-controlled schema migrations, automated audit logging, stored procedures, reporting views, materialized views, and database backup and recovery routines.

**Database:** rabtech_week6  
**DBMS:** PostgreSQL 18.6

## 2. Database Architecture

The database contains the following core tables:

- tenants
- users
- projects
- tasks
- audit_logs

The architecture supports tenant-based data separation, relational constraints, and automated audit tracking.

## 3. Database Migrations

Version-controlled migration scripts are maintained in the migrations directory.

| Migration | Description |
|---|---|
| 001 | Initial database schema |
| 002 | Audit logging implementation |

Each migration includes:
- UP migration to apply changes.
- DOWN migration to reverse changes.

## 4. Stored Procedures and Triggers

### Stored Procedure

`update_task_status`

Updates task status after validating the requested status and checking that the task exists.

### Audit Trigger

`trg_task_audit`

Automatically records INSERT, UPDATE, and DELETE operations on the tasks table.

The audit_logs table stores:
- Operation type
- Previous record data
- New record data
- Timestamp
- Database user

## 5. Views and Materialized Views

### Normal Views

- `vw_project_summary` - Displays project information and task statistics.
- `vw_user_task_summary` - Displays user task assignments and completion statistics.

### Materialized View

- `mv_tenant_task_analytics` - Stores tenant-level task analytics for faster reporting.

The materialized view can be updated using:

```sql
REFRESH MATERIALIZED VIEW mv_tenant_task_analytics;
```

## 6. Backup Strategy

A Windows batch script named `backup_database.bat` uses PostgreSQL `pg_dump` to create compressed custom-format backups.

Backup configuration:
- Database: rabtech_week6
- Backup format: PostgreSQL custom format
- Backup directory: backups/
- Backup frequency: Daily at 2:00 AM
- Retention: 30 days

Windows Task Scheduler is used to automate backup execution.

## 7. Disaster Recovery Strategy

The `restore_database.bat` script uses PostgreSQL `pg_restore` to recover a database from a backup archive.

Recovery procedure:

1. Locate the required backup file.
2. Verify the backup archive using `pg_restore --list`.
3. Create a separate recovery database.
4. Restore the backup using `pg_restore`.
5. Verify the restored tables and database objects.

A successful restore test was performed using the separate database `rabtech_week6_restore`, without modifying the original database.

## 8. Testing and Validation

The following tests were completed successfully:

- Initial schema migration.
- Audit table and trigger creation.
- Stored procedure execution.
- Automatic INSERT and UPDATE audit logging.
- Project and user reporting views.
- Materialized view creation and refresh.
- Automated database backup creation.
- Backup archive verification.
- Database restoration into a separate database.
- Daily backup scheduling configuration.

## 9. Technologies Used

- PostgreSQL 18.6
- SQL
- PL/pgSQL
- pgAdmin 4
- Windows Batch Scripting
- Windows Task Scheduler

## 10. Conclusion

Successfully implemented a production-style PostgreSQL database architecture with migration management, automated audit logging, stored procedures, analytical views, and backup and disaster recovery routines.

The project demonstrates practical database administration, SQL development, data integrity, and recovery management concepts.