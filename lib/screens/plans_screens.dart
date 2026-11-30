import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../data/mock.dart';
import '../domain/models.dart';
import '../state/providers.dart';
import '../theme/tokens.dart';
import '../ui/widgets.dart';

String catLabel(PlanCategory c) => switch (c) {
      PlanCategory.study => 'Study',
      PlanCategory.food => 'Food',
      PlanCategory.sports => 'Sports',
      PlanCategory.games => 'Games',
      PlanCategory.walk => 'Walk',
    };

/// Plans tab: Hangouts (small plans anyone can create and join) and Events.
class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});
  @override
  ConsumerState<PlansScreen> createState() => _PlansState();
}

class _PlansState extends ConsumerState<PlansScreen> {
  bool events = false;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final f = ref.watch(planFilterProvider);
    final plans = ref.watch(visiblePlansProvider);
    final fn = ref.read(planFilterProvider.notifier);
    return Stack(children: [
      ListView(key: const Key('plans-list'), padding: const EdgeInsets.only(bottom: 96), children: [
        TabHeader(s.t('plans')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: C.surfaceAlt, borderRadius: BorderRadius.circular(999)),
            child: Row(children: [
              for (final e in [false, true])
                Expanded(
                  child: GestureDetector(
                    key: Key(e ? 'seg-events' : 'seg-hangouts'),
                    onTap: () => setState(() => events = e),
                    child: Container(
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: events == e ? C.accentFill : null, borderRadius: BorderRadius.circular(999)),
                      child: Text(s.t(e ? 'events' : 'hangouts'),
                          style: T.label.copyWith(fontSize: 16, color: events == e ? Colors.white : C.ink2)),
                    ),
                  ),
                ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        if (!events) ...[
          SizedBox(
            height: 34,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
              AppChip(s.t('today'), key: const Key('f-today'), selected: f.when == PlanWhen.today, onTap: () => fn.when(PlanWhen.today)),
              const SizedBox(width: 8),
              AppChip(s.t('thisWeek'), key: const Key('f-week'), selected: f.when == PlanWhen.week, onTap: () => fn.when(PlanWhen.week)),
              for (final c in PlanCategory.values) ...[
                const SizedBox(width: 8),
                AppChip(catLabel(c), key: Key('f-${c.name}'), selected: f.category == c, onTap: () => fn.category(c)),
              ],
            ]),
          ),
          const SizedBox(height: 16),
          if (plans.isEmpty)
            _EmptyPlans(onCreate: () => _openCreate(context))
          else ...[
            Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: _FeaturedPlan(plan: plans.first)),
            if (plans.length > 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SectionTitle('Happening ${f.when == PlanWhen.today ? 'today' : 'this week'}'),
              ),
            for (final p in plans.skip(1))
              Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 10), child: _PlanRow(plan: p)),
          ],
        ] else
          for (final e in ref.watch(eventsProvider))
            Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 12), child: _EventCard(event: e)),
      ]),
      if (!events)
        PositionedDirectional(
          end: 20,
          bottom: 20,
          child: FloatingActionButton(
            key: const Key('new-plan'),
            heroTag: 'fab-plans',
            backgroundColor: C.accentFill,
            shape: const CircleBorder(),
            onPressed: () => _openCreate(context),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
          ),
        ),
    ]);
  }

  void _openCreate(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const CreateHangoutScreen()));
}

class _EmptyPlans extends ConsumerWidget {
  const _EmptyPlans({required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Padding(
      key: const Key('plans-empty'),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(children: [
        const Photo('assets/images/empty-bench.jpg', height: 220, width: double.infinity, radius: R.card),
        const SizedBox(height: 20),
        Text(s.t('noPlans'), style: T.title),
        const SizedBox(height: 6),
        Text(s.t('noPlansSub'), style: T.body.copyWith(color: C.ink2)),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, child: PrimaryButton(s.t('createHangout'), icon: Icons.add_rounded, onTap: onCreate)),
      ]),
    );
  }
}

void openPlan(BuildContext context, Plan p) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => HangoutDetailScreen(planId: p.id)));

class _FeaturedPlan extends ConsumerWidget {
  const _FeaturedPlan({required this.plan});
  final Plan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return AppCard(
      key: Key('plan-${plan.id}'),
      padding: EdgeInsets.zero,
      onTap: () => openPlan(context, plan),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Stack(children: [
          Image.asset(plan.cover, height: 170, width: double.infinity, fit: BoxFit.cover),
          PositionedDirectional(
            start: 12,
            top: 12,
            child: StatusChip(catLabel(plan.category).toUpperCase(), fg: Colors.white, bg: const Color(0xB30C1C1F)),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(plan.title, style: T.title),
            const SizedBox(height: 4),
            Text('${plan.place}, ${plan.time}', style: T.caption),
            const SizedBox(height: 12),
            Row(children: [
              SizedBox(
                width: 28.0 + 20 * 2,
                height: 28,
                child: Stack(children: [
                  for (var i = 0; i < 3 && i < plan.going.length; i++)
                    PositionedDirectional(start: i * 20.0, child: Avatar(plan.going[i].avatar, size: 28, ring: true)),
                ]),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text('${plan.left} ${s.t('spotsLeft')}', style: T.label.copyWith(color: C.spotsLeft)),
              ),
              SizedBox(
                width: 96,
                child: PrimaryButton(plan.joined ? s.t('joined') : s.t('join'), key: Key('join-${plan.id}'), height: 40,
                    onTap: () => ref.read(plansProvider.notifier).toggleJoin(plan.id)),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({required this.plan});
  final Plan plan;

  @override
  Widget build(BuildContext context) => AppCard(
        key: Key('plan-${plan.id}'),
        padding: const EdgeInsets.all(12),
        onTap: () => openPlan(context, plan),
        child: Row(children: [
          Photo(plan.cover, width: 72, height: 72, radius: 12),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(plan.title, style: T.label.copyWith(fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text('${plan.place}, ${plan.time}', style: T.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 6),
              StatusChip(plan.joined ? 'You are going' : '${plan.going.length} of ${plan.spots} going', fg: C.infoFg, bg: C.infoTint),
            ]),
          ),
          const Icon(Icons.chevron_right_rounded, color: C.ink3),
        ]),
      );
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});
  final CampusEvent event;

  @override
  Widget build(BuildContext context) => AppCard(
        key: Key('event-${event.id}'),
        padding: EdgeInsets.zero,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => EventTicketScreen(eventId: event.id))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Image.asset(event.cover, height: 150, width: double.infinity, fit: BoxFit.cover),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(event.title, style: T.title),
                  const SizedBox(height: 2),
                  Text('${event.when}, ${event.place}', style: T.caption),
                ]),
              ),
              StatusChip(event.hasTicket ? 'Ticket ready' : 'Free RSVP',
                  fg: event.hasTicket ? C.successFg : C.accentFill, bg: event.hasTicket ? C.successTint : C.accentTint,
                  icon: Icons.qr_code_2_rounded),
            ]),
          ),
        ]),
      );
}

class HangoutDetailScreen extends ConsumerWidget {
  const HangoutDetailScreen({super.key, required this.planId});
  final String planId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(plansProvider).firstWhere((p) => p.id == planId);
    final s = ref.watch(stringsProvider);
    Widget info(IconData i, String t) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            CircleAvatar(radius: 18, backgroundColor: C.accentTint, child: Icon(i, size: 18, color: C.accentFill)),
            const SizedBox(width: 12),
            Text(t, style: T.body),
          ]),
        );
    return Scaffold(
      key: const Key('hangout-detail'),
      body: Column(children: [
        Expanded(
          child: ListView(padding: EdgeInsets.zero, children: [
            Stack(children: [
              Image.asset(plan.cover, height: 260, width: double.infinity, fit: BoxFit.cover),
              PositionedDirectional(
                start: 16,
                top: MediaQuery.paddingOf(context).top + 8,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(key: const Key('back'), onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded, color: C.ink)),
                ),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(plan.title.toUpperCase(), style: T.display.copyWith(fontSize: 28)),
                const SizedBox(height: 12),
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(children: [
                    info(Icons.schedule_rounded, plan.time),
                    info(Icons.place_outlined, plan.place),
                    info(Icons.groups_outlined, '${plan.going.length} of ${plan.spots} going'),
                  ]),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Avatar(plan.host.avatar, size: 40),
                  const SizedBox(width: 10),
                  Text('Hosted by ${plan.host.name}', style: T.label.copyWith(fontSize: 16)),
                ]),
                SectionTitle('Going (${plan.going.length})'),
                SizedBox(
                  height: 72,
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    for (final g in plan.going)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 14),
                        child: Column(children: [Avatar(g.avatar, size: 48), const SizedBox(height: 4), Text(g.first, style: T.caption)]),
                      ),
                  ]),
                ),
                SectionTitle('Moments', trailing: Text('Camera only', style: T.caption.copyWith(color: C.ink3))),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  children: [
                    for (final m in plan.moments) Photo(m.image, radius: 12),
                    InkWell(
                      key: const Key('add-moment'),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          fullscreenDialog: true, builder: (_) => MomentCameraScreen(target: plan.title, planId: plan.id))),
                      child: Container(
                        decoration: BoxDecoration(
                            color: C.accentTint, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.accentFill, width: 1.5)),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          const Icon(Icons.photo_camera_outlined, color: C.accentFill),
                          const SizedBox(height: 4),
                          Text('Add a moment', style: T.caption.copyWith(color: C.accentFill, fontWeight: FontWeight.w600)),
                        ]),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Visible to people at this plan', style: T.caption.copyWith(color: C.ink3)),
                const SizedBox(height: 16),
              ]),
            ),
          ]),
        ),
        Container(
          decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: C.border))),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: SafeArea(
            top: false,
            child: plan.joined
                ? SecondaryButton('You are going. Leave plan', key: const Key('join-plan'), icon: Icons.check_rounded,
                    onTap: () => ref.read(plansProvider.notifier).toggleJoin(plan.id))
                : SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(plan.left > 0 ? '${s.t('join')} plan' : 'Plan is full', key: const Key('join-plan'), icon: Icons.arrow_forward_rounded,
                        onTap: plan.left > 0 ? () => ref.read(plansProvider.notifier).toggleJoin(plan.id) : null),
                  ),
          ),
        ),
      ]),
    );
  }
}

class CreateHangoutScreen extends ConsumerStatefulWidget {
  const CreateHangoutScreen({super.key});
  @override
  ConsumerState<CreateHangoutScreen> createState() => _CreateState();
}

class _CreateState extends ConsumerState<CreateHangoutScreen> {
  final title = TextEditingController(text: 'Karak and study session');
  var cat = PlanCategory.study;
  var spots = 6;
  var clubsOnly = false;

  @override
  Widget build(BuildContext context) {
    Widget row(IconData i, String label, String value, Widget? trail) => AppCard(
          child: Row(children: [
            Icon(i, color: C.accentFill),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: T.caption),
                Text(value, style: T.label.copyWith(fontSize: 16)),
              ]),
            ),
            ?trail,
          ]),
        );
    return Scaffold(
      key: const Key('create-hangout'),
      body: SafeArea(
        child: Column(children: [
          const BackBar(title: 'New hangout', close: true),
          Expanded(
            child: ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: [
              Text('What is the plan?', style: T.label),
              const SizedBox(height: 6),
              TextField(
                controller: title,
                style: T.body,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(R.input), borderSide: const BorderSide(color: C.borderStrong)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(R.input), borderSide: const BorderSide(color: C.borderStrong)),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final c in PlanCategory.values) AppChip(catLabel(c), selected: cat == c, onTap: () => setState(() => cat = c)),
              ]),
              const SizedBox(height: 16),
              row(Icons.place_outlined, 'Where', 'Library cafe',
                  ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(width: 64, height: 48, child: CustomPaint(painter: MiniMapPainter())))),
              const SizedBox(height: 10),
              row(Icons.schedule_rounded, 'When', 'Today, 5:30 pm', const StatusChip('Starts in 45m', fg: C.accentFill, bg: C.accentTint)),
              const SizedBox(height: 10),
              AppCard(
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Spots', style: T.label.copyWith(fontSize: 16)),
                      Text('Including you', style: T.caption),
                    ]),
                  ),
                  IconButton.filledTonal(onPressed: () => setState(() => spots = (spots - 1).clamp(2, 20)), icon: const Icon(Icons.remove_rounded)),
                  SizedBox(width: 44, child: Text('$spots', textAlign: TextAlign.center, style: T.display.copyWith(fontSize: 28))),
                  IconButton.filled(
                    key: const Key('spots-plus'),
                    style: IconButton.styleFrom(backgroundColor: C.accentFill),
                    onPressed: () => setState(() => spots = (spots + 1).clamp(2, 20)),
                    icon: const Icon(Icons.add_rounded, color: Colors.white),
                  ),
                ]),
              ),
              const SizedBox(height: 10),
              AppCard(
                child: Row(children: [
                  Expanded(child: Text('Only my clubs can see this', style: T.label.copyWith(fontSize: 16))),
                  Switch(value: clubsOnly, activeTrackColor: C.accentFill, onChanged: (v) => setState(() => clubsOnly = v)),
                ]),
              ),
              const SizedBox(height: 14),
              Row(children: [
                const Icon(Icons.shield_outlined, size: 18, color: C.ink2),
                const SizedBox(width: 6),
                Text('Plans show places, never where people are.', style: T.caption),
              ]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: PrimaryButton('Post plan', key: const Key('post-plan'), icon: Icons.send_rounded, onTap: () {
                final p = ref.read(plansProvider.notifier).create(
                    title: title.text, category: cat, place: 'Library cafe', time: 'Today, 5:30 pm', spots: spots);
                Navigator.pop(context);
                openPlan(context, p);
              }),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Small flat map thumbnail used in the create form.
class MiniMapPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = C.surfaceAlt);
    final road = Paint()..color = Colors.white..strokeWidth = 5;
    c.drawLine(Offset(0, s.height * .6), Offset(s.width, s.height * .4), road);
    c.drawLine(Offset(s.width * .4, 0), Offset(s.width * .5, s.height), road);
    c.drawCircle(Offset(s.width * .62, s.height * .42), 6, Paint()..color = C.accentFill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Camera-only moments. The viewfinder is simulated with a photo; the shutter adds it.
class MomentCameraScreen extends ConsumerStatefulWidget {
  const MomentCameraScreen({super.key, required this.target, this.planId, this.eventId});
  final String target;
  final String? planId;
  final String? eventId;
  @override
  ConsumerState<MomentCameraScreen> createState() => _CameraState();
}

class _CameraState extends ConsumerState<MomentCameraScreen> {
  bool clip = true;
  bool taken = false;

  void _shoot() {
    if (taken) return;
    setState(() => taken = true);
    final m = Moment('assets/images/camera-cafe.jpg', People.noor, clipSeconds: clip ? 8 : null);
    if (widget.planId != null) ref.read(plansProvider.notifier).addMoment(widget.planId!, m);
    if (widget.eventId != null) ref.read(eventsProvider.notifier).addMoment(widget.eventId!, m);
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('moment-camera'),
      backgroundColor: Colors.black,
      body: Stack(fit: StackFit.expand, children: [
        Image.asset('assets/images/camera-cafe.jpg', fit: BoxFit.cover),
        AnimatedOpacity(opacity: taken ? 0.85 : 0, duration: const Duration(milliseconds: 150), child: const ColoredBox(color: Colors.white)),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                CircleAvatar(
                  backgroundColor: const Color(0x99000000),
                  child: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, color: Colors.white)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: const Color(0x99000000), borderRadius: BorderRadius.circular(999)),
                    child: Text('Sharing to: ${widget.target}', style: T.label.copyWith(color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ]),
            ),
            if (clip)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: const Color(0x99000000), borderRadius: BorderRadius.circular(999)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const CircleAvatar(radius: 5, backgroundColor: C.dangerFg),
                  const SizedBox(width: 6),
                  Text('0:08 / 0:15', style: T.label.copyWith(color: Colors.white, fontFamily: 'Oswald')),
                ]),
              ),
            const Spacer(),
            Container(
              color: const Color(0xB3000000),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  for (final c in [false, true])
                    GestureDetector(
                      onTap: () => setState(() => clip = c),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(color: clip == c ? C.accentFill : null, borderRadius: BorderRadius.circular(999)),
                        child: Text(c ? 'Clip' : 'Photo', style: T.label.copyWith(color: Colors.white)),
                      ),
                    ),
                ]),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  const Icon(Icons.mic_none_rounded, color: Colors.white, size: 28),
                  GestureDetector(
                    key: const Key('shutter'),
                    onTap: _shoot,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 4)),
                      padding: const EdgeInsets.all(6),
                      child: Container(decoration: const BoxDecoration(shape: BoxShape.circle, color: C.accent)),
                    ),
                  ),
                  const Icon(Icons.flip_camera_ios_outlined, color: Colors.white, size: 28),
                ]),
                const SizedBox(height: 14),
                Text(taken ? 'Moment shared' : 'No gallery uploads, moments are live only',
                    style: T.caption.copyWith(color: Colors.white)),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}

class MomentsAlbumScreen extends ConsumerWidget {
  const MomentsAlbumScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(eventsProvider).firstWhere((e) => e.id == eventId);
    final count = 40 + e.moments.length;
    Widget tile(Moment m, double h) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Stack(children: [
            Photo(m.image, height: h, width: double.infinity),
            PositionedDirectional(start: 8, bottom: 8, child: Avatar(m.by.avatar, size: 26, ring: true)),
            if (m.clipSeconds != null)
              PositionedDirectional(
                start: 8,
                top: 8,
                child: StatusChip('0:${m.clipSeconds.toString().padLeft(2, '0')}', fg: Colors.white, bg: const Color(0xB30C1C1F), icon: Icons.play_arrow_rounded),
              ),
          ]),
        );
    final left = [for (var i = 0; i < e.moments.length; i += 2) e.moments[i]];
    final right = [for (var i = 1; i < e.moments.length; i += 2) e.moments[i]];
    return Scaffold(
      key: const Key('moments-album'),
      body: SafeArea(
        child: Column(children: [
          const BackBar(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('MOMENTS', style: T.display),
              Text('${e.title}, $count moments from ${e.contributors} people', style: T.body.copyWith(color: C.ink2)),
            ]),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Column(children: [for (var i = 0; i < left.length; i++) tile(left[i], i.isEven ? 210 : 150)])),
                const SizedBox(width: 10),
                Expanded(child: Column(children: [for (var i = 0; i < right.length; i++) tile(right[i], i.isEven ? 150 : 210)])),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: PrimaryButton('Add a moment', key: const Key('album-add'), icon: Icons.photo_camera_outlined, onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    fullscreenDialog: true, builder: (_) => MomentCameraScreen(target: e.title, eventId: e.id)));
              }),
            ),
          ),
        ]),
      ),
    );
  }
}

class EventTicketScreen extends ConsumerWidget {
  const EventTicketScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(eventsProvider).firstWhere((e) => e.id == eventId);
    final n = ref.read(eventsProvider.notifier);
    return Scaffold(
      key: const Key('event-ticket'),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), children: [
          const BackBar(close: true),
          Stack(children: [
            Photo(e.cover, height: 150, width: double.infinity, radius: R.card),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(R.card),
                  gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x000C1C1F), Color(0xD90C1C1F)]),
                ),
              ),
            ),
            PositionedDirectional(
              start: 16,
              bottom: 14,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.title.toUpperCase(), style: T.display.copyWith(color: Colors.white, fontSize: 28)),
                Text('${e.when}, ${e.place}', style: T.label.copyWith(color: Colors.white)),
              ]),
            ),
          ]),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              e.checkedIn
                  ? const StatusChip('Checked in', fg: C.successFg, bg: C.successTint, icon: Icons.check_circle_rounded)
                  : e.hasTicket
                      ? const StatusChip('Ready to check in', fg: C.successFg, bg: C.successTint, icon: Icons.circle)
                      : const StatusChip('No ticket yet', fg: C.accentFill, bg: C.accentTint),
              const SizedBox(height: 12),
              Text('Noor Haddad', style: T.title),
              Text('TICKET ID: ${e.ticketId}', style: T.caption.copyWith(color: C.ink3, letterSpacing: 0.8)),
              const SizedBox(height: 14),
              if (e.hasTicket)
                Opacity(
                  opacity: e.checkedIn ? 0.35 : 1,
                  child: QrImageView(key: const Key('ticket-qr'), data: 'hallway:ticket:${e.ticketId}', size: 190, backgroundColor: Colors.white),
                )
              else
                PrimaryButton('Get free ticket', key: const Key('get-ticket'), onTap: () => n.getTicket(e.id)),
              const SizedBox(height: 14),
              const Divider(color: C.border, height: 1),
              const SizedBox(height: 12),
              Row(children: [
                const Icon(Icons.brightness_high_outlined, color: C.ink3, size: 18),
                const SizedBox(width: 6),
                Expanded(child: Text('Show this at the gate. Brightness goes up automatically.', style: T.caption)),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
          if (e.hasTicket && !e.checkedIn)
            PrimaryButton('Simulate gate scan', key: const Key('simulate-scan'), icon: Icons.qr_code_scanner_rounded, onTap: () {
              n.checkIn(e.id);
              toast(context, 'Checked in. Stamp earned: Food Fair 2026');
            }),
          const SizedBox(height: 10),
          SecondaryButton('Moments from this event', key: const Key('open-album'), icon: Icons.photo_library_outlined, onTap: () {
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => MomentsAlbumScreen(eventId: e.id)));
          }),
          const SizedBox(height: 10),
          const SecondaryButton('Add to calendar', icon: Icons.event_outlined, onTap: null),
        ]),
      ),
    );
  }
}
