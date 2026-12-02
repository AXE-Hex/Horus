#!/usr/bin/env python3
"""Decompose source title categories into inactive structural dimensions only."""
import argparse
from pathlib import Path

from check_authorization_catalog import CatalogViolation, read_registers, validate_catalog
from generate_authorization_catalog import insert_rows, sql_text

# These describe the source model, not a person's office, eligibility or powers.
MODEL_DIMENSIONS = {
    'Council appointment': ('council_membership', 'council_office'),
    'Council membership': ('council_membership',),
    'Council office': ('council_office',),
    'Executive appointment': ('office_appointment',),
    'Executive appointment/portfolio': ('office_appointment', 'portfolio'),
    'Faculty appointment': ('office_appointment',),
    'Faculty appointment/portfolio': ('office_appointment', 'portfolio'),
    'Department appointment': ('office_appointment',),
    'Department appointment (if official)': ('office_appointment',),
    'Program appointment': ('office_appointment',),
    'Program assignment': ('functional_assignment',),
    'Academic rank': ('academic_rank',),
    'Rank plus employment status': ('academic_rank', 'employment_qualifier'),
    'Academic assignment': ('functional_assignment',),
    'Teaching assignment': ('functional_assignment',),
    'Administrative appointment': ('administrative_office',),
    'Administrative assignment': ('administrative_assignment',),
    'Student membership': ('student_membership',),
    'Academic phase': ('student_phase',),
    'Program phase': ('student_phase', 'student_program_phase'),
    'Enrollment type': ('student_enrollment_type',),
    'Academic status': ('student_status',),
    'Student assignment': ('student_assignment',),
    'Student appointment': ('student_office',),
    'Project membership': ('resource_membership',),
    'Committee membership': ('committee_membership',),
    'Specialized assignment': ('clinical_or_lab_assignment',),
    'Specialized employment function': ('specialized_employment_function',),
    'Academic administration': ('institutional_assignment',),
    'Sensitive academic assignment': ('functional_assignment',),
    'Quality assignment': ('functional_assignment',),
}


def proposed_dimensions(titles):
    dimensions = []
    for title in titles:
        source_type = title['source_model_type']
        if source_type not in MODEL_DIMENSIONS:
            raise CatalogViolation('Unknown source title model; refuse inferred authority.')
        dimensions.extend((title['code'], dimension) for dimension in MODEL_DIMENSIONS[source_type])
    return dimensions


def render_title_dimensions(root):
    validate_catalog(root)
    registers, _ = read_registers(root)
    allowed = sorted({dimension for group in MODEL_DIMENSIONS.values() for dimension in group})
    sql = '''-- H13-03: generated structural title candidates, not assignments or rights.
-- Preserve the original register's broad hints as source history. Use its more
-- precise source_model_type for composition; unknown types fail generation.
CREATE TABLE academic_authz.nominal_title_dimensions (
  title_code text NOT NULL REFERENCES academic_authz.title_catalog(code),
  dimension_code text NOT NULL CHECK (dimension_code IN (
'''
    sql += '    ' + ','.join(sql_text(dimension) for dimension in allowed) + '''
  )),
  approval_status text NOT NULL DEFAULT 'PROPOSED_UNAPPROVED'
    CHECK (approval_status = 'PROPOSED_UNAPPROVED'),
  establishes_eligibility boolean NOT NULL DEFAULT false CHECK (NOT establishes_eligibility),
  PRIMARY KEY (title_code, dimension_code)
);
'''
    sql += insert_rows('nominal_title_dimensions', ('title_code', 'dimension_code'),
                       proposed_dimensions(registers['titles']))
    sql += '''ALTER TABLE academic_authz.nominal_title_dimensions ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.nominal_title_dimensions FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.nominal_title_dimensions
 FROM PUBLIC,anon,authenticated,service_role;
CREATE TRIGGER nominal_title_dimensions_immutable
 BEFORE UPDATE OR DELETE ON academic_authz.nominal_title_dimensions
 FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
COMMENT ON TABLE academic_authz.nominal_title_dimensions IS
 'Inactive source-model composition only. Does not create a user appointment, membership, approval, entitlement or institutional authority.';
'''
    return sql


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('migration', type=Path)
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    rendered = render_title_dimensions(Path(__file__).resolve().parents[2])
    if args.check:
        if args.migration.read_text() != rendered:
            parser.exit(1, 'Title dimension migration differs from validated sources.\n')
    else:
        if not args.migration.is_file() or args.migration.stat().st_size:
            parser.exit(1, 'Refusing to overwrite history; use a new empty CLI migration.\n')
        args.migration.write_text(rendered)
    print('Title model dimensions validated; no assignments, approvals or SQL applied.')


if __name__ == '__main__':
    main()
