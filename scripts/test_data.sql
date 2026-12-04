-- Week 6 test data

INSERT INTO tenants (tenant_name, tenant_slug)
VALUES ('Demo Tenant', 'demo-tenant')
RETURNING tenant_id;