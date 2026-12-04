export 'domain/course.dart' show Course, CoursePrerequisite;
export 'data/models/academic_records.dart'
    show
        StudentScheduleRecord,
        CourseScheduleSummary,
        ScheduleDay,
        ScheduleType;
export 'presentation/providers/academic_summary_provider.dart'
    show AcademicSummary, academicSummaryProvider;
export 'presentation/providers/professor_provider.dart'
    show
        professorProfileProvider,
        professorProfileByIdProvider,
        availableTAsProvider,
        professorAverageRatingProvider;
export 'presentation/providers/student_schedule_provider.dart'
    show studentScheduleProvider;
export 'data/models/professor_profile_models.dart' show ProfessorProfile;
export 'presentation/widgets/schedule_presentation.dart'
    show ScheduleSupervisionBadge, timetableSessionTypeLabel;
