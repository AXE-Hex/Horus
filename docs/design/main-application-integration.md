# Main application: approved navigation and visual integration

## Scope and preservation

This implementation merges the approved preview into the existing application at `/home/axe/Documents/app/Horus`, based on its current working files on `ui/classic-professional-2026` (HEAD `f11cb0e0eac6233d82038ad7133eeb464e03282c`). It does not replace that application with the older `1e002ea` snapshot. Existing staged and unstaged authentication, password recovery, profile privacy, S1 registration/scheduling, S2 grading, course assignment and messaging work is retained.

The user's explicit adoption of `hest.md` supersedes the older primary navigation presentation described in ARCH-1/UI-A1 and AGENTS section 9. Existing business domains, backend capabilities and phase boundaries are preserved; this is a presentation and route-containment update, not a new role-specific product.

## Navigation and design

Five visible entries, in logical RTL order: Home, My workspace, Courses, Colleges, Messages. `primaryNavigationOrder` separates their display order from stable router branch indexes. Profile/More stays reachable through the top account menu as a retained utility branch. Colleges uses its own retained directory branch. All original feature URLs, course IDs, typed extras, authorization redirects and compatibility routes retain their contracts.

Feature routes are grouped into their owning indexed branch, including the existing ProfileMoreWorkspaceShell. Course search and branch state survive switching through account, workspace and colleges. The global bar exposes authorized page/service search, account actions and notifications. Actual screen actions remain server authorized.

Compact: floating bottom bar with selected label. Medium: navigation rail. Expanded/Large: collapsible navy sidebar with animated selected icons and gold indicator. Existing responsive breakpoints remain 600/1024/1440. Hover/focus card feedback, a responsive campus welcome composition and restrained branded artwork supplement the ten approved base colors. Reduced motion, high contrast and the existing performance setting suppress optional card/sidebar movement. Existing local Cairo/Inter fonts and four translations are reused. Intentional Digital ID artwork/theme presets remain independent of shared navigation chrome.

## Data and security

Production starts from `lib/main.dart`, validates EnvConfig, initializes the existing Supabase project and uses centralized AuthController and existing typed repositories. No fixture entrypoint or mock data is wired into production. Compile-time configuration includes only SUPABASE_URL and a validated client-safe publishable/legacy anon key; service credentials are not copied into client assets.

- Messages continue to use actual conversations/conversation_members/messages, existing membership RLS, bounded histories, confirmed sends, pagination and read receipts.
- ConversationRepository now consumes `supabaseClientProvider`, matching other repositories.
- Inbox/thread providers depend on the current authorized identity; a prior account's late response cannot populate the new inbox. UI drafts/pagination reset when identity changes, and asynchronous callbacks ignore the previous actor or disposed screen.
- Courses retain the newer semester-scoped professor/TA/management assignment implementation. The old preview catalog provider is not copied over it.
- University services preserve current route capabilities and real repositories. Institutional directory/catalog artwork and backend records retain their existing distinct sources.
- No schema, RPC, RLS, role grants, production data, security settings or Supabase publication is changed.

Read-only remote metadata confirmed the configured Horus project is active and RLS is enabled on the nine reviewed principal tables. Messaging account-boundary policies are RESTRICTIVE and member SELECT/INSERT policies remain present. This metadata inspection is not a user-level RLS/E2E test.

## Validation and limitations

See the delivery report and logs under `outputs/horus-main-integration` in the Codex workspace for actual command results. New tests cover the real router's branch retention, identity/cache clearing, and typed Supabase message history/send/refusal contracts using an isolated HTTP boundary. Existing authorization, password recovery, profile isolation, S1/S2 and route regression tests remain enabled.

No authenticated production workflow is tested by writing institutional data. The available local Supabase container has no Horus public tables, so existing SQL/RLS suites cannot be meaningfully run there without a separately provisioned Horus test database. Do not claim database-policy execution from SDK contract tests.

Existing future/unavailable functions such as unimplemented course assignments or external payment settlement are not falsely activated. Realtime metadata currently lists conversations but not messages in the publication; message history retains its existing explicit refresh behavior. No hidden schema change is made to simulate live messaging.

Android build remains a separate platform check; a web build alone does not establish APK validation. No Git commit, push or remote deployment is part of this transfer.

## Guard pass

`conversation_thread_screen.dart` — consolidated identity/mounted checks so late operations cannot clear a new actor's draft or update a disposed screen.

`app_theme.dart` — corrected the selected bottom-navigation label to gold on navy; added a contrast regression check for both themes.

clean-code-guard: 2 fixed, 0 flagged for author
