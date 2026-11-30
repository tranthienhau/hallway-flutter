import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock.dart';
import '../screens/notifications_screen.dart';
import '../state/providers.dart';
import '../theme/tokens.dart';

/// Pill, 52px, accentFill with a white label (danger variant for report).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.label, {super.key, required this.onTap, this.icon, this.danger = false, this.height = 52});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool danger;
  final double height;

  @override
  Widget build(BuildContext context) {
    final bg = danger ? C.dangerFg : C.accentFill;
    return Opacity(
      opacity: onTap == null ? 0.4 : 1,
      child: Material(
        color: bg,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: height,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 8)],
                Text(label, style: T.label.copyWith(color: Colors.white, fontSize: 16)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton(this.label, {super.key, required this.onTap, this.icon, this.height = 52});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: const StadiumBorder(side: BorderSide(color: C.borderStrong, width: 1.5)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, color: C.ink, size: 18), const SizedBox(width: 6)],
                  Text(label, style: T.label),
                ],
              ),
            ),
          ),
        ),
      );
}

class AppChip extends StatelessWidget {
  const AppChip(this.label, {super.key, this.selected = false, this.onTap, this.icon});
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: selected ? C.accentFill : C.accentTint, borderRadius: BorderRadius.circular(999)),
          // widthFactor 1: hug the label (an aligned Container would stretch to the Wrap's full width).
          child: Center(
            widthFactor: 1,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, size: 15, color: selected ? Colors.white : C.accentFill), const SizedBox(width: 5)],
              Text(label, style: T.label.copyWith(fontSize: 14, color: selected ? Colors.white : C.accentFill)),
            ]),
          ),
        ),
      );
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, required this.fg, required this.bg, this.icon});
  final String label;
  final Color fg;
  final Color bg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
          Text(label, style: T.caption.copyWith(color: fg, fontWeight: FontWeight.w600)),
        ]),
      );
}

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap, this.color = C.surface});
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(R.card), boxShadow: C.cardShadow),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(R.card),
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
        ),
      );
}

class Avatar extends StatelessWidget {
  const Avatar(this.asset, {super.key, this.size = 40, this.ring = false});
  final String asset;
  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: ring ? Border.all(color: Colors.white, width: 2) : null,
          image: DecorationImage(image: AssetImage(asset), fit: BoxFit.cover),
        ),
      );
}

class Photo extends StatelessWidget {
  const Photo(this.asset, {super.key, this.height, this.width, this.radius = 16});
  final String asset;
  final double? height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(asset, height: height, width: width, fit: BoxFit.cover),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 12),
        child: Row(children: [
          Expanded(child: Text(text, style: T.title)),
          ?trailing,
        ]),
      );
}

/// Header on tab screens: display title, bell with an unread dot, my avatar.
class TabHeader extends ConsumerWidget {
  const TabHeader(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Row(children: [
        Expanded(child: Text(title, style: T.display)),
        ?trailing,
        IconButton(
          key: const Key('bell'),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen())),
          icon: Stack(clipBehavior: Clip.none, children: [
            const Icon(Icons.notifications_none_rounded, color: C.ink, size: 26),
            if (unread > 0)
              const Positioned(right: 1, top: 1, child: CircleAvatar(radius: 4.5, backgroundColor: C.supportStrong)),
          ]),
        ),
        const SizedBox(width: 4),
        Avatar(People.noor.avatar, size: 36),
      ]),
    );
  }
}

/// The "Same" button: one tap to say "me too".
class SameButton extends StatelessWidget {
  const SameButton({super.key, required this.count, required this.on, required this.onTap, required this.label});
  final int count;
  final bool on;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) => Material(
        color: on ? C.accentFill : Colors.white,
        shape: const StadiumBorder(side: BorderSide(color: C.accentFill, width: 1.5)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 38,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.join_inner, size: 18, color: on ? Colors.white : C.accentFill),
                const SizedBox(width: 6),
                Text('$label $count', style: T.label.copyWith(color: on ? Colors.white : C.accentFill)),
              ]),
            ),
          ),
        ),
      );
}

/// Flat bottom tab bar: Pulse, Plans, Map, Clubs, Passport (mirrors in Arabic).
class HallwayTabBar extends ConsumerWidget {
  const HallwayTabBar({super.key});

  static const icons = [Icons.monitor_heart_outlined, Icons.calendar_month_outlined, Icons.map_outlined, Icons.groups_outlined, Icons.badge_outlined];
  static const keys = ['pulse', 'plans', 'map', 'clubs', 'passport'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final i = ref.watch(tabProvider);
    final s = ref.watch(stringsProvider);
    return Container(
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: C.border))),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(children: [
            for (var k = 0; k < 5; k++)
              Expanded(
                child: InkWell(
                  key: Key('tab-${keys[k]}'),
                  onTap: () => ref.read(tabProvider.notifier).go(k),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(color: k == i ? C.accentTint : Colors.transparent, borderRadius: BorderRadius.circular(999)),
                      child: Icon(icons[k], size: 24, color: k == i ? C.accentFill : C.ink2),
                    ),
                    const SizedBox(height: 3),
                    Text(s.t(keys[k]), style: T.caption.copyWith(color: k == i ? C.accentFill : C.ink2, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

/// Top bar for pushed screens: back/close + title.
class BackBar extends StatelessWidget {
  const BackBar({super.key, this.title, this.close = false, this.trailing});
  final String? title;
  final bool close;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
        child: Row(children: [
          IconButton(
            key: const Key('back'),
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(close ? Icons.close_rounded : Icons.arrow_back_rounded, color: C.ink),
          ),
          if (title != null) Expanded(child: Text(title!, style: T.title.copyWith(fontFamily: 'Oswald', fontSize: 22))) else const Spacer(),
          ?trailing,
        ]),
      );
}

void toast(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(
    content: Text(text, style: T.body.copyWith(color: Colors.white)),
    backgroundColor: C.ink,
    behavior: SnackBarBehavior.floating,
    duration: const Duration(milliseconds: 1600),
  ));
