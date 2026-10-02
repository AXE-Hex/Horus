# S1 GPA Priority Registration Contract

## GPA authority

Registration priority uses the latest official cumulative GPA for the target semester from `semester_gpa.cumulative_gpa` (`is_official = true`). The client cannot submit GPA. At publication, the database assigns every eligible active student in the scoped college a fixed priority snapshot for that semester. The snapshot prevents later grade edits from moving a student between tiers during registration.

## Configurable policy

Priority thresholds and `opens_after` offsets are stored in `registration_priority_bands`, with a college-specific policy taking precedence over the configured global defaults. Defaults initially describe the five recommended ranges, but clients only display server-returned tier and open time. A Dean with the matching college scope controls bands and publishes the snapshot. Professors cannot change a student's tier or GPA. A Department Head can set windows only within the server-validated department scope; no distinct department GPA policy is introduced.

## Window semantics

The global registration close and scoped window start are persisted in `registration_windows`. Tier opening time is derived from that window plus the published tier offset. Confirmation checks database server time with an exclusive close boundary. Higher tiers remain eligible until the global close; opening a lower tier does not close earlier tiers. Same-tier students receive the same `opens_at`; after the tier opens, the first successful atomic confirmation receives remaining capacity.

## User interface

The status RPC returns server time, official snapshot GPA, tier, opening time, close time, and status. A local monotonic stopwatch advances that timestamp for countdown display; phone wall-clock time only affects presentation and cannot authorize confirmation. The UI updates each second and unlocks the confirm control when the displayed window opens, while the server remains the final authority. `PriorityWindowNotOpen` includes safe `opens_at` metadata when PostgreSQL returns it.

## Verification

Local pgTAP covers tier boundaries/order, common same-tier opening time, stable published snapshots, and early/late window denial behavior. Client tests cover countdown boundaries. CPH2239 exercised GPA 2.00/Tier 4 pre-open lock, nine-credit minimum, no-restart unlock, and confirmation; a GPA 3.50/Tier 1 client registered before the lower tier opened, whose direct API call was rejected. Phone-clock tampering was not performed; authorization was observed to use the server RPC response and the client only advanced its displayed countdown monotonically.

## Runtime closure status — 2026-10-02

On CPH2239 with local Supabase, the authoritative GPA 2.00 fixture displayed Tier 4, the open time, global close, and countdown while confirmation was locked. The student selected six credits and saw the nine-credit minimum; review stayed disabled. At nine credits the review control became available only after the priority opening timestamp elapsed, without restarting the app. The user then reviewed and completed registration. A GPA 3.50/Tier 1 local client successfully registered before that lower-tier window opened; the GPA 2.00 student's direct RPC call before opening returned `priority_window_not_open`. A separate earlier device pass observed the GPA-below-2 maximum of 12; the GPA 2.00 screen displayed 18. Phone wall-clock changes were not used as authorization evidence.

Fresh database pgTAP confirms stable published snapshots, tier ordering and server-clock enforcement. The local fixture snapshot recorded GPA 3.50 as Tier 1 at offset zero and GPA 2.00 as Tier 4 at the configured four-minute offset. The runtime evidence screenshots are under `docs/evidence/s1-runtime/`.
