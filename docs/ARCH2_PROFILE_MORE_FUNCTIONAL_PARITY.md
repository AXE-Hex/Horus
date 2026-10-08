# ARCH-2 Profile / More Functional Parity

All 68 action IDs mapped to `PROFILE_MORE` in UI-A1 were reconciled. `MIGRATED` here means the destination/surface is integrated into the ARCH-2 domain and existing behavior is preserved; it does not claim runtime end-to-end verification or repair a pre-existing no-op. The StyleScreen back/selection actions and Settings style toggle are explicit product removals because canonical DS v2 has one app style; the route remains a compatibility redirect.

| Action ID | Current screen | Current action | Existing classification | Permission | ARCH-2 disposition | Existing debt / behavior |
|---|---|---|---|---|---|
| ONBO-038-A001 | LanguageScreen | Back to welcome | NAVIGATION_COMPLETE | public | MIGRATED; original action retained. | No new behavior claimed. |
| ONBO-038-A002 | LanguageScreen | Select Arabic | LOCAL_ACTION_COMPLETE | public | MIGRATED; original action retained. | No new behavior claimed. |
| ONBO-038-A003 | LanguageScreen | Select English | LOCAL_ACTION_COMPLETE | public | MIGRATED; original action retained. | No new behavior claimed. |
| ONBO-038-A004 | LanguageScreen | Select German | LOCAL_ACTION_COMPLETE | public | MIGRATED; original action retained. | No new behavior claimed. |
| ONBO-038-A005 | LanguageScreen | Select Chinese | LOCAL_ACTION_COMPLETE | public | MIGRATED; original action retained. | No new behavior claimed. |
| ONBO-040-A001 | StyleScreen | Back to language | NAVIGATION_COMPLETE | public | REMOVE_PRODUCT_DECISION; `/ui-style-selection` redirects to Theme. | Retired visual-style selection under canonical DS v2; System/Light/Dark remain. |
| ONBO-040-A002 | StyleScreen | Select Classic Solid style | BROKEN_SOURCE | public | REMOVE_PRODUCT_DECISION; `/ui-style-selection` redirects to Theme. | Retired visual-style selection under canonical DS v2; System/Light/Dark remain. |
| ONBO-040-A003 | StyleScreen | Select Modern Glass style | BROKEN_SOURCE | public | REMOVE_PRODUCT_DECISION; `/ui-style-selection` redirects to Theme. | Retired visual-style selection under canonical DS v2; System/Light/Dark remain. |
| ONBO-042-A001 | ThemeScreen | Back to style selection | NAVIGATION_COMPLETE | public | MIGRATED; original action retained. | No new behavior claimed. |
| ONBO-042-A002 | ThemeScreen | Select Light theme | LOCAL_ACTION_COMPLETE | public | MIGRATED; original action retained. | No new behavior claimed. |
| ONBO-042-A003 | ThemeScreen | Select Dark theme | LOCAL_ACTION_COMPLETE | public | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-043-A001 | AboutScreen | onPressed: () => context.backToHorus(), | NAVIGATION_COMPLETE | profiles.read | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-044-A001 | ChangePasswordScreen | onPressed: () => context.backToHorus(), | NAVIGATION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-044-A002 | ChangePasswordScreen | onPressed: () => setState(() => _obscureNew = !_obscureNew), | LOCAL_ACTION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-044-A003 | ChangePasswordScreen | onPressed: () => | LOCAL_ACTION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-044-A004 | ChangePasswordScreen | onPressed: _isLoading ? null : _changePassword, | BACKEND_PATH_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-045-A001 | PrivacyPolicyScreen | onPressed: () => context.backToHorus(), | NAVIGATION_COMPLETE | profiles.read | MIGRATED; original action retained. | No new behavior claimed. |
| SHAR-049-A001 | NotificationsScreen | onPressed: () => context.backToHorus(), | NAVIGATION_COMPLETE | notifications.read | MIGRATED; original action retained. | No new behavior claimed. |
| SHAR-049-A002 | NotificationsScreen | onPressed: () { | BACKEND_PATH_COMPLETE | notifications.read | MIGRATED; original action retained. | No new behavior claimed. |
| SHAR-049-A003 | NotificationsScreen | onTap: () { | BACKEND_PATH_COMPLETE | notifications.read | MIGRATED; original action retained. | No new behavior claimed. |
| SHAR-051-A001 | SecurityScreen | onPressed: () => context.backToHorus(), | NAVIGATION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SHAR-051-A002 | SecurityScreen | onChanged: (val) {}, | NO_OP | profiles.self_edit | MIGRATED; original action retained. | Visible control is a no-op in the audited source; retain the expected workflow as debt until product decides otherwise. |
| SHAR-051-A003 | SecurityScreen | onTap: onTap, | UI_PRESENT_BACKEND_MISSING | profiles.self_edit | MIGRATED; original action retained. | Visible affordance has no implemented backend path; preserve as a tracked capability and do not represent it as complete. |
| SHAR-052-A001 | SessionsScreen | onPressed: () => context.backToHorus(), | NAVIGATION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SHAR-053-A001 | SupportScreen | onPressed: () => context.backToHorus(), | NAVIGATION_COMPLETE | support.submit | MIGRATED; original action retained. | No new behavior claimed. |
| SHAR-055-A001 | TutorialsScreen | onPressed: () => context.backToHorus(), | NAVIGATION_COMPLETE | profiles.read | MIGRATED; original action retained. | No new behavior claimed. |
| STUD-057-A001 | DigitalIDScreen | onPressed: () => context.backToHorus(), | NAVIGATION_COMPLETE | courses.enroll | MIGRATED; original action retained. | No new behavior claimed. |
| STUD-057-A002 | DigitalIDScreen | onPressed: () => _showShareDialog(context), | LOCAL_ACTION_COMPLETE | courses.enroll | MIGRATED; original action retained. | No new behavior claimed. |
| ACAD-012-A001 | ProfessorProfileScreen | onTap: () { | UI_PRESENT_BACKEND_MISSING | courses.manage, grades.manage | MIGRATED; original action retained. | Visible affordance has no implemented backend path; preserve as a tracked capability and do not represent it as complete. |
| ACAD-012-A002 | ProfessorProfileScreen | onPressed: () { | UI_PRESENT_BACKEND_MISSING | courses.manage, grades.manage | MIGRATED; original action retained. | Visible affordance has no implemented backend path; preserve as a tracked capability and do not represent it as complete. |
| ACAD-012-A003 | ProfessorProfileScreen | onTap: () { | UI_PRESENT_BACKEND_MISSING | courses.manage, grades.manage | MIGRATED; original action retained. | Visible affordance has no implemented backend path; preserve as a tracked capability and do not represent it as complete. |
| ACAD-012-A004 | ProfessorProfileScreen | onPressed: () { | UI_PRESENT_BACKEND_MISSING | courses.manage, grades.manage | MIGRATED; original action retained. | Visible affordance has no implemented backend path; preserve as a tracked capability and do not represent it as complete. |
| ACAD-012-A005 | ProfessorProfileScreen | onPressed: () => context.backToHorus(), | NAVIGATION_COMPLETE | courses.manage, grades.manage | MIGRATED; original action retained. | No new behavior claimed. |
| ACAD-012-A006 | ProfessorProfileScreen | onTap: () { | UI_PRESENT_BACKEND_MISSING | courses.manage, grades.manage | MIGRATED; original action retained. | Visible affordance has no implemented backend path; preserve as a tracked capability and do not represent it as complete. |
| SETT-046-A001 | ProfileScreen | onPressed: () => context.backToHorus(), | NAVIGATION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-046-A002 | ProfileScreen | onPressed: _isSaving ? null : _saveProfile, | BACKEND_PATH_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-046-A003 | ProfileScreen | onTap: () => _pickImage(context), | LOCAL_ACTION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-046-A004 | ProfileScreen | onTap: () async { | BACKEND_PATH_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-046-A005 | ProfileScreen | onTap: () async { | BACKEND_PATH_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-046-A006 | ProfileScreen | onTap: () { | LOCAL_ACTION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-046-A007 | ProfileScreen | onTap: onTap, | BACKEND_PATH_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-046-A008 | ProfileScreen | onTap: _isSaving ? null : _saveProfile, | BACKEND_PATH_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A001 | SettingsScreen | onTap: () { | UI_PRESENT_BACKEND_MISSING | profiles.self_edit | MIGRATED; original action retained. | Visible affordance has no implemented backend path; preserve as a tracked capability and do not represent it as complete. |
| SETT-047-A002 | SettingsScreen | onTap: () => setStateLocal(() => selectedRating = i + 1), | LOCAL_ACTION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A003 | SettingsScreen | onTap: () { | UI_PRESENT_BACKEND_MISSING | profiles.self_edit | MIGRATED; original action retained. | Visible affordance has no implemented backend path; preserve as a tracked capability and do not represent it as complete. |
| SETT-047-A004 | SettingsScreen | onTap: () => context.push('/about'), | NAVIGATION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A005 | SettingsScreen | onTap: () => context.push('/privacy-policy'), | NAVIGATION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A006 | SettingsScreen | onTap: () { | BACKEND_PATH_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A007 | SettingsScreen | onTap: onTap, | LOCAL_ACTION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A008 | SettingsScreen | onChanged: onChanged, | LOCAL_ACTION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A009 | SettingsScreen | onTap: () { | LOCAL_ACTION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A010 | SettingsScreen | onPressed: () { | NAVIGATION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A011 | SettingsScreen | onTap: () => context.push('/profile'), | NAVIGATION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A012 | SettingsScreen | onTap: () => context.push('/profile'), | NAVIGATION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A013 | SettingsScreen | onTap: () => context.push('/forgot-password'), | NAVIGATION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A014 | SettingsScreen | onChanged: _handleThemeSwitch, | LOCAL_ACTION_COMPLETE | profiles.self_edit | Replaced with System/Light/Dark `ThemeController` options; semantics retained. | No new behavior claimed. |
| SETT-047-A015 | SettingsScreen | onTap: _handleStyleSwitch, | LOCAL_ACTION_COMPLETE | profiles.self_edit | REMOVE_PRODUCT_DECISION; `/ui-style-selection` redirects to Theme. | Retired visual-style selection under canonical DS v2; System/Light/Dark remain. |
| SETT-047-A016 | SettingsScreen | onChanged: (val) { | LOCAL_ACTION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A017 | SettingsScreen | onChanged: _toggleNotifications, | LOCAL_ACTION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A018 | SettingsScreen | onTap: () => context.push('/notifications'), | NAVIGATION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A019 | SettingsScreen | onTap: () { | UI_PRESENT_BACKEND_MISSING | profiles.self_edit | MIGRATED; original action retained. | Visible affordance has no implemented backend path; preserve as a tracked capability and do not represent it as complete. |
| SETT-047-A020 | SettingsScreen | onTap: () => _showLanguageSelector(context, ref), | LOCAL_ACTION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A021 | SettingsScreen | onTap: () => _showSupportDialog(context, isArabic), | LOCAL_ACTION_COMPLETE | profiles.self_edit | MIGRATED; original action retained. | No new behavior claimed. |
| SETT-047-A022 | SettingsScreen | onTap: () => _showFeedbackDialog(context, isArabic, isGlass), | UI_PRESENT_BACKEND_MISSING | profiles.self_edit | MIGRATED; original action retained. | Visible affordance has no implemented backend path; preserve as a tracked capability and do not represent it as complete. |
| SETT-047-A023 | SettingsScreen | onTap: () { | UI_PRESENT_BACKEND_MISSING | profiles.self_edit | MIGRATED; original action retained. | Visible affordance has no implemented backend path; preserve as a tracked capability and do not represent it as complete. |
| STUD-057-A003 | DigitalIDScreen | onTap: _toggleFlip, | LOCAL_ACTION_COMPLETE | courses.enroll | MIGRATED; original action retained. | No new behavior claimed. |
| STUD-057-A004 | DigitalIDScreen | onTap: () => _updateState(() { | LOCAL_ACTION_COMPLETE | courses.enroll | MIGRATED; original action retained. | No new behavior claimed. |
| STUD-057-A005 | DigitalIDScreen | onTap: () => | LOCAL_ACTION_COMPLETE | courses.enroll | MIGRATED; original action retained. | No new behavior claimed. |

## Data and authorization notes

- `ProfileScreen` retains existing direct presentation-level Supabase access: the current profile read/update RPC and avatar Storage upload remain unchanged. This ARCH-2 pass did not move them because that refactor needs isolated behavior and repository tests.
- Password update remains authenticated Supabase Auth through the existing controller.
- Notification list/read actions remain on the existing notification controller/repository path. Existing fetch error handling can still present an empty list; no server contract changed.
- Session metadata remains on the current session provider/repository; the source action for revocation remains disabled.
- UI permission visibility and existing route guards were kept. Database/RPC/RLS remains authoritative.
- The legacy tutorial/static support content remains product-static. Existing fake feedback/test-notification actions remain identified as local/mock behavior.
- No account/user administration functionality was added.
