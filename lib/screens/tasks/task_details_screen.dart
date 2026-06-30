import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/app_colors.dart';
import '../../models/attachment_model.dart';
import '../../models/task_model.dart';
import '../../providers/task_provider.dart';
import '../../utils/app_date_formatter.dart';
import '../../utils/link_actions.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/media_viewer.dart' as media_viewer;
import '../../widgets/task/task_status_badge.dart';
import '../../widgets/task/task_type_badge.dart';
import 'task_review_bottom_sheet.dart';

final RegExp _deliveryLinkRegex = RegExp(r'((?:https?:\/\/|www\.)[^\s]+)');

class TaskDetailsScreen extends ConsumerWidget {
  final String taskId;

  const TaskDetailsScreen({super.key, required this.taskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskAsync = ref.watch(taskDetailsProvider(taskId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('تفاصيل المهمة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(taskDetailsProvider(taskId)),
          ),
        ],
      ),
      body: taskAsync.when(
        loading: () => const LoadingWidget(message: 'جاري التحميل...'),
        error: (e, _) => AppErrorWidget(
          message: 'تعذر تحميل المهمة',
          onRetry: () => ref.invalidate(taskDetailsProvider(taskId)),
        ),
        data: (task) {
          if (task == null) {
            return const EmptyStateWidget(
              icon: Icons.task_outlined,
              title: 'المهمة غير موجودة',
            );
          }
          return Stack(
            children: [
              _TaskDetailsBody(task: task),
              if (task.canReview)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _ReviewActions(task: task),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TaskDetailsBody extends StatelessWidget {
  final TaskModel task;

  const _TaskDetailsBody({required this.task});

  @override
  Widget build(BuildContext context) {
    final images = task.attachments.where((a) => a.isImage).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header badges ─────────────────────────────
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              TaskStatusBadge(status: task.status, fontSize: 12),
              if (task.taskType != null)
                TaskTypeBadge(type: task.taskType!, fontSize: 12),
              PriorityBadge(priority: task.priority, fontSize: 12),
            ],
          ),
          const SizedBox(height: 12),

          // ── Title ─────────────────────────────────────
          Text(
            task.title,
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),

          // ── Description ───────────────────────────────
          if (task.description != null && task.description!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              task.description!,
              style: const TextStyle(
                color: AppColors.foregroundMuted,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],

          const SizedBox(height: 16),
          const Divider(color: AppColors.border),

          // ── Meta info ─────────────────────────────────
          _MetaRow(
            icon: Icons.folder_outlined,
            label: 'المشروع',
            value: task.projectName ?? '—',
          ),
          if (task.deadline != null)
            _MetaRow(
              icon: Icons.calendar_today_rounded,
              label: 'الموعد النهائي',
              value: AppDateFormatter.formatIso(task.deadline),
              valueColor:
                  task.isOverdue ? AppColors.error : AppColors.foregroundMuted,
            ),
          if (task.creatorName != null)
            _MetaRow(
              icon: Icons.person_outline_rounded,
              label: 'المُنشئ',
              value: task.creatorName!,
              avatarUrl: task.creatorAvatarUrl,
            ),
          if (task.assignedUserName != null)
            _MetaRow(
              icon: Icons.assignment_ind_outlined,
              label: 'المُكلَّف',
              value: task.assignedUserName!,
              avatarUrl: task.assignedUserAvatarUrl,
            ),

          // ── Submission note ───────────────────────────
          if (task.submissionNote != null &&
              task.submissionNote!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _InfoBox(
              color: AppColors.primary,
              icon: Icons.send_rounded,
              title: 'نص التسليم',
              content: task.submissionNote!,
              enableLinks: true,
            ),
          ],

          // ── Revision notes (if any) ───────────────────
          if (task.revisionNotes != null && task.revisionNotes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _InfoBox(
              color: AppColors.warning,
              icon: Icons.edit_note_rounded,
              title: 'ملاحظات التعديل',
              content: task.revisionNotes!,
            ),
          ],

          // ── Previous client feedback (if any) ─────────
          if (task.clientFeedback != null &&
              task.clientFeedback!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _InfoBox(
              color: AppColors.success,
              icon: Icons.comment_outlined,
              title: 'ملاحظاتك السابقة',
              content: task.clientFeedback!,
            ),
          ],

          // ── Attachments ───────────────────────────────
          if (task.attachments.isNotEmpty) ...[
            const SizedBox(height: 20),
            _SectionHeader(
              icon: Icons.attach_file_rounded,
              title: 'المرفقات (${task.attachments.length})',
            ),
            const SizedBox(height: 8),
            ...task.attachments.map(
              (a) => _AttachmentTile(
                attachment: a,
                onTap: () => _openAttachment(context, a, images),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openAttachment(
      BuildContext context, AttachmentModel att, List<AttachmentModel> images) {
    if (att.isImage) {
      final idx = images.indexOf(att);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => _ImageGallery(images: images, initialIndex: idx),
        ),
      );
    } else if (att.isVideo) {
      media_viewer.openVideoPlayer(context, videoUrl: att.fileUrl);
    } else {
      launchUrl(Uri.parse(att.fileUrl), mode: LaunchMode.externalApplication);
    }
  }
}

// ── Action buttons (review) ───────────────────────────────
class _ReviewActions extends ConsumerWidget {
  final TaskModel task;

  const _ReviewActions({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!task.canReview) return const SizedBox.shrink();
    return Container(
      color: AppColors.background,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => TaskReviewBottomSheet(
                      task: task,
                      initialShowRevision: true,
                    ),
                  ),
                  icon: const Icon(Icons.redo_rounded, size: 18),
                  label: const Text('طلب تعديل'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => TaskReviewBottomSheet(task: task),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('موافقة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Helpers ────────────────────────────────────────────────
class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final String? avatarUrl;

  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.mutedForeground),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style:
                const TextStyle(color: AppColors.mutedForeground, fontSize: 13),
          ),
          if (avatarUrl != null) ...[
            CircleAvatar(
              radius: 10,
              backgroundImage: CachedNetworkImageProvider(avatarUrl!),
            ),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? AppColors.foreground,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title;
  final String content;
  final bool enableLinks;

  const _InfoBox({
    required this.color,
    required this.icon,
    required this.title,
    required this.content,
    this.enableLinks = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                    color: color, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 6),
          enableLinks
              ? Text.rich(
                  TextSpan(
                    children: _buildLinkifiedSpans(context, content),
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                )
              : Text(
                  content,
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
        ],
      ),
    );
  }

  List<InlineSpan> _buildLinkifiedSpans(BuildContext context, String text) {
    final matches = _deliveryLinkRegex.allMatches(text).toList();
    if (matches.isEmpty) {
      return [const TextSpan(text: ''), TextSpan(text: text)];
    }

    final spans = <InlineSpan>[];
    var lastMatchEnd = 0;

    for (final match in matches) {
      if (match.start > lastMatchEnd) {
        spans.add(TextSpan(text: text.substring(lastMatchEnd, match.start)));
      }

      final rawUrl = match.group(0)!;
      final launchUrlValue = normalizeExternalUrl(rawUrl);

      spans.add(
        TextSpan(
          text: rawUrl,
          style: const TextStyle(
            color: AppColors.primary,
            decoration: TextDecoration.underline,
            decorationColor: AppColors.primary,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () => _launchInlineUrl(context, launchUrlValue),
        ),
      );

      lastMatchEnd = match.end;
    }

    if (lastMatchEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastMatchEnd)));
    }

    return spans;
  }
}

Future<void> _launchInlineUrl(BuildContext context, String rawUrl) async {
  await showLinkActions(context, rawUrl);
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.foreground,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

Future<void> _downloadAndOpen(
    BuildContext context, AttachmentModel attachment) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final dir = await getTemporaryDirectory();
    final name = attachment.fileName?.isNotEmpty == true
        ? attachment.fileName!
        : 'file_${attachment.id}';
    final path = '${dir.path}${Platform.pathSeparator}$name';

    await Dio().download(attachment.fileUrl, path);

    final result = await OpenFilex.open(path);
    if (result.type != ResultType.done && context.mounted) {
      messenger.showSnackBar(
        SnackBar(content: Text('تعذر فتح الملف: ${result.message}')),
      );
    }
  } catch (_) {
    if (context.mounted) {
      messenger.showSnackBar(
        const SnackBar(content: Text('فشل التحميل، تحقق من الاتصال')),
      );
    }
  }
}

class _AttachmentTile extends StatefulWidget {
  final AttachmentModel attachment;
  final VoidCallback onTap;

  const _AttachmentTile({required this.attachment, required this.onTap});

  @override
  State<_AttachmentTile> createState() => _AttachmentTileState();
}

class _AttachmentTileState extends State<_AttachmentTile> {
  bool _downloading = false;

  @override
  Widget build(BuildContext context) {
    final icon = widget.attachment.isImage
        ? Icons.image_outlined
        : widget.attachment.isVideo
            ? Icons.videocam_outlined
            : widget.attachment.isPdf
                ? Icons.picture_as_pdf_outlined
                : Icons.insert_drive_file_outlined;

    final color = widget.attachment.isImage
        ? AppColors.cyan
        : widget.attachment.isVideo
            ? AppColors.nebulaPurple
            : widget.attachment.isPdf
                ? AppColors.error
                : AppColors.mutedForeground;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.spaceMid,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            _AttachmentPreview(
              attachment: widget.attachment,
              icon: icon,
              color: color,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.attachment.fileName ?? 'مرفق',
                    style: const TextStyle(
                        color: AppColors.foreground, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (widget.attachment.fileSize != null)
                    Text(
                      _formatSize(widget.attachment.fileSize!),
                      style: const TextStyle(
                          color: AppColors.mutedForeground, fontSize: 11),
                    ),
                ],
              ),
            ),
            if (widget.attachment.isFinal)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'نهائي',
                  style: TextStyle(
                      color: AppColors.success,
                      fontSize: 10,
                      fontWeight: FontWeight.w600),
                ),
              ),
            const SizedBox(width: 4),
            _downloading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : IconButton(
                    icon: const Icon(Icons.download_rounded,
                        size: 20, color: AppColors.primary),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'تحميل',
                    onPressed: () async {
                      setState(() => _downloading = true);
                      await _downloadAndOpen(context, widget.attachment);
                      if (mounted) setState(() => _downloading = false);
                    },
                  ),
          ],
        ),
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class _AttachmentPreview extends StatelessWidget {
  final AttachmentModel attachment;
  final IconData icon;
  final Color color;

  const _AttachmentPreview({
    required this.attachment,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (attachment.isImage && attachment.fileUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: attachment.fileUrl,
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          placeholder: (_, __) => _IconPreview(icon: icon, color: color),
          errorWidget: (_, __, ___) => _IconPreview(icon: icon, color: color),
        ),
      );
    }

    if (attachment.isVideo) {
      return Stack(
        alignment: Alignment.center,
        children: [
          _IconPreview(icon: Icons.videocam_rounded, color: color),
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ],
      );
    }

    return _IconPreview(icon: icon, color: color);
  }
}

class _IconPreview extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _IconPreview({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

// ── Image gallery fullscreen viewer ──────────────────────
class _ImageGallery extends StatefulWidget {
  final List<AttachmentModel> images;
  final int initialIndex;

  const _ImageGallery({required this.images, required this.initialIndex});

  @override
  State<_ImageGallery> createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<_ImageGallery> {
  late int _currentIndex;
  bool _downloading = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          '${_currentIndex + 1} / ${widget.images.length}',
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          _downloading
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.download_rounded),
                  tooltip: 'تحميل',
                  onPressed: () async {
                    setState(() => _downloading = true);
                    await _downloadAndOpen(
                        context, widget.images[_currentIndex]);
                    if (mounted) setState(() => _downloading = false);
                  },
                ),
        ],
      ),
      body: PhotoViewGallery.builder(
        itemCount: widget.images.length,
        pageController: PageController(initialPage: widget.initialIndex),
        onPageChanged: (i) => setState(() => _currentIndex = i),
        builder: (ctx, i) {
          final img = widget.images[i];
          return PhotoViewGalleryPageOptions(
            imageProvider: CachedNetworkImageProvider(img.fileUrl),
            minScale: PhotoViewComputedScale.contained,
            maxScale: PhotoViewComputedScale.covered * 3,
          );
        },
        scrollPhysics: const BouncingScrollPhysics(),
        backgroundDecoration: const BoxDecoration(color: Colors.black),
      ),
    );
  }
}
