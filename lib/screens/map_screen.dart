import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock.dart';
import '../domain/models.dart';
import '../state/providers.dart';
import '../theme/tokens.dart';
import '../ui/widgets.dart';
import 'plans_screens.dart';

/// A flat campus map of places and plans. Never people, never anyone's location.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});
  @override
  ConsumerState<MapScreen> createState() => _MapState();
}

class _MapState extends ConsumerState<MapScreen> {
  String selected = 'sports';
  String filter = 'All';

  bool _show(MapPlace p) => switch (filter) {
        'Plans' => p.kind == PinKind.plan,
        'Events' => p.kind == PinKind.event,
        _ => true,
      };

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final plans = ref.watch(plansProvider);
    final events = ref.watch(eventsProvider);
    final place = Mock.places.firstWhere((p) => p.id == selected);
    final plan = place.planId == null ? null : plans.firstWhere((p) => p.id == place.planId);
    final event = place.eventId == null ? null : events.firstWhere((e) => e.id == place.eventId);
    return Column(children: [
      TabHeader(s.t('map')),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(children: [
          const StatusChip('Places and plans only, never people', fg: C.accentFill, bg: C.accentTint, icon: Icons.shield_outlined),
        ]),
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 34,
        child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
          for (final f in ['All', 'Plans', 'Events', 'Food', 'Study'])
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: AppChip(f, key: Key('map-$f'), selected: filter == f, onTap: () => setState(() => filter = f)),
            ),
        ]),
      ),
      const SizedBox(height: 10),
      Expanded(
        child: LayoutBuilder(builder: (context, box) {
          return Stack(children: [
            Positioned.fill(child: CustomPaint(painter: CampusMapPainter())),
            for (final p in Mock.places.where(_show))
              Positioned(
                left: p.x * box.maxWidth - 22,
                top: p.y * box.maxHeight - 52,
                child: _Pin(place: p, selected: p.id == selected, onTap: () => setState(() => selected = p.id), plans: plans),
              ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 12,
              child: AppCard(
                key: const Key('map-sheet'),
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  Photo(plan?.cover ?? event?.cover ?? 'assets/images/plan-karak.jpg', width: 68, height: 68, radius: 12),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(place.name, style: T.title),
                      Text(
                        plan != null
                            ? '${plan.title}, ${plan.time.replaceFirst('Today, ', '')}'
                            : event != null
                                ? '${event.title}, ${event.when.split(', ').last}'
                                : 'Open 7 am to 11 pm',
                        style: T.caption,
                        maxLines: 2,
                      ),
                      if (plan != null) Text('${plan.left} spots left', style: T.label.copyWith(color: C.spotsLeft)),
                    ]),
                  ),
                  if (plan != null || event != null)
                    SizedBox(
                      width: 92,
                      child: PrimaryButton('View', key: const Key('map-view'), height: 42, onTap: () {
                        if (plan != null) {
                          openPlan(context, plan);
                        } else {
                          Navigator.of(context).push(MaterialPageRoute(builder: (_) => EventTicketScreen(eventId: event!.id)));
                        }
                      }),
                    ),
                ]),
              ),
            ),
          ]);
        }),
      ),
    ]);
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.place, required this.selected, required this.onTap, required this.plans});
  final MapPlace place;
  final bool selected;
  final VoidCallback onTap;
  final List<Plan> plans;

  @override
  Widget build(BuildContext context) {
    final color = switch (place.kind) { PinKind.event => C.supportStrong, PinKind.plan => C.accentFill, PinKind.place => C.ink2 };
    final icon = switch (place.kind) { PinKind.event => Icons.celebration_outlined, PinKind.plan => Icons.groups_outlined, PinKind.place => Icons.storefront_outlined };
    final badge = place.planId == null ? null : plans.firstWhere((p) => p.id == place.planId).left;
    return GestureDetector(
      key: Key('pin-${place.id}'),
      onTap: onTap,
      child: Column(children: [
        Stack(clipBehavior: Clip.none, children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [if (selected) BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 0, spreadRadius: 7)],
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          if (badge != null)
            Positioned(
              right: -6,
              top: -6,
              child: CircleAvatar(radius: 10, backgroundColor: Colors.white, child: Text('$badge', style: T.caption.copyWith(color: C.ink, fontWeight: FontWeight.w700))),
            ),
        ]),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
          child: Text(place.name, style: T.caption.copyWith(color: C.ink, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}

/// Flat 2D campus: buildings, paths, a lawn and a pond.
class CampusMapPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFEFF7F8));
    final lawn = Paint()..color = const Color(0xFFDDF1E3);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(s.width * .36, s.height * .48, s.width * .34, s.height * .22), const Radius.circular(24)), lawn);
    c.drawOval(Rect.fromLTWH(s.width * .70, s.height * .08, s.width * .26, s.height * .16), Paint()..color = C.accentTint);
    final path = Paint()
      ..color = Colors.white
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(0, s.height * .40), Offset(s.width, s.height * .34), path);
    c.drawLine(Offset(s.width * .50, 0), Offset(s.width * .46, s.height), path);
    c.drawLine(Offset(s.width * .1, s.height), Offset(s.width * .9, s.height * .78), path);
    final b = Paint()..color = C.surfaceAlt;
    final edge = Paint()
      ..color = C.border
      ..style = PaintingStyle.stroke;
    for (final r in [
      Rect.fromLTWH(s.width * .08, s.height * .12, s.width * .32, s.height * .18),
      Rect.fromLTWH(s.width * .56, s.height * .40, s.width * .30, s.height * .12),
      Rect.fromLTWH(s.width * .06, s.height * .55, s.width * .26, s.height * .22),
      Rect.fromLTWH(s.width * .56, s.height * .12, s.width * .12, s.height * .16),
      Rect.fromLTWH(s.width * .74, s.height * .58, s.width * .20, s.height * .16),
    ]) {
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(10));
      c.drawRRect(rr, b);
      c.drawRRect(rr, edge);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
