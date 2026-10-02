# ARCH-1 Navigation Contract

## Primary navigation

The same ordered domains appear for every role and form factor:

1. Feed
2. Messages
3. Courses
4. University
5. Profile / More

There is no Dashboard destination. Labels are localized through `assets/translations`; destination identity and root locations come from `HorusPrimaryDestination`.

## Adaptive presentation

- Compact (<600 px): five-item bottom navigation inside the system safe area.
- Medium (600–1023 px): a navigation rail beside the active workspace.
- Expanded (1024 px and wider): persistent application sidebar beside the active workspace. A detail pane is shown only when a feature supplies one.
- Window class boundaries use DS1 `ResponsiveHelper`, without feature-specific breakpoints.

## Selection and navigation

The shell derives its selected destination from the current URI through `primaryDestinationForLocation`. It does not keep a separate index that can disagree with the route. Parameterized conversation routes select Messages. Existing routes select their UI-A1 owning domain; Authentication and System routes remain outside the shell.

Selecting a different primary destination uses `StatefulNavigationShell.goBranch`, preserving that branch's route stack. Selecting the already-active destination returns that branch to its root. A compatibility page outside a branch uses its URI-derived domain and a primary tap enters that domain root. This is one consistent reselect policy.

## Back behavior

- A nested branch route unwinds to its parent, including a message thread to the conversation list.
- At a primary branch root, the platform `BackButtonDispatcher` behavior applies; switching a tab does not add duplicate root pages to the stack.
- Legacy flat screens continue to use their existing route/back behavior under the outer shell.
- Existing payload recovery pages and route-level guards are unchanged.

## State preservation

The `StatefulShellRoute.indexedStack` preserves mounted branch roots and branch-local route stacks while navigating among primary roots. Conversation selection/detail is in its own branch. Existing Feed/provider state retains its current lifecycle behavior; the shell does not create duplicate feature providers or subscriptions. Legacy screens that remain flat routes are not yet guaranteed a retained per-domain stack; their route contract is preserved for later migration.

## Authorization

The shell is presentation and navigation only. Current `AuthState` refresh and `redirectForAuthState` checks remain global. A deep link to an existing feature still passes its current route capability and active-account checks. Actions and backend data retain their current authorization scopes. University and More roots are role-ready navigation containers; each listed route is filtered by its existing permission, and each target route still applies its existing guard.

## Accessibility and direction

Material 3 navigation widgets provide selected semantics and keyboard handling. Localized labels provide names in each locale. Flutter's ambient directionality controls navigation layout; semantic destination order remains Feed → Messages → Courses → University → More in Arabic and English. Bottom navigation is safe-area aware. The shared DS1 minimum target contract remains 44 px; rendered targets use Material navigation component dimensions.
