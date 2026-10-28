import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/features/academic/presentation/screens/courses_screen.dart';
import 'package:horus/features/academic/presentation/screens/course_workspace_screen.dart';
import 'package:horus/features/feed/presentation/screens/feed_screen.dart';
import 'package:horus/features/messaging/presentation/screens/conversation_list_screen.dart';
import 'package:horus/features/messaging/presentation/screens/conversation_thread_screen.dart';
import 'package:horus/features/navigation/presentation/screens/domain_landing_screen.dart';
import 'package:horus/features/university/presentation/screens/university_home_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/colleges_screen.dart';

final List<StatefulShellBranch> horusPrimaryBranches = [
  StatefulShellBranch(
    navigatorKey: feedNavigatorKey,
    restorationScopeId: 'horus-feed',
    routes: [
      GoRoute(path: '/feed', builder: (context, state) => const FeedScreen()),
    ],
  ),
  StatefulShellBranch(
    navigatorKey: messagesNavigatorKey,
    restorationScopeId: 'horus-messages',
    routes: [
      GoRoute(
        path: '/conversations',
        builder: (context, state) => const ConversationListScreen(),
        routes: [
          GoRoute(
            path: ':conversationId',
            builder: (context, state) => ConversationThreadScreen(
              conversationId: state.pathParameters['conversationId']!,
            ),
          ),
        ],
      ),
    ],
  ),
  StatefulShellBranch(
    navigatorKey: coursesNavigatorKey,
    restorationScopeId: 'horus-courses',
    routes: [
      GoRoute(
        path: '/courses',
        builder: (context, state) => const CoursesScreen(),
        routes: [
          GoRoute(
            path: ':courseId',
            builder: (context, state) => CourseWorkspaceScreen(
              courseId: state.pathParameters['courseId']!,
            ),
            routes: [
              GoRoute(
                path: ':section',
                redirect: (context, state) {
                  final courseId = Uri.encodeComponent(
                    state.pathParameters['courseId']!,
                  );
                  final section = state.pathParameters['section'];
                  if (section == 'files') {
                    return '/courses/$courseId/materials';
                  }
                  return CourseWorkspaceSectionX.contains(section)
                      ? null
                      : '/courses/$courseId';
                },
                builder: (context, state) => CourseWorkspaceScreen(
                  courseId: state.pathParameters['courseId']!,
                  section: CourseWorkspaceSectionX.parse(
                    state.pathParameters['section'],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  ),
  StatefulShellBranch(
    navigatorKey: universityNavigatorKey,
    restorationScopeId: 'horus-university',
    routes: [
      GoRoute(
        path: '/university',
        builder: (context, state) => const UniversityHomeScreen(),
      ),
    ],
  ),
  StatefulShellBranch(
    navigatorKey: moreNavigatorKey,
    restorationScopeId: 'horus-more',
    routes: [
      GoRoute(
        path: '/more',
        builder: (context, state) => const ProfileMoreLandingScreen(),
      ),
    ],
  ),
  StatefulShellBranch(
    restorationScopeId: 'horus-colleges',
    routes: [
      GoRoute(
        path: '/colleges-selection',
        builder: (_, _) =>
            const CollegesScreen(isOnboarding: false, showSpotlight: true),
      ),
    ],
  ),
];

final feedNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'feed');
final messagesNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'messages');
final coursesNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'courses');
final universityNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'university',
);
final moreNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'more');
