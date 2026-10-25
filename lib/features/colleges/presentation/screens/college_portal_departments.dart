part of 'college_portal_screen.dart';

extension _CollegePortalDepartments on _CollegePortalScreenState {
  Widget _buildDepartmentsSection(
    StaticCollegeData college,
    Color color,
    bool isArabic,
  ) {
    final departments = isArabic
        ? college.departmentsAr
        : college.departmentsEn;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(LucideIcons.grid, color: color, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                t.extracted.scientific_departments,
                style: theme.textTheme.titleLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final department in departments)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: AppCard(
              variant: AppCardVariant.academic,
              child: Row(
                children: [
                  Icon(LucideIcons.graduationCap, color: color, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(department, style: theme.textTheme.bodyLarge),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
