# OPS1-B — Timestamp Trigger Analysis

## Result

**`TIMESTAMP_TRIGGER_EQUIVALENCE = YES` for the observable contract tested.**

The local migration replay and remote catalog use different definitions:

- Local: PostgreSQL `moddatetime` extension; 17 triggers call `moddatetime('updated_at')`.
- Remote: PL/pgSQL `public.horus_set_updated_at()`; 17 triggers call it with no arguments. Its live body is `BEGIN NEW.updated_at = now(); RETURN NEW; END;`.

Catalog metadata confirms each paired trigger is `BEFORE UPDATE FOR EACH ROW`, has no `WHEN` condition, and targets a non-null `timestamp with time zone` `updated_at` column with `now()` default. The only trigger-argument difference is the local extension's `updated_at` argument. The remote helper is invoker-security (`SECURITY DEFINER = false`), and its body does not resolve database objects by name.

Exact local/remote trigger, column, helper, and function catalog rows are in [`evidence/ops1b/timestamp_trigger_catalog.json`](evidence/ops1b/timestamp_trigger_catalog.json). The controlled SQL is [`evidence/ops1b/timestamp_trigger_behavior.sql`](evidence/ops1b/timestamp_trigger_behavior.sql); it runs only against the local container inside a transaction and rolls back all created objects/data.

## Controlled behavior checks

The test ran both implementations on temporary probe tables with `updated_at timestamptz NOT NULL`, under `Pacific/Kiritimati`:

| Behavior | `moddatetime('updated_at')` | `horus_set_updated_at()` | Result |
|---|---|---|---|
| Trigger timing/event/row scope | Before update, UPDATE, each row | Before update, UPDATE, each row | Same catalog behavior |
| Manual `updated_at` supplied by UPDATE | Replaced by transaction timestamp | Replaced by `now()` | Same |
| Manual `NULL` assignment to NOT NULL column | Replaced before constraint check | Replaced before constraint check | Both updates succeed; same |
| Multi-row update | Every row gets transaction timestamp | Every row gets transaction timestamp | Same; observed timestamp spread `0.000000` seconds in this run |
| Time zone / instant | `timestamptz` compares equal to transaction timestamp | `now()` compares equal to transaction timestamp | Same instant under non-UTC local zone |
| Two updates separated by 100 ms within one transaction | Timestamp remains transaction-stable | Timestamp remains transaction-stable | Same; observed delta `0.000000` seconds for both |

The first exploratory probe initially assumed the C extension would advance between updates within a transaction. Both measured deltas were `0.000000`, so that unsupported assumption was discarded and the final probe asserts transaction-stable values for both implementations. The completed experiment passed and rolled back.

These checks cover the behavior relevant to all 17 current triggers. They do not claim byte-identical implementations or identical behavior outside the tested PostgreSQL trigger contract.

## Complete affected-table list

For every row, local helper is `public.moddatetime()` with one trigger argument (`updated_at`); remote helper is `public.horus_set_updated_at()` with no arguments. Trigger timing, event, row level, and condition are identical. All paired columns have the same type/nullability/default.

| Table | Local trigger | Remote trigger | Observable behavior | Application risk |
|---|---|---|---|---|
| `action_plan_items` | `action_plan_items_updated_at` | `action_plan_items_updated_at` | Transaction-stable `updated_at` on every update | No observed difference |
| `colleges` | `colleges_updated_at` | `colleges_updated_at` | Same | No observed difference |
| `conversations` | `conversations_updated_at` | `conversations_updated_at` | Same | No observed difference |
| `courses` | `courses_updated_at` | `courses_updated_at` | Same | No observed difference |
| `departments` | `departments_updated_at` | `departments_updated_at` | Same | No observed difference |
| `enrollments` | `enrollments_updated_at` | `enrollments_updated_at` | Same | No observed difference |
| `grades` | `grades_updated_at` | `grades_updated_at` | Same | No observed difference in grade timestamp semantics |
| `invoice_schedules` | `invoice_schedules_updated_at` | `invoice_schedules_updated_at` | Same | No observed difference in finance timestamp semantics |
| `invoices` | `invoices_updated_at` | `invoices_updated_at` | Same | No observed difference in finance timestamp semantics |
| `library_borrows` | `library_borrows_updated_at` | `library_borrows_updated_at` | Same | No observed difference |
| `library_items` | `library_items_updated_at` | `library_items_updated_at` | Same | No observed difference |
| `online_exams` | `online_exams_updated_at` | `online_exams_updated_at` | Same | No observed difference in exam timestamp semantics |
| `post_comments` | `post_comments_updated_at` | `post_comments_updated_at` | Same | No observed difference |
| `posts` | `posts_updated_at` | `posts_updated_at` | Same | No observed difference |
| `profiles` | `profiles_updated_at` | `profiles_updated_at` | Same | No observed difference in profile timestamp semantics |
| `registration_requests` | `registration_requests_updated_at` | `registration_requests_updated_at` | Same | No observed difference in registration timestamp semantics |
| `semester_gpa` | `semester_gpa_updated_at` | `semester_gpa_updated_at` | Same | No observed difference |

## Why implementations differ

- The checked-in repository explicitly enables `moddatetime` in `002_extensions.sql` and consistently uses it in its table migrations. It is the repository's implementation of automatic `updated_at` maintenance.
- The remote schema has no `moddatetime` extension and instead contains a custom invoker PL/pgSQL helper. This may have been introduced to avoid an extension dependency while keeping transaction timestamp behavior, but that reason is an inference; no source migration or operator record establishes provenance.
- GitHub and local history searches found no original `horus_set_updated_at` migration file. The live remote definition and all call sites are known; the creating migration/source is not.

## Canonical recommendation

**`CANONICAL_TIMESTAMP_IMPLEMENTATION = B — `public.horus_set_updated_at()` with `now()`**.

Reasons:

- It matches the established remote implementation.
- It is plain PL/pgSQL and needs no extension installation or C-library dependency.
- It works in local Supabase/PostgreSQL and hosted PostgreSQL.
- It is a small, auditable, invoker-security function whose body uses no relation lookup and no dynamic SQL.
- Controlled tests show the same tested timestamp, null, manual-assignment, timezone, and multi-row behavior as the current local extension triggers.

The repository continues to replay its existing migrations unchanged. Any later adoption for new/changed triggers must occur through an authorized forward-only migration, with the helper defined before a trigger uses it. OPS1-B creates no migration and changes no database schema.
