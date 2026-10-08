part of 'create_post_screen.dart';

class _MentionsRow extends StatelessWidget {
  final List<CollegeModel> colleges;
  final List<DepartmentModel> departments;
  final String? selectedCollegeId;
  final String? selectedDepartmentId;
  final bool isDark;
  final bool isArabic;
  final ValueChanged<String?> onCollegeChanged;
  final ValueChanged<String?> onDeptChanged;

  const _MentionsRow({
    required this.colleges,
    required this.departments,
    required this.selectedCollegeId,
    required this.selectedDepartmentId,
    required this.isDark,
    required this.isArabic,
    required this.onCollegeChanged,
    required this.onDeptChanged,
  });

  Widget _dropdown<T>({
    required BuildContext context,
    required List<T> items,
    required String Function(T) idOf,
    required String? Function(T) nameArOf,
    required String Function(T) nameEnOf,
    required String? value,
    required String hint,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 0,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.white.withValues(alpha: 0.10)
            : AppColors.neutral900.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          iconSize: 14,
          isDense: true,
          dropdownColor: isDark ? _kSurface : AppColors.white,
          hint: Text(
            hint,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 12,
              color: isDark
                  ? AppColors.white.withValues(alpha: 0.38)
                  : AppColors.neutral900.withValues(alpha: 0.38),
            ),
          ),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 12,
            color: isDark ? AppColors.white : _kBg,
          ),
          items: items
              .map(
                (item) => DropdownMenuItem(
                  value: idOf(item),
                  child: Text(
                    isArabic
                        ? (nameArOf(item) ?? nameEnOf(item))
                        : nameEnOf(item),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '${t.feed.mention}:',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              color: isDark
                  ? AppColors.white.withValues(alpha: 0.38)
                  : AppColors.neutral900.withValues(alpha: 0.38),
            ),
          ),
          _dropdown(
            context: context,
            items: colleges,
            idOf: (college) => college.id,
            nameArOf: (college) => college.nameAr,
            nameEnOf: (college) => college.nameEn,
            value: selectedCollegeId,
            hint: t.feed.chooseCollege,
            onChanged: onCollegeChanged,
          ),
          if (departments.isNotEmpty)
            _dropdown(
              context: context,
              items: departments,
              idOf: (department) => department.id,
              nameArOf: (department) => department.nameAr,
              nameEnOf: (department) => department.nameEn,
              value: selectedDepartmentId,
              hint: t.feed.department,
              onChanged: onDeptChanged,
            ),
        ],
      ),
    );
  }
}

// ─── Content Field ────────────────────────────────────────────────────────────
class _ContentField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isDark;
  final ValueChanged<String> onChanged;

  const _ContentField({
    required this.controller,
    required this.focusNode,
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      maxLines: null,
      minLines: 5,
      autofocus: true,
      onChanged: onChanged,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        fontSize: 17,
        height: 1.6,
        color: isDark
            ? AppColors.white.withValues(alpha: 0.87)
            : AppColors.neutral800,
      ),
      decoration: InputDecoration(
        border: InputBorder.none,
        hintText: t.feed.contentHint,
        hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: 17,
          color: isDark
              ? AppColors.white.withValues(alpha: 0.24)
              : AppColors.neutral900.withValues(alpha: 0.26),
        ),
      ),
    );
  }
}

// ─── Link Field ───────────────────────────────────────────────────────────────
class _LinkField extends StatelessWidget {
  final TextEditingController controller;
  final bool isDark;

  const _LinkField({required this.controller, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: _kPrimary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: _kPrimary.withValues(alpha: 0.2)),
      ),
      child: TextField(
        controller: controller,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(fontSize: 14, color: _kPrimary),
        decoration: InputDecoration(
          border: InputBorder.none,
          icon: Icon(LucideIcons.link, color: _kPrimary, size: 18),
          hintText: t.feed.manualLinkHint,
          hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: _kPrimary.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }
}

// ─── Media Preview ────────────────────────────────────────────────────────────
class _MediaPreview extends StatelessWidget {
  final List<File> media;
  final ValueChanged<int> onRemove;

  const _MediaPreview({required this.media, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        physics: const BouncingScrollPhysics(),
        itemCount: media.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final isVideo = [
            '.mp4',
            '.mov',
            '.avi',
          ].any((ext) => media[i].path.toLowerCase().endsWith(ext));
          return SizedBox(
            width: 170,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: isVideo
                      ? Container(
                          color: AppColors.neutral900.withValues(alpha: 0.45),
                          child: const Center(
                            child: Icon(
                              LucideIcons.playCircle,
                              size: 44,
                              color: AppColors.white,
                            ),
                          ),
                        )
                      : Image.file(
                          media[i],
                          fit: BoxFit.cover,
                          width: 170,
                          height: double.infinity,
                        ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => onRemove(i),
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppColors.neutral900.withValues(alpha: 0.54),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: AppColors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ).animate().scale(
            delay: Duration(milliseconds: i * 50),
            duration: 200.ms,
            curve: Curves.easeOut,
          );
        },
      ),
    );
  }
}

// ─── Toolbar ──────────────────────────────────────────────────────────────────
