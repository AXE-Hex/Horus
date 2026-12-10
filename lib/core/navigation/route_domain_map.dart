import 'package:horus/core/navigation/horus_primary_destination.dart';

/// UI-A1 future-domain projection for the audited route paths.
/// Auth, shared, and system routes intentionally resolve to null.
const Map<String, HorusPrimaryDestination?> currentRouteDomains = {
  '/': null,
  '/about': HorusPrimaryDestination.more,
  '/academic-staff': HorusPrimaryDestination.colleges,
  '/access-pending': null,
  '/action-plan': HorusPrimaryDestination.university,
  '/advisor-approval': HorusPrimaryDestination.university,
  '/attendance': HorusPrimaryDestination.courses,
  '/biometrics': HorusPrimaryDestination.more,
  '/change-password': HorusPrimaryDestination.more,
  '/college-departments': HorusPrimaryDestination.colleges,
  '/college-details': HorusPrimaryDestination.colleges,
  '/college-portal': HorusPrimaryDestination.colleges,
  '/colleges-selection': HorusPrimaryDestination.colleges,
  '/control': HorusPrimaryDestination.university,
  '/conversations': HorusPrimaryDestination.messages,
  '/conversations/:conversationId': HorusPrimaryDestination.messages,
  '/courses': HorusPrimaryDestination.courses,
  '/courses/:courseId': HorusPrimaryDestination.courses,
  '/courses/:courseId/overview': HorusPrimaryDestination.courses,
  '/courses/:courseId/posts': HorusPrimaryDestination.courses,
  '/courses/:courseId/materials': HorusPrimaryDestination.courses,
  '/courses/:courseId/materials/folders/:folderId':
      HorusPrimaryDestination.courses,
  '/courses/:courseId/assignments': HorusPrimaryDestination.courses,
  '/courses/:courseId/attendance': HorusPrimaryDestination.courses,
  '/courses/:courseId/grades': HorusPrimaryDestination.courses,
  '/courses/:courseId/schedule': HorusPrimaryDestination.courses,
  '/courses/:courseId/exams': HorusPrimaryDestination.courses,
  '/courses/:courseId/people': HorusPrimaryDestination.courses,
  '/courses/:courseId/groups': HorusPrimaryDestination.courses,
  '/courses/:courseId/files': HorusPrimaryDestination.courses,
  '/create-post': HorusPrimaryDestination.feed,
  '/dashboard': HorusPrimaryDestination.university,
  '/dean-assignment': HorusPrimaryDestination.university,
  '/department-detail': HorusPrimaryDestination.colleges,
  '/digital-id': HorusPrimaryDestination.more,
  '/exam-schedule': HorusPrimaryDestination.university,
  '/feed': HorusPrimaryDestination.feed,
  '/forgot-password': null,
  '/forums': HorusPrimaryDestination.messages,
  '/grades': HorusPrimaryDestination.university,
  '/guest-registration': null,
  '/home': HorusPrimaryDestination.feed,
  '/invoices': HorusPrimaryDestination.university,
  '/language-selection': HorusPrimaryDestination.more,
  '/login': null,
  '/manage-groups': HorusPrimaryDestination.courses,
  '/manage-tas': HorusPrimaryDestination.courses,
  '/notifications': HorusPrimaryDestination.more,
  '/my-access': HorusPrimaryDestination.more,
  '/payment': HorusPrimaryDestination.university,
  '/privacy-policy': HorusPrimaryDestination.more,
  '/professor-chat': HorusPrimaryDestination.messages,
  '/professor-dashboard': HorusPrimaryDestination.courses,
  '/professor-profile': HorusPrimaryDestination.more,
  '/profile': HorusPrimaryDestination.more,
  '/progress': HorusPrimaryDestination.university,
  '/registration': HorusPrimaryDestination.university,
  '/schedule': HorusPrimaryDestination.university,
  '/schedule-builder': HorusPrimaryDestination.university,
  '/sessions': HorusPrimaryDestination.more,
  '/settings': HorusPrimaryDestination.more,
  '/specialization-projects': HorusPrimaryDestination.university,
  '/splash': null,
  '/staff-rating-detail': HorusPrimaryDestination.colleges,
  '/subject-result': HorusPrimaryDestination.university,
  '/submit-rating': HorusPrimaryDestination.colleges,
  '/support': HorusPrimaryDestination.more,
  '/theme-selection': HorusPrimaryDestination.more,
  '/transcript': HorusPrimaryDestination.university,
  '/transition': null,
  '/tutorials': HorusPrimaryDestination.more,
  '/ui-style-selection': HorusPrimaryDestination.more,
  '/welcome': null,
  '/university': HorusPrimaryDestination.university,
  '/more': HorusPrimaryDestination.more,
};

/// Resolves literal routes and the currently parameterized message route.
bool isCourseMaterialFolderPath(String path) =>
    RegExp(r'^/courses/[^/]+/materials/folders/[^/]+$').hasMatch(path);

HorusPrimaryDestination? primaryDestinationForLocation(String location) {
  final path = Uri.tryParse(location)?.path ?? location;
  if (currentRouteDomains.containsKey(path)) return currentRouteDomains[path];
  if (RegExp(r'^/conversations/[^/]+$').hasMatch(path)) {
    return HorusPrimaryDestination.messages;
  }
  if (RegExp(r'^/courses/[^/]+(?:/[^/]+)?$').hasMatch(path) ||
      isCourseMaterialFolderPath(path)) {
    return HorusPrimaryDestination.courses;
  }
  return null;
}
