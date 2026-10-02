# UI-A1 Profile / More Architecture

Profile / More is the personal identity and utility area, not a role dashboard. Keep identity, settings, security, and help as distinct groups under one primary destination.

```text
Profile / More
├── Identity
│   ├── Profile (edit own identity/avatar)
│   └── Digital ID
├── Settings
│   ├── Appearance/theme/style
│   ├── Language
│   └── Notification preferences (future only if current backend/settings exist)
├── Security
│   ├── Change password
│   ├── Active sessions/devices
│   ├── Biometrics/app lock (only supported/implemented controls)
│   └── Privacy policy
└── Help
    ├── Support
    ├── Tutorials
    └── About Horus
```

Notifications inbox is a shared capability surfaced by a global unread affordance and linked from Profile / More; it need not occupy primary navigation. The notification permission/read actions remain unchanged.

Digital ID (STUD-057) belongs to identity. Profile (SETT-046) owns editable account identity. Settings (SETT-047) is the grouped settings list. Security (SHAR-051), Sessions (SHAR-052), and Change Password (SETT-044) nest under Security; the currently orphan password route should become reachable via an explicit security entry after parity checks. Appearance, language and theme screens move into Settings sections. Support, tutorials, about and privacy become Help/Privacy subsections where content scope supports it.

Do not infer that current fixed-value biometric switches work; keep disabled until platform-auth behavior is implemented and verified. Notification preferences are not claimed as an existing persisted feature solely because notification inbox exists. Exclude all historical generic account/user administration from this user-owned area.
