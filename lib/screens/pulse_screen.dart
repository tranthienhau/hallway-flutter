import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models.dart';
import '../state/providers.dart';
import '../theme/tokens.dart';
import '../ui/widgets.dart';

/// Pulse: the live campus feed with a poll, posts and the "Same" button.
class PulseScreen extends ConsumerWidget {
  const PulseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final feed = ref.watch(feedProvider);
    return Stack(children: [
      ListView(key: const Key('pulse-list'), padding: const EdgeInsets.only(bottom: 96), children: [
        TabHeader(s.t('pulse')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: StatusChip(s.t('liveOnCampus'), fg: C.accentFill, bg: C.accentTint, icon: Icons.circle),
          ),
        ),
        const SizedBox(height: 16),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: _PollCard(poll: feed.poll, ar: s.ar)),
        for (final p in feed.visible)
          Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 0), child: PostCard(post: p)),
      ]),
      PositionedDirectional(
        end: 20,
        bottom: 20,
        child: FloatingActionButton(
          key: const Key('compose'),
          heroTag: 'fab-pulse',
          backgroundColor: C.accentFill,
          shape: const CircleBorder(),
          onPressed: () => _compose(context, ref),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
        ),
      ),
    ]);
  }

  void _compose(BuildContext context, WidgetRef ref) {
    final ctl = TextEditingController(text: 'Study group for the Algorithms midterm? Library floor 3 at 7');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(c).bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(ref.read(stringsProvider).t('newPost'), style: T.title),
          const SizedBox(height: 12),
          TextField(controller: ctl, maxLines: 3, style: T.body, decoration: const InputDecoration(border: OutlineInputBorder())),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton('Post to Pulse', key: const Key('post-submit'), onTap: () {
              ref.read(feedProvider.notifier).post(ctl.text);
              Navigator.pop(c);
            }),
          ),
        ]),
      ),
    );
  }
}

class _PollCard extends ConsumerWidget {
  const _PollCard({required this.poll, required this.ar});
  final Poll poll;
  final bool ar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = poll.total;
    return Container(
      key: const Key('poll'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(gradient: C.gradient, borderRadius: BorderRadius.circular(R.card), boxShadow: C.cardShadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.poll_outlined, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(ar ? 'استطلاع مباشر' : 'LIVE POLL', style: T.caption.copyWith(color: Colors.white, letterSpacing: 0.8)),
        ]),
        const SizedBox(height: 8),
        Text(ar ? poll.questionAr ?? poll.question : poll.question, style: T.title.copyWith(color: Colors.white)),
        const SizedBox(height: 14),
        for (var i = 0; i < poll.options.length; i++) ...[
          _OptionRow(
            key: Key('poll-opt-$i'),
            label: ar ? poll.options[i].labelAr ?? poll.options[i].label : poll.options[i].label,
            pct: poll.options[i].votes / total,
            mine: poll.myVote == i,
            onTap: () => ref.read(feedProvider.notifier).vote(i),
          ),
          const SizedBox(height: 8),
        ],
        Row(children: [
          const Icon(Icons.groups_2_outlined, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(ar ? '${_arDigits(total)} صوتا، باقي ١٨ دقيقة' : '$total votes, 18 min left', style: T.caption.copyWith(color: Colors.white)),
        ]),
      ]),
    );
  }
}

String _arDigits(int n) => n.toString().split('').map((d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join();

class _OptionRow extends StatelessWidget {
  const _OptionRow({super.key, required this.label, required this.pct, required this.mine, required this.onTap});
  final String label;
  final double pct;
  final bool mine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 44,
          decoration: BoxDecoration(color: const Color(0x33000000), borderRadius: BorderRadius.circular(12),
              border: mine ? Border.all(color: Colors.white, width: 1.5) : null),
          child: Stack(children: [
            FractionallySizedBox(
              widthFactor: pct,
              child: Container(decoration: BoxDecoration(color: const Color(0x40FFFFFF), borderRadius: BorderRadius.circular(12))),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(children: [
                if (mine) ...[const Icon(Icons.check_circle_rounded, size: 18, color: Colors.white), const SizedBox(width: 6)],
                Expanded(child: Text(label, style: T.label.copyWith(color: Colors.white, fontSize: 16))),
                Text('${(pct * 100).round()}%', style: T.label.copyWith(color: Colors.white, fontSize: 16)),
              ]),
            ),
          ]),
        ),
      );
}

class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post});
  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final ar = s.ar;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Avatar(post.author.avatar, size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ar ? post.author.nameAr ?? post.author.name : post.author.name, style: T.label.copyWith(fontSize: 16)),
              Text('${post.author.major.split(',').first}, ${post.ago}', style: T.caption.copyWith(color: C.ink3)),
            ]),
          ),
          IconButton(
            key: Key('more-${post.id}'),
            onPressed: () => showReportSheet(context, ref, post),
            icon: const Icon(Icons.more_horiz_rounded, color: C.ink2),
          ),
        ]),
        const SizedBox(height: 10),
        Text(ar ? post.textAr ?? post.text : post.text, style: T.body),
        if (post.image != null) ...[const SizedBox(height: 12), Photo(post.image!, height: 180, width: double.infinity, radius: 14)],
        const SizedBox(height: 12),
        Row(children: [
          SameButton(key: Key('same-${post.id}'), count: post.same, on: post.saidSame, label: s.t('same'),
              onTap: () => ref.read(feedProvider.notifier).toggleSame(post.id)),
          const SizedBox(width: 14),
          const Icon(Icons.chat_bubble_outline_rounded, size: 20, color: C.ink2),
          const SizedBox(width: 4),
          Text('${post.comments}', style: T.label.copyWith(color: C.ink2)),
        ]),
      ]),
    );
  }
}

/// Report a post, optionally block the author. Anonymous, reviewed within 24 hours.
void showReportSheet(BuildContext context, WidgetRef ref, Post post) {
  const reasons = ['Harassment or bullying', 'Spam', 'Hate speech', 'Personal information shared', 'Something else'];
  var reason = 1;
  var block = true;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    barrierColor: const Color(0x8C0C1C1F),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (c) => StatefulBuilder(
      builder: (c, set) => SafeArea(
        child: SingleChildScrollView(
          key: const Key('report-sheet'),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: C.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 14),
            Text('REPORT POST', style: T.display.copyWith(fontSize: 24)),
            const SizedBox(height: 4),
            Text('Your report is anonymous. Our team reviews it within 24 hours.', style: T.caption.copyWith(fontSize: 14)),
            const SizedBox(height: 12),
            for (var i = 0; i < reasons.length; i++)
              InkWell(
                key: Key('reason-$i'),
                onTap: () => set(() => reason = i),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(color: reason == i ? C.accentTint : null, borderRadius: BorderRadius.circular(12)),
                  child: Row(children: [
                    Expanded(child: Text(reasons[i], style: T.body)),
                    Icon(reason == i ? Icons.radio_button_checked : Icons.radio_button_off, color: reason == i ? C.accentFill : C.borderStrong),
                  ]),
                ),
              ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              decoration: BoxDecoration(color: C.surfaceAlt, borderRadius: BorderRadius.circular(16)),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Also block ${post.author.first} ${post.author.name.split(' ').last[0]}.', style: T.label.copyWith(fontSize: 16)),
                    Text('They will not see your posts or plans', style: T.caption),
                  ]),
                ),
                Switch(key: const Key('block-toggle'), value: block, activeTrackColor: C.accentFill, onChanged: (v) => set(() => block = v)),
              ]),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton('Send report', key: const Key('send-report'), danger: true, onTap: () {
                ref.read(feedProvider.notifier).report(post.id, block: block);
                Navigator.pop(c);
                toast(context, block ? 'Reported. ${post.author.first} is blocked.' : 'Thanks, we will review it.');
              }),
            ),
            Center(child: TextButton(onPressed: () => Navigator.pop(c), child: Text('Cancel', style: T.label.copyWith(color: C.ink2)))),
          ]),
        ),
      ),
    ),
  );
}
