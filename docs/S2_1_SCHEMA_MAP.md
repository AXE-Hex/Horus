# S2-1 Schema Map

```mermaid
erDiagram
  COLLEGES ||--o{ DEPARTMENTS : contains
  DEPARTMENTS ||--o{ COURSES : owns
  COURSES ||--o{ S2_GRADING_CONTEXTS : course
  SEMESTERS ||--o{ S2_GRADING_CONTEXTS : term
  COLLEGES ||--o{ S2_GRADING_POLICY_SCOPES : override
  S2_GRADING_POLICY_SCOPES ||--o{ S2_GRADING_POLICY_VERSIONS : versions
  S2_GRADING_POLICY_VERSIONS ||--o{ S2_GRADING_POLICY_BANDS : numeric_bands
  S2_GRADING_POLICY_VERSIONS ||--o{ S2_GRADING_POLICY_SPECIAL_RESULTS : special_results
  COLLEGES ||--o{ S2_GRADING_POLICY_TERM_PINS : resolved_scope
  SEMESTERS ||--o{ S2_GRADING_POLICY_TERM_PINS : term
  S2_GRADING_POLICY_TERM_PINS ||--o{ S2_GRADING_CONTEXTS : pins_policy
  S2_GRADING_CONTEXTS ||--o{ S2_GRADING_CONTEXT_LEAD_EVENTS : lead_history
  S2_GRADING_CONTEXTS ||--o{ S2_GRADE_STRUCTURES : structure_versions
  S2_GRADE_STRUCTURES ||--o{ S2_GRADE_COMPONENTS : components
  S2_GRADE_COMPONENTS ||--o{ S2_TA_COMPONENT_GRANTS : component_grants
  ENROLLMENTS ||--o| S2_ACADEMIC_ATTEMPTS : snapshots
  S2_ACADEMIC_ATTEMPTS ||--o| S2_GRADE_RESULTS : result_foundation
  S2_GRADING_CONTEXTS ||--o{ S2_GRADE_RESULTS : context
```

The canonical context key is `(courses.id, semesters.id)`, never a section key. The canonical attempt key is the approved `enrollments.id`; a retake is another approved enrollment and therefore another attempt. A result foundation references exactly one attempt and must match its Course + Term + pinned policy.

`s2_grading_policy_scopes.college_id IS NULL` is the single University-global scope. A College scope is optional. First context creation pins the College override if active, otherwise the global version, once for that College + term. Historical attempts and contexts reference that immutable version.

The S1 enrollment relation is observed by an after trigger only for approved rows with a canonical term and approval timestamp. S1 registration and Schedule Builder tables/RPC semantics are not rewritten.
