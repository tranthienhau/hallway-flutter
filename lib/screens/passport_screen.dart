import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../data/mock.dart';
import '../l10n/strings.dart';
import '../state/providers.dart';
import '../theme/tokens.dart';
import '../ui/widgets.dart';

/// Passport: my QR code, people met in real life and stamps.
class PassportScreen extends ConsumerWidget {
  const PassportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final p = ref.watch(passportProvider);
    Widget stat(String n, String label) => Expanded(
          child: Column(children: [
            Text(n, style: T.display.copyWith(color: Colors.white, fontSize: 26)),
            Text(label, style: T.caption.copyWith(color: Colors.white)),
          ]),
        );
    return ListView(key: const Key('passport-list'), padding: const EdgeInsets.only(bottom: 24), children: [
      TabHeader(
        s.t('passport'),
        trailing: TextButton(
          key: const Key('lang-toggle'),
          onPressed: () => ref.read(langProvider.notifier).set(s.ar ? Lang.en : Lang.ar),
          child: Text(s.ar ? 'EN' : 'عربي', style: T.label.copyWith(color: C.accentFill, fontSize: 16, fontFamily: s.ar ? 'Barlow Condensed' : 'IBM Plex Sans Arabic')),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          key: const Key('passport-card'),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(gradient: C.gradient, borderRadius: BorderRadius.circular(R.card), boxShadow: C.cardShadow),
          child: Column(children: [
            Row(children: [
              Avatar(People.noor.avatar, size: 64, ring: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Noor Haddad', style: T.display.copyWith(color: Colors.white, fontSize: 24)),
                  Text(People.noor.major, style: T.label.copyWith(color: Colors.white)),
                  const SizedBox(height: 4),
                  const StatusChip('Verified student', fg: Colors.white, bg: Color(0x4D000000), icon: Icons.verified_outlined),
                ]),
              ),
            ]),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(children: [
                QrImageView(data: 'hallway:passport:noor', size: 140, backgroundColor: Colors.white),
                Text('Scan to connect', style: T.label.copyWith(color: C.accentFill)),
              ]),
            ),
            const SizedBox(height: 16),
            Row(children: [stat('${p.metCount}', 'People met'), stat('${p.stampCount}', 'Stamps'), stat('${p.plansDone}', 'Plans')]),
          ]),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: SecondaryButton('Scan a passport', key: const Key('scan-passport'), icon: Icons.qr_code_scanner_rounded, onTap: () {
          ref.read(passportProvider.notifier).meet(People.adam);
          toast(context, 'You met Adam Nasser. Added to your passport.');
        }),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SectionTitle('Stamps', trailing: Text('${p.stampCount} collected', style: T.label.copyWith(color: C.accentFill))),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 0.95,
          children: [
            for (var i = 0; i < p.stamps.length; i++)
              Opacity(
                opacity: p.stamps[i].earned ? 1 : 0.4,
                child: Column(children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i.isEven ? C.accentTint : const Color(0xFFFFE6F1),
                      border: Border.all(color: i.isEven ? C.accent : C.support, width: 2.5),
                    ),
                    child: Icon(p.stamps[i].earned ? p.stamps[i].icon : Icons.lock_outline_rounded,
                        color: i.isEven ? C.accentFill : const Color(0xFFB8135F), size: 28),
                  ),
                  const SizedBox(height: 6),
                  Text(p.stamps[i].label, textAlign: TextAlign.center, style: T.caption.copyWith(color: C.ink, fontWeight: FontWeight.w600)),
                ]),
              ),
          ],
        ),
      ),
      const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: SectionTitle('People met')),
      SizedBox(
        height: 76,
        child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
          for (final m in p.met)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 14),
              child: Column(children: [Avatar(m.avatar, size: 52), const SizedBox(height: 4), Text(m.first, style: T.caption)]),
            ),
          Column(children: [
            CircleAvatar(radius: 26, backgroundColor: C.accentTint, child: Text('+${p.extraMet}', style: T.label.copyWith(color: C.accentFill))),
            const SizedBox(height: 4),
            Text('More', style: T.caption),
          ]),
        ]),
      ),
    ]);
  }
}
