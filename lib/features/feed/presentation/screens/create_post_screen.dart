import 'dart:io';

import 'package:horus/core/router/back_navigation.dart';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/feed/data/repositories/post_repository.dart';
import 'package:horus/features/feed/domain/models/post_model.dart';
import 'package:horus/features/feed/domain/post_link.dart';
import 'package:horus/features/institutional/institutional.dart';
import 'package:horus/features/feed/presentation/providers/feed_provider.dart';
import 'package:horus/features/feed/presentation/providers/post_mentions_provider.dart';
import 'package:horus/features/feed/presentation/widgets/link_preview_widget.dart';
import 'package:horus/features/shared/presentation/widgets/premium_success_overlay.dart';
import 'package:horus/shared/layout/horus_page_body.dart';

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

  String? _detectedLink;
  bool _announcementSelected = false;
  bool _showLinkField = false;
  bool get _isAnnouncement => _announcementSelected || _postAsCollege;
  bool _postAsCollege = false;
  bool _isLoading = false;
  bool _allowExit = false;
  int _submitGeneration = 0;
  final List<_SelectedPostMedia> _selectedMedia = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final canPostAnnouncement = ref
        .read(authControllerProvider)
        .hasPermission(RolePermission.createAnnouncements);
    _announcementSelected =
        widget.initialType == PostType.announcement && canPostAnnouncement;
    _showLinkField = widget.initialType == PostType.link;
    _contentController.addListener(() {
      setState(() {});
    });
    _linkController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _contentController.dispose();
    _linkController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _pickMedia(bool isVideo) async {
    if (_isLoading) return;
    final identity = ref.read(authControllerProvider);
    final generation = _submitGeneration;
    if (!_canContinuePost(identity, generation, false)) return;
    try {
      if (isVideo) {
        final XFile? video = await _picker.pickVideo(
          source: ImageSource.gallery,
          maxDuration: const Duration(minutes: 5),
        );
        if (!_canContinuePost(identity, generation, false)) return;
        if (video != null) {
          setState(
            () => _selectedMedia.add(_SelectedPostMedia(video, isVideo: true)),
          );
        }
      } else {
        final List<XFile> images = await _picker.pickMultiImage(limit: 10);
        if (!_canContinuePost(identity, generation, false)) return;
        if (images.isNotEmpty) {
          setState(
            () => _selectedMedia.addAll(
              images.map((x) => _SelectedPostMedia(x, isVideo: false)),
            ),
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

  bool _canContinuePost(
    AuthState identity,
    int generation,
    bool announcement,
  ) =>
      mounted &&
      generation == _submitGeneration &&
      identical(ref.read(authControllerProvider), identity) &&
      identity.isReady &&
      identity.hasPermission(RolePermission.createPost) &&
      (!announcement ||
          identity.hasPermission(RolePermission.createAnnouncements));

  Future<void> _submitPost() async {
    final content = _contentController.text.trim();
    if (!_hasDraft || _isLoading) {
      return;
    }
    final identity = ref.read(authControllerProvider);
    final generation = ++_submitGeneration;
    final asCollege = _postAsCollege;
    final announcement = _isAnnouncement;
    if (!mounted || !_canContinuePost(identity, generation, announcement)) {
      return;
    }
    final media = [..._selectedMedia];
    final manualLink = _linkController.text.trim();
    final rawLink = _showLinkField && manualLink.isNotEmpty
        ? manualLink
        : _detectedLink;
    final link = rawLink == null || rawLink.isEmpty
        ? null
        : normalizePostLink(rawLink);
    if (rawLink != null && rawLink.isNotEmpty && link == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.feed.invalidPostLink)));
      return;
    }
    final type = announcement
        ? PostType.announcement
        : media.any((item) => item.isVideo)
        ? PostType.video
        : media.isNotEmpty
        ? PostType.image
        : link != null
        ? PostType.link
        : PostType.text;
    final selectedCollege = _selectedCollegeId;
    final selectedDepartment = _selectedDepartmentId;
    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);
    var uploading = false;
    var postWriteAttempted = false;
    PostRepository? mediaRepository;
    final uploadedUrls = <String>[];
    try {
      final repository = ref.read(postRepositoryProvider);
      mediaRepository = repository;
      for (final file in media) {
        if (!mounted || !_canContinuePost(identity, generation, announcement)) {
          return;
        }
        uploading = true;
        final size = await file.file.length();
        if (!mounted || !_canContinuePost(identity, generation, announcement)) {
          return;
        }
        if (size > 15 * 1024 * 1024) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(t.feed.postMediaTooLarge)));
          return;
        }
        final bytes = await file.bytes;
        if (!mounted || !_canContinuePost(identity, generation, announcement)) {
          return;
        }
        final url = await repository.uploadMediaBytes(
          bytes,
          fileName: file.file.name,
          contentType: file.file.mimeType,
        );
        // Track the completed upload before checking cancellation or identity.
        uploadedUrls.add(url);
        uploading = false;
        if (!mounted || !_canContinuePost(identity, generation, announcement)) {
          return;
        }
      }
      var collegeId = selectedCollege;
      if (asCollege) {
        final college = await ref
            .read(institutionalRepositoryProvider)
            .getCollegeForDean(identity.user!.id);
        if (!mounted || !_canContinuePost(identity, generation, announcement)) {
          return;
        }
        if (college == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t.academic.error)),
          );
          return;
        }
        collegeId = college.id;
      }
      if (!mounted || !_canContinuePost(identity, generation, announcement)) {
        return;
      }
      // A lost response is not proof that the insert failed. Never delete
      // attachments after the write has started without server reconciliation.
      postWriteAttempted = true;
      final post = await repository.createPost(
        content: content,
        type: type,
        mediaUrls: uploadedUrls,
        linkUrl: link,
        collegeId: collegeId,
        departmentId: asCollege ? null : selectedDepartment,
      );
      if (!mounted || !_canContinuePost(identity, generation, announcement)) {
        return;
      }
      await ref.read(feedProvider.notifier).addPost(post);
      if (!mounted || !_canContinuePost(identity, generation, announcement)) {
        return;
      }
      PremiumSuccessOverlay.show(
        context,
        title: t.extracted.posted_successfully,
        message: t.extracted.your_post_is_now_live_on_the_feed,
      );
      setState(() => _allowExit = true);
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) context.backToHorus();
    } catch (_) {
      if (mounted && _canContinuePost(identity, generation, announcement)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              uploading ? t.feed.postUploadFailed : t.academic.error,
            ),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (!postWriteAttempted &&
          uploadedUrls.isNotEmpty &&
          mediaRepository != null) {
        try {
          await mediaRepository.deleteUploadedMedia(uploadedUrls);
        } catch (_) {
          // Keep the original publishing error visible if cleanup also fails.
        }
      }
      if (mounted && generation == _submitGeneration) {
        setState(() => _isLoading = false);
      }
    }
  }

  bool get _hasDraft =>
      _contentController.text.trim().isNotEmpty ||
      (_showLinkField && _linkController.text.trim().isNotEmpty) ||
      _selectedMedia.isNotEmpty;

  Future<void> _requestExit() async {
    if (_isLoading) return;
    if (_hasDraft) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(t.feed.discardPostTitle),
          content: Text(t.feed.discardPostMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.common.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.feed.discardPostAction),
            ),
          ],
        ),
      );
      if (discard != true || !mounted) return;
    }
    setState(() => _allowExit = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) context.backToHorus();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = ref.watch(authControllerProvider);
    final colleges =
        ref.watch(postMentionCollegesProvider).asData?.value ??
        const <CollegeModel>[];
    ref.listen(postMentionCollegesProvider, (_, next) {
      final available = next.asData?.value;
      if (available != null &&
          _selectedCollegeId != null &&
          !available.any((college) => college.id == _selectedCollegeId)) {
        setState(() {
          _selectedCollegeId = null;
          _selectedDepartmentId = null;
        });
      }
    });
    final collegeId = _selectedCollegeId;
    final departments = collegeId == null
        ? const <DepartmentModel>[]
        : ref.watch(postMentionDepartmentsProvider(collegeId)).asData?.value ??
              const <DepartmentModel>[];
    if (collegeId != null) {
      ref.listen(postMentionDepartmentsProvider(collegeId), (_, next) {
        if (next.hasError && authState.isReady) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(t.academic.error)));
        }
        final available = next.asData?.value;
        if (available != null &&
            _selectedDepartmentId != null &&
            !available.any(
              (department) => department.id == _selectedDepartmentId,
            )) {
          setState(() => _selectedDepartmentId = null);
        }
      });
    }
    ref.listen(authControllerProvider, (previous, next) {
      if (previous?.user?.id != next.user?.id) {
        _submitGeneration++;
        _contentController.clear();
        _linkController.clear();
        setState(() {
          _selectedMedia.clear();
          _selectedCollegeId = null;
          _selectedDepartmentId = null;
          _detectedLink = null;
          _postAsCollege = false;
          _announcementSelected = false;
          _showLinkField = false;
          _isLoading = false;
        });
      }
    });
    final canPostAsCollege = authState.hasPermission(
      RolePermission.createAnnouncements,
    );
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final isEmpty = !_hasDraft;

    return PopScope(
      canPop: _allowExit || (!_hasDraft && !_isLoading),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _requestExit();
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: _buildAppBar(isDark, isEmpty),
        body: Column(
          children: [
            if (_isLoading) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: LayoutBuilder(
                  builder: (context, constraints) => HorusPageBody(
                    maxWidth: constraints.maxWidth >= 1100
                        ? 960
                        : double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── Type selector banner ─────────────────────────────────
                        if (_isAnnouncement)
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
                                onToggleCollege: () {
                                  if (!_isLoading) {
                                    setState(
                                      () => _postAsCollege = !_postAsCollege,
                                    );
                                  }
                                },
                              ),

                              const SizedBox(height: AppSpacing.fieldSpacing),

                              // ── Mentions ────────────────────────────────────────
                              if (!_postAsCollege && colleges.isNotEmpty)
                                _MentionsRow(
                                  colleges: colleges,
                                  departments: departments,
                                  selectedCollegeId: _selectedCollegeId,
                                  selectedDepartmentId: _selectedDepartmentId,
                                  isDark: isDark,
                                  isArabic: isArabic,
                                  onCollegeChanged: (val) {
                                    if (val != null) {
                                      setState(() {
                                        _selectedCollegeId = val;
                                        _selectedDepartmentId = null;
                                      });
                                      ref.invalidate(
                                        postMentionDepartmentsProvider(val),
                                      );
                                    }
                                  },
                                  onDeptChanged: (val) => setState(
                                    () => _selectedDepartmentId = val,
                                  ),
                                ),

                              const SizedBox(height: 12),

                              // ── Content Field ───────────────────────────────────
                              _ContentField(
                                controller: _contentController,
                                focusNode: _focusNode,
                                isDark: isDark,
                                onChanged: (text) {
                                  final link = extractPostLink(text);
                                  if (_detectedLink != link) {
                                    setState(() => _detectedLink = link);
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
                              if (_showLinkField)
                                _LinkField(
                                  controller: _linkController,
                                  isDark: isDark,
                                ).animate().fadeIn().slideY(
                                  begin: 0.08,
                                  end: 0,
                                ),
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

                        _Toolbar(
                          isDark: isDark,
                          enabled: !_isLoading,
                          linkActive: _showLinkField,
                          announcementActive: _isAnnouncement,
                          selectedCount: _selectedMedia.length,
                          canPostAnnouncement: canPostAsCollege,
                          onPickImage: () => _pickMedia(false),
                          onPickVideo: () => _pickMedia(true),
                          onToggleLink: () => setState(
                            () => _showLinkField = !_showLinkField,
                          ),
                          onToggleAnnouncement: () => setState(() {
                            if (_isAnnouncement) {
                              _announcementSelected = false;
                              _postAsCollege = false;
                            } else {
                              _announcementSelected = true;
                            }
                          }),
                        ),
                        const SizedBox(height: AppSpacing.fieldSpacing),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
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
        onPressed: _requestExit,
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
          child: FilledButton(
            onPressed: (isEmpty || _isLoading) ? null : _submitPost,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.gold500,
              foregroundColor: AppColors.navy950,
              disabledBackgroundColor: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest,
              disabledForegroundColor: Theme.of(
                context,
              ).colorScheme.onSurfaceVariant,
              minimumSize: const Size(48, 44),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(t.extracted.post),
          ),
        ),
      ],
    );
  }
}

// ─── Announcement Banner ──────────────────────────────────────────────────────

class _SelectedPostMedia {
  _SelectedPostMedia(this.file, {required this.isVideo});

  final XFile file;
  final bool isVideo;
  late final Future<Uint8List> bytes = _readBytes();

  Future<Uint8List> _readBytes() async {
    if (await file.length() > 15 * 1024 * 1024) {
      throw StateError('Post media exceeds the storage size limit.');
    }
    return file.readAsBytes();
  }
}
