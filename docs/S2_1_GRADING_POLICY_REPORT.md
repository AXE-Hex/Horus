# S2-1 Grading Policy Report

The local migration seeds one University-global version 1 with the approved 13 numeric bands, FR and ABS special results, and `final_exam_minimum_ratio = 0.40`. Numeric boundaries are stored as decimal `numeric` lower/upper thresholds, with an inclusive upper endpoint only for A+ at 100. The baseline configuration is database data; Flutter does not define policy authority.

College overrides are optional. A College-specific version wins when configured; otherwise the University-global version is used. The first grading context for a College + term writes an immutable pin. Later activation of a newer policy does not alter that term pin, existing context, or historical attempt reference.

Policy versions and their band/special rows reject update/delete. Policy creation validates code uniqueness, exact numeric band count and identity, continuous threshold coverage, domain bounds, GPA points, special result set, and ratio before setting the scope's active version. Scope/term uniqueness and row/advisory locks prevent ambiguous version activation or duplicate configuration races.

Configuration mutation is limited to existing global or College-scoped management permissions and enforced in server functions. No configuration UI is included. The isolated local reset confirmed 13 numeric bands, 2 special results, and ratio 0.40. The S2-1 pgTAP suite also proves College override, global fallback, isolation between Colleges, and historical-version stability.
