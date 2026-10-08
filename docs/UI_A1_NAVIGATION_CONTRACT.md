# UI-A1 Primary Navigation Contract

The five primary domains are constant on phone, tablet and desktop. No Dashboard destination is added. Role-specific capabilities change available actions and scoped data, not the app structure.

## Phone

Five-item primary bottom navigation, at most: Feed, Messages, Courses, University, Profile / More. The selected destination has its own nested stack. Secondary details use page navigation; small confirmations use dialogs; major multi-step tasks use full screens/workflows.

## Tablet

Use the same five domains in an adaptive Navigation Rail with contextual content. A selected domain can show list + detail panes when width supports it; do not create tablet-only role dashboards.

## Desktop

Persistent sidebar with the same five domains, main workspace and optional contextual/detail pane. Course workspace and conversation views may use master/detail. This remains one app architecture, not a website dashboard.

## Destination state preservation

- Feed: preserve scroll offset and active filter/search query when changing primary destination; refresh content according to existing backend semantics on return.
- Messages: preserve selected conversation and list scroll; restore thread draft only if secure local/provider state supports it.
- Courses: preserve selected course, active workspace tab and list position. Revalidate permissions and course membership on return.
- University: preserve service navigation stack and in-progress form/provider state; destructive/stale workflows revalidate before submit.
- Profile / More: preserve selected settings section; never retain passwords or sensitive ID image data in transient navigation state.

Primary-destination switching preserves each destination's branch stack. Back first unwinds the current detail/tab workflow; at the branch root it returns according to platform convention without silently submitting/discarding work. Unsaved forms prompt only when meaningful edits exist. Deep-linked details open their parent branch and support stable-ID data reload.

## Capability visibility

The shell stays identical across roles. A capability may expose a relevant operation in Courses or University; the same route/action/backend checks still apply. Do not add Professor Mode, Admin Mode, Dean Dashboard or Student Dashboard. Global auth/permission refresh is not a feature-data subscription.
