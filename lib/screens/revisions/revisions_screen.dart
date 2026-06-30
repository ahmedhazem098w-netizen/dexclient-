import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../providers/task_provider.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/task/task_card.dart';

class RevisionsScreen extends ConsumerWidget {
  const RevisionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final revisionsAsync = ref.watch(clientRevisionsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('التعديلات المطلوبة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(clientRevisionsProvider),
          ),
        ],
      ),
      body: revisionsAsync.when(
        loading: () => ListView.builder(
          itemCount: 5,
          itemBuilder: (_, __) => const TaskCardShimmer(),
        ),
        error: (e, _) => AppErrorWidget(
          message: 'تعذر تحميل التعديلات',
          onRetry: () => ref.invalidate(clientRevisionsProvider),
        ),
        data: (revisions) {
          if (revisions.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.edit_off_outlined,
              title: 'لا توجد تعديلات',
              subtitle: 'ليس لديك أي مهام تحتاج تعديلات حالياً',
            );
          }

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        size: 16, color: AppColors.warning),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'هذه المهام أُرجعت إليك لمراجعة ملاحظات الفريق والرد عليها',
                        style: const TextStyle(
                            color: AppColors.warning, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primary,
                  backgroundColor: AppColors.card,
                  onRefresh: () async =>
                      ref.invalidate(clientRevisionsProvider),
                  child: ListView.builder(
                    itemCount: revisions.length,
                    padding: const EdgeInsets.only(top: 8, bottom: 16),
                    itemBuilder: (ctx, i) {
                      final task = revisions[i];
                      return TaskCard(
                        task: task,
                        onTap: () => context.go('/tasks/${task.id}'),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
