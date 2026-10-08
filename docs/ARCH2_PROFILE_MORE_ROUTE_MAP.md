# ARCH-2 Profile / More Route Map

Existing UI-A1 route paths remain stable. `PROFILE_MORE` shell routes use the new context shell; language/theme retain onboarding behavior before authentication. The style path is a compatibility redirect. Permission values are copied from the current UI-A1 route evidence.

| Screen ID | Current route | Screen | Existing permission | ARCH-2 behavior | Back / compatibility |
|---|---|---|---|---|---|
| ACAD-012 | `/professor-profile` | ProfessorProfileScreen | grades.manage, courses.manage | ProfileMoreWorkspaceShell; More stays selected | Preserve old path and route state; router-aware back returns to More when no parent exists. |
| STUD-057 | `/digital-id` | DigitalIDScreen | courses.enroll | ProfileMoreWorkspaceShell; More stays selected | Preserve old path and route state; router-aware back returns to More when no parent exists. |
| ONBO-038 | `/language-selection` | LanguageScreen | None / public onboarding | Onboarding outside app shell signed out; router-aware shell with More selected when auth is ready | Preserve old path and route state; router-aware back returns to More when no parent exists. |
| ONBO-042 | `/theme-selection` | ThemeScreen | None / public onboarding | Onboarding outside app shell signed out; router-aware shell with More selected when auth is ready | Preserve old path and route state; router-aware back returns to More when no parent exists. |
| ONBO-040 | `/ui-style-selection` | StyleScreen | None / public onboarding | Redirect to `/theme-selection`; chooser retired | Preserve old path and route state; router-aware back returns to More when no parent exists. |
| SETT-043 | `/about` | AboutScreen | profiles.read | ProfileMoreWorkspaceShell; More stays selected | Preserve old path and route state; router-aware back returns to More when no parent exists. |
| SETT-044 | `/change-password` | ChangePasswordScreen | profiles.self_edit | ProfileMoreWorkspaceShell; More stays selected | Preserve old path and route state; router-aware back returns to More when no parent exists. |
| SETT-045 | `/privacy-policy` | PrivacyPolicyScreen | profiles.read | ProfileMoreWorkspaceShell; More stays selected | Preserve old path and route state; router-aware back returns to More when no parent exists. |
| SETT-046 | `/profile` | ProfileScreen | profiles.self_edit | ProfileMoreWorkspaceShell; More stays selected | Preserve old path and route state; router-aware back returns to More when no parent exists. |
| SETT-047 | `/settings` | SettingsScreen | profiles.self_edit | ProfileMoreWorkspaceShell; More stays selected | Preserve old path and route state; router-aware back returns to More when no parent exists. |
| SHAR-051 | `/biometrics` | SecurityScreen | profiles.self_edit | ProfileMoreWorkspaceShell; More stays selected | Preserve old path and route state; router-aware back returns to More when no parent exists. |
| SHAR-049 | `/notifications` | NotificationsScreen | notifications.read | ProfileMoreWorkspaceShell; More stays selected | Preserve old path and route state; router-aware back returns to More when no parent exists. |
| SHAR-052 | `/sessions` | SessionsScreen | profiles.self_edit | ProfileMoreWorkspaceShell; More stays selected | Preserve old path and route state; router-aware back returns to More when no parent exists. |
| SHAR-053 | `/support` | SupportScreen | support.submit | ProfileMoreWorkspaceShell; More stays selected | Preserve old path and route state; router-aware back returns to More when no parent exists. |
| SHAR-055 | `/tutorials` | TutorialsScreen | profiles.read | ProfileMoreWorkspaceShell; More stays selected | Preserve old path and route state; router-aware back returns to More when no parent exists. |

## Shell coverage

- 12 authenticated routes are nested under `ProfileMoreWorkspaceShell`.
- `/language-selection` and `/theme-selection` are shared onboarding/settings paths and receive the Horus shell only for a ready authenticated identity.
- `/ui-style-selection` is retained as a redirect alias.
- The More root remains `/more`; current nested detail paths are not renamed.
- The router extracts the same original `GoRoute` objects, preserving `state.extra`, route builders, and guards.
