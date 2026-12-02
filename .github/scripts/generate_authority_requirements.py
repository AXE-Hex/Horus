"""Render unresolved source requirements without assigning institutional authority."""
import argparse
from pathlib import Path

from check_authorization_catalog import read_registers, validate_catalog
from generate_authorization_catalog import insert_rows, sql_text

SOURCE = 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'


def render_authority_requirements(root):
    validate_catalog(root)
    registers, sources = read_registers(root)
    digest = next(row['sha256'] for row in sources if row['path'] == SOURCE)
    sql = '''-- Immutable source requirements only; no reviewer designation or authority.
-- Regenerate with generate_authority_requirements.py <migration> --check.
SET LOCAL standard_conforming_strings = on;
'''
    sql += f'''DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM academic_authz.catalog_imports
    WHERE source_path = {sql_text(SOURCE)} AND sha256 = {sql_text(digest)}
  ) THEN
    RAISE EXCEPTION 'Authority requirements do not match the imported source revision';
  END IF;
END;
$$;
'''
    sql += '''CREATE TABLE academic_authz.authority_decision_requirements (
  decision_code text PRIMARY KEY CHECK (decision_code ~ '^DEC-[0-9]{3}$'),
  subject text NOT NULL CHECK (length(btrim(subject)) > 0),
  required_evidence text NOT NULL CHECK (length(btrim(required_evidence)) > 0),
  proposed_safe_contract text NOT NULL,
  default_until_verified text NOT NULL,
  suggested_review_office text NOT NULL,
  evidence_link text NOT NULL DEFAULT '' CHECK (evidence_link = ''),
  source_status text NOT NULL DEFAULT 'OPEN_REQUIRES_EXTERNAL_VERIFICATION'
    CHECK (source_status = 'OPEN_REQUIRES_EXTERNAL_VERIFICATION'),
  source_path text NOT NULL REFERENCES academic_authz.catalog_imports(source_path)
);
CREATE INDEX authority_decision_requirement_source_idx
 ON academic_authz.authority_decision_requirements(source_path);
'''
    columns = ('decision_code', 'subject', 'required_evidence', 'proposed_safe_contract',
               'default_until_verified', 'suggested_review_office', 'source_path')
    sql += insert_rows('authority_decision_requirements', columns, [
        (row['id'], row['subject'], row['required_evidence'], row['proposed_safe_contract'],
         row['default_until_verified'], row['competent_reviewer'], SOURCE)
        for row in registers['authority']
    ])
    sql += '''ALTER TABLE academic_authz.authority_decision_requirements ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.authority_decision_requirements FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.authority_decision_requirements
 FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER authority_decision_requirements_immutable
 BEFORE UPDATE OR DELETE ON academic_authz.authority_decision_requirements
 FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
COMMENT ON TABLE academic_authz.authority_decision_requirements IS
 'Immutable unresolved source definitions, not live request decisions or a task tracker. Suggested offices are unverified hints, not reviewer assignments. No authority, grants or permissions are activated.';
'''
    return sql


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('migration', type=Path)
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    rendered = render_authority_requirements(Path(__file__).resolve().parents[2])
    if args.check:
        if args.migration.read_text() != rendered:
            parser.exit(1, 'Authority requirement migration differs from validated sources.\n')
    else:
        if not args.migration.is_file() or args.migration.stat().st_size:
            parser.exit(1, 'Refusing to overwrite history; use a new empty CLI migration.\n')
        args.migration.write_text(rendered)
    print('Unresolved source requirements validated; no authority assigned or SQL applied.')


if __name__ == '__main__':
    main()
