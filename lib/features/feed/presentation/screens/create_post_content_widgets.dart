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
        spacing: AppSpacing.itemSpacing,
        runSpacing: AppSpacing.itemSpacing,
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
      autofocus: false,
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
              ? AppColors.white.withValues(alpha: 0.55)
              : AppColors.neutral900.withValues(alpha: 0.55),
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
  final List<_SelectedPostMedia> media;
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
          final isVideo = media[i].isVideo;
          return SizedBox(
            width: 170,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: isVideo
                      ? Material(
                          color: AppColors.neutral900.withValues(alpha: 0.65),
                          child: InkWell(
                            onTap: () => showDialog<void>(
                              context: context,
                              builder: (_) =>
                                  _LocalVideoPreview(file: media[i].file),
                            ),
                            child: const Center(
                              child: Icon(
                                LucideIcons.playCircle,
                                size: 44,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        )
                      : GestureDetector(
                          onTap: () => showDialog<void>(
                            context: context,
                            builder: (context) => Dialog.fullscreen(
                              child: Stack(
                                children: [
                                  Center(
                                    child: InteractiveViewer(
                                      child: _SelectedImage(media: media[i]),
                                    ),
                                  ),
                                  PositionedDirectional(
                                    top: AppSpacing.md,
                                    end: AppSpacing.md,
                                    child: IconButton(
                                      tooltip: t.common.close,
                                      onPressed: () => Navigator.pop(context),
                                      icon: const Icon(Icons.close),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          child: _SelectedImage(
                            media: media[i],
                            thumbnail: true,
                          ),
                        ),
                ),
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: IconButton.filled(
                    tooltip: t.common.close,
                    onPressed: () => onRemove(i),
                    icon: const Icon(Icons.close_rounded, size: 18),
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

class _SelectedImage extends StatelessWidget {
  const _SelectedImage({required this.media, this.thumbnail = false});

  final _SelectedPostMedia media;
  final bool thumbnail;

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
    future: media.bytes,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Center(child: Icon(Icons.broken_image_outlined));
      }
      final bytes = snapshot.data;
      if (bytes == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return Image.memory(
        bytes,
        fit: thumbnail ? BoxFit.cover : BoxFit.contain,
        width: thumbnail ? 170 : null,
        height: thumbnail ? double.infinity : null,
        errorBuilder: (context, error, stackTrace) =>
            const Center(child: Icon(Icons.broken_image_outlined)),
      );
    },
  );
}

class _LocalVideoPreview extends StatefulWidget {
  const _LocalVideoPreview({required this.file});
  final XFile file;

  @override
  State<_LocalVideoPreview> createState() => _LocalVideoPreviewState();
}

class _LocalVideoPreviewState extends State<_LocalVideoPreview> {
  VideoPlayerController? _player;
  ChewieController? _controls;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final player = kIsWeb
          ? VideoPlayerController.networkUrl(Uri.parse(widget.file.path))
          : VideoPlayerController.file(File(widget.file.path));
      _player = player;
      await player.initialize();
      if (!mounted || !identical(_player, player)) return;
      _controls = ChewieController(
        videoPlayerController: player,
        aspectRatio: player.value.aspectRatio > 0
            ? player.value.aspectRatio
            : 16 / 9,
        autoPlay: false,
        allowMuting: true,
        allowFullScreen: true,
      );
      setState(() {});
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controls?.dispose();
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Dialog.fullscreen(
    child: Stack(
      children: [
        Center(
          child: _failed
              ? Text(t.feed.mediaUnavailable)
              : _controls == null
              ? const CircularProgressIndicator()
              : AspectRatio(
                  aspectRatio: _controls!.aspectRatio ?? 16 / 9,
                  child: Chewie(controller: _controls!),
                ),
        ),
        PositionedDirectional(
          top: AppSpacing.md,
          end: AppSpacing.md,
          child: IconButton(
            tooltip: t.common.close,
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ),
      ],
    ),
  );
}
