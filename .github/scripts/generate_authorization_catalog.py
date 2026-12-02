#!/usr/bin/env python3
"""Render an immutable inactive H13 catalog migration from validated sources.

This does not apply SQL or activate privileges. Existing nonempty migration files
are never overwritten: source revisions require a separately reviewed migration.
"""
import argparse
from pathlib import Path

from check_authorization_catalog import REGISTERS, read_registers, validate_catalog


def sql_text(text):
    return "'" + text.replace("'", "''") + "'"


def insert_rows(table, columns, rows):
    return (f'INSERT INTO academic_authz.{table} ({", ".join(columns)}) VALUES\n'
            + ',\n'.join('  (' + ', '.join(sql_text(cell) for cell in row) + ')' for row in rows)
            + ';\n')


def render_catalog(root):
    validate_catalog(root)
    registers, sources = read_registers(root)
    sql = '''-- Generated inactive H13 source snapshot; not effective authorization policy.
-- Reproduce with .github/scripts/generate_authorization_catalog.py --check.
-- Source changes require a NEW migration, never rewriting applied history.
-- Existing public.permissions / role_permissions / user_roles are unchanged.
SET LOCAL standard_conforming_strings = on;
CREATE TABLE academic_authz.catalog_imports (
  source_path text PRIMARY KEY,
  sha256 text NOT NULL CHECK (sha256 ~ '^[0-9a-f]{64}$'),
  row_count integer NOT NULL CHECK (row_count > 0)
);
CREATE TABLE academic_authz.permission_catalog (
  permission_key text PRIMARY KEY,
  domain text NOT NULL,
  operation_description text NOT NULL,
  risk_hint text NOT NULL,
  resource_scope_candidate text NOT NULL,
  source_path text NOT NULL REFERENCES academic_authz.catalog_imports(source_path),
  activation text NOT NULL DEFAULT 'DISABLED_UNTIL_RECONCILED'
    CHECK (activation = 'DISABLED_UNTIL_RECONCILED'),
  authority_source_status text NOT NULL DEFAULT 'NOT_VERIFIED'
    CHECK (authority_source_status = 'NOT_VERIFIED'),
  delegable boolean NOT NULL DEFAULT false CHECK (NOT delegable),
  allow_ancestor_scopes boolean NOT NULL DEFAULT false CHECK (NOT allow_ancestor_scopes),
  max_grant_seconds bigint NOT NULL DEFAULT 0 CHECK (max_grant_seconds = 0),
  default_decision text NOT NULL DEFAULT 'DENY' CHECK (default_decision = 'DENY')
);
CREATE INDEX permission_catalog_domain_idx ON academic_authz.permission_catalog(domain);
CREATE INDEX permission_catalog_source_idx ON academic_authz.permission_catalog(source_path);
CREATE TABLE academic_authz.title_catalog (
  code text PRIMARY KEY,
  label_ar text NOT NULL,
  label_en text NOT NULL,
  source_model_type text NOT NULL,
  dimension_candidate text NOT NULL,
  source_path text NOT NULL REFERENCES academic_authz.catalog_imports(source_path),
  activation text NOT NULL DEFAULT 'DISABLED_UNTIL_SOURCE_APPROVAL'
    CHECK (activation = 'DISABLED_UNTIL_SOURCE_APPROVAL'),
  is_official boolean NOT NULL DEFAULT false CHECK (NOT is_official),
  auto_grants boolean NOT NULL DEFAULT false CHECK (NOT auto_grants)
);
CREATE INDEX title_catalog_source_idx ON academic_authz.title_catalog(source_path);
CREATE TABLE academic_authz.permission_key_candidates (
  permission_key text PRIMARY KEY,
  domain text NOT NULL,
  scope_candidate text NOT NULL,
  source_path text NOT NULL REFERENCES academic_authz.catalog_imports(source_path),
  activation text NOT NULL DEFAULT 'CANDIDATE_INACTIVE_PENDING_APPROVAL'
    CHECK (activation = 'CANDIDATE_INACTIVE_PENDING_APPROVAL')
);
CREATE INDEX permission_candidate_source_idx ON academic_authz.permission_key_candidates(source_path);
CREATE TABLE academic_authz.resource_role_candidates (
  code text PRIMARY KEY,
  category text NOT NULL,
  label_ar text NOT NULL,
  label_en text NOT NULL,
  restriction_ar text NOT NULL,
  source_path text NOT NULL REFERENCES academic_authz.catalog_imports(source_path),
  status text NOT NULL DEFAULT 'PROPOSED_UNAPPROVED' CHECK (status = 'PROPOSED_UNAPPROVED'),
  role_kind text NOT NULL DEFAULT 'RESOURCE_SCOPED_ASSIGNMENT_NOT_ACADEMIC_RANK'
    CHECK (role_kind = 'RESOURCE_SCOPED_ASSIGNMENT_NOT_ACADEMIC_RANK')
);
CREATE INDEX resource_role_candidate_source_idx ON academic_authz.resource_role_candidates(source_path);
'''
    sql += insert_rows('catalog_imports', ('source_path', 'sha256', 'row_count'),
                       [(entry['path'], entry['sha256'], str(entry['rows'])) for entry in sources])
    paths = {label: 'docs/registers/' + filename for label, (filename, _, _) in REGISTERS.items()}
    sql += insert_rows('permission_catalog', ('permission_key', 'domain', 'operation_description', 'risk_hint', 'resource_scope_candidate', 'source_path'),
                       [(row['permission_key'], row['domain'], row['operation_description'], row['baseline_risk_hint'], row['candidate_resource_scope'], paths['permissions']) for row in registers['permissions']])
    sql += insert_rows('title_catalog', ('code', 'label_ar', 'label_en', 'source_model_type', 'dimension_candidate', 'source_path'),
                       [(row['code'], row['arabic'], row['english'], row['source_model_type'], row['target_dimension_candidate'], paths['titles']) for row in registers['titles']])
    sql += insert_rows('permission_key_candidates', ('permission_key', 'domain', 'scope_candidate', 'source_path'),
                       [(row['permission_key'], row['domain'], row['scope_candidate_UNVERIFIED'], paths['ui']) for row in registers['ui'] if row['source_kind'] == 'CANDIDATE_10_INACTIVE'])
    sql += insert_rows('resource_role_candidates', ('code', 'category', 'label_ar', 'label_en', 'restriction_ar', 'source_path'),
                       [(row['id'], row['category'], row['title_ar'], row['title_en'], row['restriction_ar'], paths['resource_roles']) for row in registers['resource_roles']])
    for table in ('catalog_imports', 'permission_catalog', 'title_catalog', 'permission_key_candidates', 'resource_role_candidates'):
        sql += f'''ALTER TABLE academic_authz.{table} ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.{table} FORCE ROW LEVEL SECURITY;
CREATE TRIGGER {table}_immutable BEFORE UPDATE OR DELETE ON academic_authz.{table}
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
REVOKE ALL ON TABLE academic_authz.{table} FROM PUBLIC, anon, authenticated, service_role;
'''
    return sql


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('migration', type=Path)
    parser.add_argument('--root', type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    rendered = render_catalog(args.root)
    if args.check:
        if args.migration.read_text() != rendered:
            parser.exit(1, 'Inactive catalog migration does not match supplied sources.\n')
    else:
        if not args.migration.is_file() or args.migration.stat().st_size:
            parser.exit(1, 'Refusing to overwrite history; supply a new empty CLI migration.\n')
        args.migration.write_text(rendered)
    print('Inactive catalog migration matches validated sources; no SQL applied.')


if __name__ == '__main__':
    main()
