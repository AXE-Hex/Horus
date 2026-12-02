# H13 notification action ownership

The actual NotificationsScreen -> NotificationController.markAsRead -> SharedRepository.markAsRead -> Supabase PostgREST SDK -> filtered HTTP PATCH -> confirmed ID -> provider read-state update -> allowed GoRouter destination path was exercised. Only the HTTP boundary is synthetic; AuthController, SDK, models, provider, repository, screen and routing are real.

A pending acknowledgment reproduced navigation to Profile over a newer page. The initial harness mistakes (imperative URL assertion, missing canonical profiles.self_edit capability, SDK creation in fake-clock scope) were corrected before diagnosis; original logs remain protected. Corrected reproduction: three controls passed and the covered-route case failed. One guard now captures the source ModalRoute and requires it to remain current after acknowledgment. Existing account/permission and destination checks remain intact. Successful acknowledgments still update the provider even when navigation is suppressed.

Verification: 25 focused notification tests and 1,083 full Flutter tests passed. dart format, flutter analyze, custom_lint, architecture and centralized-resource checks passed. Existing responsive notification tests cover 390/768/1366 widths; no new visual layout was introduced. No backend, routing declaration, permission, localization or dependency changes were required by this fix.

Commands and complete logs: protected notification-route-batch/results.json and horus-h13-notification-route-red5.log. New regression: test/features/shared/notification_route_ownership_test.dart. Source: lib/features/shared/presentation/screens/notifications_screen.dart. This is a bounded action correction, not whole-screen or new authorization-system certification.

Skills actually applied: diagnosing-bugs supplied a red-capable HTTP-gated reproduction; flutter-add-widget-test supplied real taps and visible route assertions; test-guard kept state and repositories real with only the network mocked; clean-code-guard reviewed the narrow guard and preserved existing behavior. clean-code-guard: clean.
