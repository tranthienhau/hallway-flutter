import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models.dart';
import '../state/providers.dart';
import '../theme/tokens.dart';
import '../ui/widgets.dart';

/// Clubs and circles (small private groups like a class or a running crew).
class ClubsScreen extends ConsumerWidget {
  const ClubsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final clubs = ref.watch(clubsProvider);
    final circles = clubs.where((c) => c.isCircle).toList();
    final featured = clubs.firstWhere((c) => c.id == 'debate');
    final rest = clubs.where((c) => !c.isCircle && c.id != 'debate').toList();
    return ListView(key: const Key('clubs-list'), padding: const EdgeInsets.only(bottom: 24), children: [
      TabHeader(s.t('clubs')),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(R.input), border: Border.all(color: C.borderStrong)),
          child: Row(children: [
            const Icon(Icons.search_rounded, color: C.ink2),
            const SizedBox(width: 10),
            Text('Search clubs and circles', style: T.body.copyWith(color: C.ink3)),
          ]),
        ),
      ),
      const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: SectionTitle('My circles')),
      SizedBox(
        height: 118,
        child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
          for (final c in circles)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: SizedBox(
                width: 170,
                child: AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      CircleAvatar(radius: 16, backgroundColor: C.accentTint, child: Icon(c.id == 'cs3' ? Icons.school_outlined : Icons.directions_run_rounded, size: 18, color: C.accentFill)),
                      const Spacer(),
                      if (c.newCount > 0) StatusChip('${c.newCount} new', fg: C.accentFill, bg: C.accentTint),
                    ]),
                    const Spacer(),
                    Text(c.name, style: T.label.copyWith(fontSize: 16)),
                    Text('${c.members} members', style: T.caption),
                  ]),
                ),
              ),
            ),
        ]),
      ),
      const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: SectionTitle('Featured club')),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: AppCard(
          padding: EdgeInsets.zero,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Image.asset(featured.image, height: 160, width: double.infinity, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const StatusChip('Event Thursday', fg: Color(0xFFB8135F), bg: Color(0xFFFFE6F1), icon: Icons.event_outlined),
                const SizedBox(height: 8),
                Text(featured.name.toUpperCase(), style: T.display.copyWith(fontSize: 24)),
                Text('${featured.members} members. ${featured.blurb}', style: T.caption),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: PrimaryButton('Open chat', key: const Key('open-chat'), icon: Icons.forum_outlined, height: 46, onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => GroupChatScreen(clubId: featured.id)));
                  }),
                ),
              ]),
            ),
          ]),
        ),
      ),
      const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: SectionTitle('Campus clubs')),
      for (final c in rest)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: AppCard(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Avatar(c.image, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(c.name, style: T.label.copyWith(fontSize: 16)),
                  Text('${c.members} members, ${c.blurb}', style: T.caption),
                ]),
              ),
              c.joined
                  ? SizedBox(width: 96, child: PrimaryButton('Joined', key: Key('club-${c.id}'), height: 38, onTap: () => ref.read(clubsProvider.notifier).toggleJoin(c.id)))
                  : SecondaryButton('Join', key: Key('club-${c.id}'), height: 38, onTap: () => ref.read(clubsProvider.notifier).toggleJoin(c.id)),
            ]),
          ),
        ),
    ]);
  }
}

class GroupChatScreen extends ConsumerStatefulWidget {
  const GroupChatScreen({super.key, required this.clubId});
  final String clubId;
  @override
  ConsumerState<GroupChatScreen> createState() => _ChatState();
}

class _ChatState extends ConsumerState<GroupChatScreen> {
  final ctl = TextEditingController(text: 'See you all in 210!');

  @override
  Widget build(BuildContext context) {
    final club = ref.watch(clubsProvider).firstWhere((c) => c.id == widget.clubId);
    return Scaffold(
      key: const Key('group-chat'),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
            child: Row(children: [
              IconButton(key: const Key('back'), onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded)),
              Avatar(club.image, size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(club.name.toUpperCase(), style: T.title.copyWith(fontFamily: 'Oswald')),
                  Text('${club.members} members, ${club.online} online', style: T.caption),
                ]),
              ),
            ]),
          ),
          if (club.pinned != null)
            Container(
              width: double.infinity,
              color: C.accentTint,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(children: [
                const Icon(Icons.push_pin_outlined, size: 18, color: C.accentFill),
                const SizedBox(width: 8),
                Expanded(child: Text(club.pinned!, style: T.label.copyWith(color: C.accentFill))),
              ]),
            ),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(20), children: [
              for (final m in club.messages) _Bubble(m: m),
            ]),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: C.border))),
            child: Row(children: [
              const Icon(Icons.photo_camera_outlined, color: C.ink2),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: ctl,
                  style: T.body,
                  decoration: InputDecoration(
                    hintText: 'Message',
                    isDense: true,
                    filled: true,
                    fillColor: C.bg,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: const BorderSide(color: C.border)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                key: const Key('send'),
                style: IconButton.styleFrom(backgroundColor: C.accentFill),
                onPressed: () {
                  if (ctl.text.trim().isEmpty) return;
                  ref.read(clubsProvider.notifier).send(club.id, ctl.text.trim());
                  ctl.clear();
                },
                icon: const Icon(Icons.send_rounded, color: Colors.white),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.m});
  final ChatMessage m;

  @override
  Widget build(BuildContext context) {
    final mine = m.from == null;
    final body = m.poll != null
        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('GROUP POLL', style: T.caption.copyWith(color: C.accentFill, letterSpacing: 0.8)),
            Text(m.poll!.question, style: T.label.copyWith(fontSize: 16)),
            const SizedBox(height: 8),
            for (final o in m.poll!.options)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                height: 36,
                width: 220,
                decoration: BoxDecoration(color: C.surfaceAlt, borderRadius: BorderRadius.circular(10)),
                child: Stack(children: [
                  FractionallySizedBox(
                    widthFactor: o.votes / m.poll!.total,
                    child: Container(decoration: BoxDecoration(color: C.accentTint, borderRadius: BorderRadius.circular(10))),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(children: [Expanded(child: Text(o.label, style: T.label)), Text('${o.votes}', style: T.label)]),
                  ),
                ]),
              ),
          ])
        : Text(m.text, style: T.body.copyWith(color: mine ? Colors.white : C.ink));
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!mine) ...[Avatar(m.from!.avatar, size: 32), const SizedBox(width: 8)],
          Flexible(
            child: Column(crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
              if (!mine) Text(m.from!.name, style: T.caption.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: mine ? C.accentFill : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: mine ? null : C.cardShadow,
                ),
                child: body,
              ),
              const SizedBox(height: 2),
              Text(m.time, style: T.caption.copyWith(fontSize: 12, color: C.ink3)),
            ]),
          ),
        ],
      ),
    );
  }
}
