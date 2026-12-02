"""Persist inactive template versions and legacy target proposals from the validated registers."""

import argparse
from pathlib import Path

from check_authorization_catalog import read_registers, validate_catalog
from generate_authorization_catalog import insert_rows, sql_text

TEMPLATE = 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'
LEGACY = 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'

SCHEMA = """CREATE TABLE academic_authz.source_policy_proposals (
  proposal_kind text NOT NULL CHECK (proposal_kind IN ('template','legacy_mapping')),
  proposal_key text NOT NULL CHECK (length(btrim(proposal_key))>0),
  revision integer NOT NULL CHECK (revision>0),
  scope_or_classification text NOT NULL,
  source_path text NOT NULL REFERENCES academic_authz.catalog_imports(source_path),
  activation text NOT NULL DEFAULT 'disabled' CHECK (activation='disabled'),
  PRIMARY KEY (proposal_kind,proposal_key,revision),
  CHECK (
    (proposal_kind='template' AND source_path='docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv')
    OR (proposal_kind='legacy_mapping' AND revision=1 AND source_path='docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv')
  )
);
CREATE INDEX source_policy_proposal_source_idx ON academic_authz.source_policy_proposals(source_path);
CREATE TABLE academic_authz.source_policy_proposal_actions (
  proposal_kind text NOT NULL,
  proposal_key text NOT NULL,
  revision integer NOT NULL,
  proposed_key text NOT NULL CHECK (length(btrim(proposed_key))>0),
  PRIMARY KEY (proposal_kind,proposal_key,revision,proposed_key),
  FOREIGN KEY (proposal_kind,proposal_key,revision)
    REFERENCES academic_authz.source_policy_proposals(proposal_kind,proposal_key,revision) ON DELETE RESTRICT
);

-- An unresolved label must remain visible for reconciliation without becoming a
-- canonical action. Even existing targets remain proposed and unapproved.
CREATE VIEW academic_authz.source_policy_target_reconciliation
WITH (security_invoker=true) AS
  SELECT a.proposal_kind,a.proposal_key,a.revision,a.proposed_key,
    CASE WHEN baseline.permission_key IS NOT NULL THEN 'baseline_unapproved'
         WHEN candidate.permission_key IS NOT NULL THEN 'candidate_unapproved'
         ELSE 'unresolved' END AS target_state
  FROM academic_authz.source_policy_proposal_actions a
  LEFT JOIN academic_authz.permission_catalog baseline ON baseline.permission_key=a.proposed_key
  LEFT JOIN academic_authz.permission_key_candidates candidate ON candidate.permission_key=a.proposed_key;
REVOKE ALL ON TABLE academic_authz.source_policy_target_reconciliation
  FROM PUBLIC, anon, authenticated, service_role;
"""


def render(root):
    validate_catalog(root)
    registers, sources = read_registers(root)
    hashes = {source['path']: source['sha256'] for source in sources}
    sql = '-- Generated inactive H13 mapping and template proposals.\nSET LOCAL standard_conforming_strings=on;\n'
    for source in (TEMPLATE, LEGACY):
        sql += f"""DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM academic_authz.catalog_imports
    WHERE source_path={sql_text(source)} AND sha256={sql_text(hashes[source])}) THEN
    RAISE EXCEPTION 'Policy proposals do not match the imported source revision';
  END IF;
END;
$$;
"""
    proposals = []
    actions = []
    for row in registers['templates']:
        identity = ('template', row['template_code'], row['template_version'])
        proposals.append((*identity, row['proposed_scope'], TEMPLATE))
        actions.extend((*identity, key) for key in row['proposed_actions'].split('|') if key)
    for row in registers['legacy']:
        identity = ('legacy_mapping', row['legacy_key'], '1')
        proposals.append((*identity, row['classification'], LEGACY))
        actions.extend((*identity, key) for key in row['candidate_target_keys'].split('|') if key)
    sql += SCHEMA
    identity_columns = ('proposal_kind', 'proposal_key', 'revision')
    sql += insert_rows('source_policy_proposals', (*identity_columns, 'scope_or_classification', 'source_path'), proposals)
    sql += insert_rows('source_policy_proposal_actions', (*identity_columns, 'proposed_key'), actions)
    for table in ('source_policy_proposals', 'source_policy_proposal_actions'):
        sql += f"""ALTER TABLE academic_authz.{table} ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.{table} FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.{table} FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER {table}_immutable BEFORE UPDATE OR DELETE ON academic_authz.{table}
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
"""
    return sql


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('migration', type=Path)
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    rendered = render(Path(__file__).resolve().parents[2])
    if args.check:
        if args.migration.read_text() != rendered:
            parser.exit(1, 'Policy proposals differ from the validated registers.\n')
    else:
        if not args.migration.is_file() or args.migration.stat().st_size:
            parser.exit(1, 'Use a new empty CLI migration.\n')
        args.migration.write_text(rendered)
    print('Inactive template and legacy proposals match the validated source registers.')


if __name__ == '__main__':
    main()
