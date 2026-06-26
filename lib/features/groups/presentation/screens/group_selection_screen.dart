import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../shared/widgets/empty_view.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../domain/entities/group.dart';
import '../providers/group_providers.dart';

class GroupSelectionScreen extends ConsumerWidget {
  const GroupSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(userGroupsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.selectGroup)),
      body: groupsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (groups) {
          if (groups.isEmpty) {
            return const EmptyView(
                message: AppStrings.noGroups, icon: Icons.group_off_outlined);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: groups.length,
            itemBuilder: (_, i) => _GroupTile(group: groups[i]),
          );
        },
      ),
    );
  }
}

class _GroupTile extends ConsumerWidget {
  const _GroupTile({required this.group});
  final Group group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countAsync = ref.watch(groupMemberCountProvider(group.id));
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.flag_outlined)),
        title: Text(group.name),
        subtitle: Text(countAsync.maybeWhen(
          data: (n) => AppStrings.memberCount(n),
          orElse: () => '…',
        )),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          await ref.read(selectedGroupOverrideProvider.notifier).select(group.id);
          if (context.mounted) context.go(AppRoutes.dashboard);
        },
      ),
    );
  }
}
