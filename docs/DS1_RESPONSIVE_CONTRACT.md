# DS1 Responsive Contract

The shared breakpoint source is `ResponsiveHelper.windowClassForWidth`.

| Class | Width | Intended presentation primitive |
|---|---:|---|
| Compact | `<600` | Phone composition; bottom navigation for primary destinations |
| Medium | `600–1023` | Navigation rail and workspace; contextual panel only when width allows |
| Expanded | `1024–1439` | Persistent domain sidebar and primary workspace |
| Large | `>=1440` | Sidebar, workspace, and optional detail/context pane |

`HorusResponsiveLayout` lets a feature provide compact, medium, expanded, and
large compositions with fallbacks. `HorusPageScaffold` constrains reading/page
width and derives horizontal padding from the shared class. `HorusAppShell`
provides the adaptive frame and accepts destinations/workspace content without
owning route construction or permission policy.

The shell is not wired into GoRouter in DS1. Runtime certification across
devices is separate from this source contract. Feature screens are not claimed
to be migrated or responsive merely because the shared primitives exist.
