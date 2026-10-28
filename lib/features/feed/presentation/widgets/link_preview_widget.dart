import 'package:flutter/material.dart';
import 'package:any_link_preview/any_link_preview.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:url_launcher/url_launcher.dart';

class LinkPreviewWidget extends StatelessWidget {
  final String url;

  const LinkPreviewWidget({super.key, required this.url});

  Uri? get _safeUri {
    final uri = Uri.tryParse(url.trim());
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri;
  }

  Future<void> _launchUrl() async {
    final uri = _safeUri;
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_safeUri == null) return const SizedBox.shrink();
    return AnyLinkPreview(
      link: url,
      displayDirection: UIDirection.uiDirectionHorizontal,
      cache: const Duration(days: 7),
      backgroundColor: Theme.of(context).colorScheme.surface,
      errorWidget: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.link, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                url,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      boxShadow: const [],
      borderRadius: AppRadius.md,
      removeElevation: true,
      onTap: _launchUrl,
      bodyTextOverflow: TextOverflow.ellipsis,
      titleStyle: Theme.of(context).textTheme.titleSmall ?? const TextStyle(),
      bodyStyle: Theme.of(context).textTheme.bodySmall ?? const TextStyle(),
    );
  }
}
