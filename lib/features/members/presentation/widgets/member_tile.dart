import 'package:flutter/material.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../groups/domain/entities/membership.dart';
import '../../domain/entities/member.dart';

class MemberTile extends StatelessWidget {
  const MemberTile({super.key, required this.member});

  final Member member;

  @override
  Widget build(BuildContext context) {
    final initials = member.name.isNotEmpty ? member.name[0].toUpperCase() : '?';
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(initials)),
        title: Text(member.name),
        subtitle: Text(member.email),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (member.role == MemberRole.admin)
              Chip(
                label: const Text(AppStrings.admin),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
              ),
            if (member.handicap != null)
              Text('${AppStrings.handicap}: ${member.handicap!.toStringAsFixed(1)}',
                  style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
