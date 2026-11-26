import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/gen/app_localizations.dart';
import '../providers/app_providers.dart';
import 'member_avatar.dart';

class ProfileButton extends ConsumerWidget {
  const ProfileButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppL10n.of(context);
    final me = ref.watch(actorProvider);
    return Tooltip(
      message: t.settings,
      child: InkResponse(
        radius: 28,
        onTap: () => context.push('/settings'),
        child: MemberAvatar(uid: me.uid, name: me.name, size: 44),
      ),
    );
  }
}
