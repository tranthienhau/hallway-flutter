import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models.dart';
import '../state/providers.dart';
import '../theme/tokens.dart';
import '../ui/widgets.dart';

/// In-app view of the push notifications (push itself is simulated in this POC).
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(notificationsProvider);
    Widget row(AppNotification n) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            color: n.unread ? C.accentTint : C.surface,
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              if (n.avatar != null)
                Avatar(n.avatar!, size: 44)
              else
                CircleAvatar(radius: 22, backgroundColor: Colors.white, child: Icon(n.icon, color: C.accentFill)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(n.text, style: T.body.copyWith(fontWeight: n.unread ? FontWeight.w600 : FontWeight.w400)),
                  const SizedBox(height: 2),
                  Text(n.ago, style: T.caption.copyWith(color: C.ink3)),
                ]),
              ),
              if (n.unread) const CircleAvatar(radius: 5, backgroundColor: C.accentFill),
            ]),
          ),
        );
    return Scaffold(
      key: const Key('notifications'),
      body: SafeArea(
        child: Column(children: [
          BackBar(
            title: 'Notifications',
            trailing: TextButton(
              key: const Key('mark-read'),
              onPressed: ref.read(notificationsProvider.notifier).markAllRead,
              child: Text('Mark all read', style: T.label.copyWith(color: C.accentFill)),
            ),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), children: [
              Text('TODAY', style: T.caption.copyWith(color: C.ink3, letterSpacing: 1)),
              const SizedBox(height: 8),
              for (final n in list.where((n) => n.today)) row(n),
              const SizedBox(height: 12),
              Text('EARLIER', style: T.caption.copyWith(color: C.ink3, letterSpacing: 1)),
              const SizedBox(height: 8),
              for (final n in list.where((n) => !n.today)) row(n),
            ]),
          ),
        ]),
      ),
    );
  }
}
