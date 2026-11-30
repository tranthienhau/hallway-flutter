import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock.dart';
import '../l10n/strings.dart';
import '../state/providers.dart';
import '../theme/tokens.dart';
import '../ui/widgets.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final lang = ref.watch(langProvider);
    final h = MediaQuery.sizeOf(context).height;
    return Scaffold(
      key: const Key('welcome'),
      body: Column(children: [
        SizedBox(
          height: h * 0.44,
          width: double.infinity,
          child: Stack(fit: StackFit.expand, children: [
            Image.asset('assets/images/welcome-hero.jpg', fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Color(0x00F4FBFC), C.bg]),
              ),
            ),
            Positioned(
              top: MediaQuery.paddingOf(context).top + 12,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xCC0C1C1F), borderRadius: BorderRadius.circular(999)),
                child: Row(children: [
                  const CircleAvatar(radius: 4, backgroundColor: C.accent),
                  const SizedBox(width: 6),
                  Text('COASTLINE UNIVERSITY', style: T.caption.copyWith(color: Colors.white, letterSpacing: 0.6)),
                ]),
              ),
            ),
          ]),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset('assets/logo/icon.png', width: 40, height: 40)),
                const SizedBox(width: 10),
                Text(s.ar ? s.t('appName') : 'HALLWAY', style: T.display.copyWith(color: C.accentFill, fontSize: 36)),
              ]),
              const SizedBox(height: 12),
              Text(s.t('welcomeHeadline'), textAlign: TextAlign.center, style: T.display.copyWith(fontSize: 26)),
              const SizedBox(height: 8),
              Text(s.t('welcomeSub'), textAlign: TextAlign.center, style: T.body.copyWith(color: C.ink2)),
              const SizedBox(height: 20),
              _LangSwitch(lang: lang, onPick: ref.read(langProvider.notifier).set),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(s.t('getStarted'), key: const Key('get-started'), onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignupScreen()));
                }),
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: () {}, child: Text(s.t('haveAccount'), style: T.label.copyWith(color: C.accentFill, fontSize: 16))),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _LangSwitch extends StatelessWidget {
  const _LangSwitch({required this.lang, required this.onPick});
  final Lang lang;
  final void Function(Lang) onPick;

  @override
  Widget build(BuildContext context) {
    Widget seg(Lang l, String label, String key) => GestureDetector(
          key: Key(key),
          onTap: () => onPick(l),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: lang == l ? C.accentFill : Colors.transparent, borderRadius: BorderRadius.circular(999)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (lang == l) ...[const Icon(Icons.language_rounded, color: Colors.white, size: 18), const SizedBox(width: 6)],
              Text(label,
                  style: T.label.copyWith(
                      fontSize: 16, color: lang == l ? Colors.white : C.ink2, fontFamily: l == Lang.ar ? 'IBM Plex Sans Arabic' : 'Barlow Condensed')),
            ]),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: C.surfaceAlt, borderRadius: BorderRadius.circular(999), border: Border.all(color: C.border)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [seg(Lang.en, 'English', 'lang-en'), seg(Lang.ar, 'العربية', 'lang-ar')]),
    );
  }
}

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});
  @override
  ConsumerState<SignupScreen> createState() => _SignupState();
}

class _SignupState extends ConsumerState<SignupScreen> {
  final _code = ['4', '8', '2', '1', '', ''];

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final filled = _code.every((c) => c.isNotEmpty);
    return Scaffold(
      key: const Key('signup'),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), children: [
          const BackBar(trailing: StatusChip('STEP 1 OF 2', fg: C.accentFill, bg: C.accentTint)),
          const SizedBox(height: 8),
          Text(s.t('joinCampus').toUpperCase(), style: T.display),
          const SizedBox(height: 6),
          Text(s.t('joinSub'), style: T.body.copyWith(color: C.ink2)),
          const SizedBox(height: 24),
          Text(s.t('uniEmail'), style: T.label),
          const SizedBox(height: 8),
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(R.input), border: Border.all(color: C.borderStrong)),
            child: Row(children: [
              Expanded(child: Text('noor.haddad@coastline.edu', style: T.body)),
              const Icon(Icons.check_circle_rounded, color: C.successFg, size: 22),
            ]),
          ),
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.verified_user_outlined, size: 16, color: C.successFg),
            const SizedBox(width: 6),
            Text(s.t('verifiedDomain'), style: T.caption.copyWith(color: C.successFg)),
          ]),
          const SizedBox(height: 24),
          Text(s.t('verificationCode'), style: T.label),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (var i = 0; i < 6; i++)
              Container(
                width: 48,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(R.input),
                  border: Border.all(
                      color: i == _code.indexOf('') ? C.accentFill : C.borderStrong, width: i == _code.indexOf('') ? 2 : 1),
                ),
                child: Text(_code[i], style: T.title.copyWith(fontFamily: 'Oswald', fontSize: 24)),
              ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.schedule_rounded, size: 16, color: C.ink3),
            const SizedBox(width: 6),
            Expanded(child: Text(s.t('codeSent'), style: T.caption.copyWith(color: C.ink3))),
            if (!filled)
              TextButton(
                key: const Key('autofill-code'),
                onPressed: () => setState(() => _code..[4] = '7'..[5] = '3'),
                child: Text('Paste code', style: T.label.copyWith(color: C.accentFill)),
              ),
          ]),
          const SizedBox(height: 28),
          PrimaryButton(s.t('verifyContinue'), key: const Key('verify'), onTap: () {
            if (!filled) setState(() => _code..[4] = '7'..[5] = '3');
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileSetupScreen()));
          }),
          const SizedBox(height: 14),
          Text(s.t('guidelines'), textAlign: TextAlign.center, style: T.caption.copyWith(fontSize: 14, color: C.ink2)),
        ]),
      ),
    );
  }
}

class ProfileSetupScreen extends ConsumerWidget {
  const ProfileSetupScreen({super.key});

  static const interests = ['Coffee', 'Football', 'Design', 'Debate', 'Hiking', 'Gaming', 'Photography', 'Volunteering'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final session = ref.watch(sessionProvider);
    final n = ref.read(sessionProvider.notifier);
    Widget field(String label, String value) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: T.label),
          const SizedBox(height: 6),
          Container(
            height: 52,
            width: double.infinity,
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(R.input), border: Border.all(color: C.borderStrong)),
            child: Text(value, style: T.body),
          ),
          const SizedBox(height: 14),
        ]);
    return Scaffold(
      key: const Key('profile-setup'),
      body: SafeArea(
        child: Column(children: [
          const BackBar(trailing: StatusChip('STEP 2 OF 2', fg: C.accentFill, bg: C.accentTint)),
          Expanded(
            child: ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(value: 1, minHeight: 6, color: C.accentFill, backgroundColor: C.accentTint),
              ),
              const SizedBox(height: 16),
              Text(s.t('yourProfile').toUpperCase(), style: T.display),
              const SizedBox(height: 16),
              Center(
                child: Stack(children: [
                  Avatar(People.noor.avatar, size: 96),
                  const Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(radius: 15, backgroundColor: C.accentFill, child: Icon(Icons.photo_camera_outlined, size: 16, color: Colors.white)),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              field(s.t('name'), 'Noor Haddad'),
              field(s.t('major'), 'Computer Science'),
              Text(s.t('year'), style: T.label),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [
                for (var y = 1; y <= 4; y++) AppChip('Year $y', selected: session.year == y, onTap: () => n.setYear(y)),
              ]),
              const SizedBox(height: 16),
              Text(s.t('interests'), style: T.label),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final i in interests)
                  AppChip(i, key: Key('interest-$i'), selected: session.interests.contains(i), onTap: () => n.toggleInterest(i)),
              ]),
              const SizedBox(height: 24),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: PrimaryButton(s.t('finish'), key: const Key('finish'), onTap: () {
                n.finish();
                Navigator.of(context).popUntil((r) => r.isFirst);
              }),
            ),
          ),
        ]),
      ),
    );
  }
}
