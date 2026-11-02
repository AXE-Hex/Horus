part of 'college_portal_screen.dart';

extension _CollegePortalDirectories on _CollegePortalScreenState {
  String _facultyDirectoryLocation(StaticCollegeData college, int section) =>
      section == 2
      ? academicDepartmentsLocation(college.id)
      : academicProgramsLocation(college.id);
}
