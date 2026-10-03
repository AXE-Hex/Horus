import 'package:horus/core/router/back_navigation.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/feed/data/repositories/post_repository.dart';
import 'package:horus/features/feed/domain/models/post_model.dart';
import 'package:horus/features/institutional/data/models/institutional_models.dart';
import 'package:horus/features/institutional/data/repositories/institutional_repository.dart';
import 'package:horus/features/feed/presentation/providers/feed_provider.dart';
import 'package:horus/features/feed/presentation/widgets/link_preview_widget.dart';
import 'package:horus/features/shared/presentation/widgets/premium_success_overlay.dart';
import 'package:horus/shared/layout/horus_page_body.dart';
import 'package:horus/shared/widgets/app_button.dart';

part 'create_post_author_widgets.dart';
part 'create_post_content_widgets.dart';
part 'create_post_toolbar_widgets.dart';

// ─── Tokens ───────────────────────────────────────────────────────────────────
const _kPrimary = AppColors.navy600;
const _kSurface = AppColors.neutral800;
const _kBg = AppColors.darkBackground;
const _kBorderLight = AppColors.neutral200;

class CreatePostScreen extends ConsumerStatefulWidget {
  final PostType initialType;
  const CreatePostScreen({super.key, this.initialType = PostType.text});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _contentController = TextEditingController();
  final _linkController = TextEditingController();
  final _focusNode = FocusNode();

  String? _selectedCollegeId;
  String? _selectedDepartmentId;
  List<CollegeModel> _colleges = [];
  List<DepartmentModel> _departments = [];

  String? _detectedLink;
  late PostType _currentType;
  bool _postAsCollege = false;
  bool _isLoading = false;
  final List<File> _selectedMedia = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final canPostAnnouncement = ref
        .read(authControllerProvider)
        .hasPermission(RolePermission.createAnnouncements);
    _currentType =
        widget.initialType == PostType.announcement && !canPostAnnouncement
        ? PostType.text
        : widget.initialType;
    _contentController.addListener(() {
      setState(() {});
    });
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final colleges = await ref
          .read(institutionalRepositoryProvider)
          .getColleges();
      if (mounted) setState(() => _colleges = colleges);
    } catch (_) {
      // The optional college mention list can be loaded again next visit.
    }
  }

  Future<void> _loadDepartments(String collegeId) async {
    try {
      final depts = await ref
          .read(institutionalRepositoryProvider)
          .getDepartments(collegeId: collegeId);
      if (mounted) {
        setState(() {
          _departments = depts;
          _selectedDepartmentId = null;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.academic.error)));
      }
    }
  }

  @override
  void dispose() {
    _contentController.dispose();
    _linkController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _pickMedia(bool isVideo) async {
    try {
      if (isVideo) {
        final XFile? video = await _picker.pickVideo(
          source: ImageSource.gallery,
          maxDuration: const Duration(minutes: 5),
        );
        if (video != null) setState(() => _selectedMedia.add(File(video.path)));
      } else {
        final List<XFile> images = await _picker.pickMultiImage(limit: 10);
        if (images.isNotEmpty) {
          setState(
            () => _selectedMedia.addAll(images.map((x) => File(x.path))),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.academic.error)));
      }
    }
  }

  Future<void> _submitPost() async {
    final content = _contentController.text.trim();
    if (content.isEmpty) return;
    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    try {
      final repository = ref.read(postRepositoryProvider);
      final userId = ref.read(authControllerProvider).user!.id;

      List<String> uploadedUrls = [];
      for (var file in _selectedMedia) {
        final url = await repository.uploadMedia(file);
        if (url != null) uploadedUrls.add(url);
      }

      String? collegeId;
      if (_postAsCollege) {
        final college = await ref
            .read(institutionalRepositoryProvider)
            .getCollegeForDean(userId);
        collegeId = college?.id;
      } else {
        collegeId = _selectedCollegeId;
      }

      final post = await repository.createPost(
        content: content,
        type: _currentType,
        mediaUrls: uploadedUrls,
        linkUrl:
            _detectedLink ??
            (_currentType == PostType.link
                ? _linkController.text.trim()
                : null),
        collegeId: collegeId,
        departmentId: _selectedDepartmentId,
      );

      ref.read(feedProvider.notifier).addPost(post);

      if (mounted) {
        PremiumSuccessOverlay.show(
          context,
          title: t.extracted.posted_successfully,
          message: t.extracted.your_post_is_now_live_on_the_feed,
        );
        context.backToHorus();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.academic.error),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = ref.watch(authControllerProvider);
    final canPostAsCollege = authState.hasPermission(
      RolePermission.createAnnouncements,
    );
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final isEmpty = _contentController.text.trim().isEmpty;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: _buildAppBar(isDark, isEmpty),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: HorusPageBody(
                maxWidth: AppLayout.readingWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Type selector banner ─────────────────────────────────
                    if (_currentType == PostType.announcement)
                      const _AnnouncementBanner(),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg,
                        0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // ── Author Header ──────────────────────────────────
                          _AuthorHeader(
                            authState: authState,
                            canPostAsCollege: canPostAsCollege,
                            postAsCollege: _postAsCollege,
                            isDark: isDark,
                            onToggleCollege: () => setState(
                              () => _postAsCollege = !_postAsCollege,
                            ),
                          ),

                          const SizedBox(height: 16),

                          // ── Mentions ────────────────────────────────────────
                          if (!_postAsCollege && _colleges.isNotEmpty)
                            _MentionsRow(
                              colleges: _colleges,
                              departments: _departments,
                              selectedCollegeId: _selectedCollegeId,
                              selectedDepartmentId: _selectedDepartmentId,
                              isDark: isDark,
                              isArabic: isArabic,
                              onCollegeChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedCollegeId = val;
                                    _selectedDepartmentId = null;
                                    _departments = [];
                                  });
                                  _loadDepartments(val);
                                }
                              },
                              onDeptChanged: (val) =>
                                  setState(() => _selectedDepartmentId = val),
                            ),

                          const SizedBox(height: 12),

                          // ── Content Field ───────────────────────────────────
                          _ContentField(
                            controller: _contentController,
                            focusNode: _focusNode,
                            isDark: isDark,
                            onChanged: (text) {
                              final urlRegExp = RegExp(
                                r'(https?:\/\/(?:www\.|(?!www))[a-zA-Z0-9][a-zA-Z0-9-]+[a-zA-Z0-9]\.[^\s]{2,}|www\.[a-zA-Z0-9][a-zA-Z0-9-]+[a-zA-Z0-9]\.[^\s]{2,})',
                              );
                              final match = urlRegExp.firstMatch(text);
                              if (match != null) {
                                var link = text.substring(
                                  match.start,
                                  match.end,
                                );
                                if (!link.startsWith('http')) {
                                  link = 'https://$link';
                                }
                                if (_detectedLink != link) {
                                  setState(() => _detectedLink = link);
                                }
                              } else if (_detectedLink != null) {
                                setState(() => _detectedLink = null);
                              }
                            },
                          ),

                          const SizedBox(height: 12),

                          // ── Link Preview ────────────────────────────────────
                          if (_detectedLink != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: LinkPreviewWidget(url: _detectedLink!),
                            ).animate().fadeIn().slideY(begin: 0.1, end: 0),

                          // ── Manual Link Field ───────────────────────────────
                          if (_currentType == PostType.link &&
                              _detectedLink == null)
                            _LinkField(
                              controller: _linkController,
                              isDark: isDark,
                            ).animate().fadeIn().slideY(begin: 0.08, end: 0),
                        ],
                      ),
                    ),

                    // ── Media Preview ──────────────────────────────────────────
                    if (_selectedMedia.isNotEmpty)
                      _MediaPreview(
                        media: _selectedMedia,
                        onRemove: (i) =>
                            setState(() => _selectedMedia.removeAt(i)),
                      ).animate().fadeIn().slideY(begin: 0.06, end: 0),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ),

          // ── Bottom Toolbar ─────────────────────────────────────────────────
          _Toolbar(
            isDark: isDark,
            currentType: _currentType,
            selectedCount: _selectedMedia.length,
            canPostAnnouncement: canPostAsCollege,
            onPickImage: () => _pickMedia(false),
            onPickVideo: () => _pickMedia(true),
            onToggleLink: () => setState(
              () => _currentType = _currentType == PostType.link
                  ? PostType.text
                  : PostType.link,
            ),
            onToggleAnnouncement: () => setState(
              () => _currentType = _currentType == PostType.announcement
                  ? PostType.text
                  : PostType.announcement,
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDark, bool isEmpty) {
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.surface,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      shadowColor: AppColors.neutral900.withValues(alpha: 0.12),
      leading: IconButton(
        onPressed: () => context.backToHorus(),
        tooltip: t.common.close,
        icon: Icon(
          LucideIcons.x,
          size: 22,
          color: isDark
              ? AppColors.white.withValues(alpha: 0.70)
              : AppColors.neutral900.withValues(alpha: 0.54),
        ),
      ),
      title: Text(
        t.feed.createPost,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 18,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      centerTitle: true,
      actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
          child: HorusButton(
            text: t.extracted.post,
            onPressed: (isEmpty || _isLoading) ? null : _submitPost,
            isLoading: _isLoading,
            expandToFill: false,
          ),
        ),
      ],
    );
  }
}

// ─── Announcement Banner ──────────────────────────────────────────────────────
