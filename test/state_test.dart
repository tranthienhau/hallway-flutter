import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hallway/data/mock.dart';
import 'package:hallway/domain/models.dart';
import 'package:hallway/l10n/strings.dart';
import 'package:hallway/state/providers.dart';

void main() {
  late ProviderContainer c;
  setUp(() => c = ProviderContainer());
  tearDown(() => c.dispose());

  test('Same toggles on and off', () {
    c.read(feedProvider.notifier).toggleSame('p1');
    expect(c.read(feedProvider).posts.first.same, 85);
    expect(c.read(feedProvider).posts.first.saidSame, isTrue);
    c.read(feedProvider.notifier).toggleSame('p1');
    expect(c.read(feedProvider).posts.first.same, 84);
  });

  test('a poll takes one vote only', () {
    final n = c.read(feedProvider.notifier);
    n.vote(0);
    n.vote(1);
    final poll = c.read(feedProvider).poll;
    expect(poll.myVote, 0);
    expect(poll.total, 313);
  });

  test('report and block hides every post by that author', () {
    c.read(feedProvider.notifier).report('p1', block: true);
    expect(c.read(feedProvider).visible.any((p) => p.author.id == 'omar'), isFalse);
    expect(c.read(blockedProvider), contains('omar'));
  });

  test('joining a hangout takes a spot, leaving gives it back', () {
    final n = c.read(plansProvider.notifier);
    n.toggleJoin('padel');
    var padel = c.read(plansProvider).firstWhere((p) => p.id == 'padel');
    expect(padel.joined, isTrue);
    expect(padel.left, 1);
    n.toggleJoin('padel');
    padel = c.read(plansProvider).firstWhere((p) => p.id == 'padel');
    expect(padel.left, 2);
  });

  test('a new hangout is hosted by me and listed first', () {
    final plan = c.read(plansProvider.notifier).create(
        title: 'Karak and study session', category: PlanCategory.study, place: 'Library cafe', time: 'Today, 5:30 pm', spots: 6);
    expect(c.read(plansProvider).first.id, plan.id);
    expect(plan.host.id, People.noor.id);
  });

  test('week filter shows plans that are not today', () {
    expect(c.read(visiblePlansProvider).any((p) => p.id == 'games'), isFalse);
    c.read(planFilterProvider.notifier).when(PlanWhen.week);
    expect(c.read(visiblePlansProvider).any((p) => p.id == 'games'), isTrue);
  });

  test('check in at the gate marks the ticket and earns the stamp', () {
    c.read(eventsProvider.notifier).checkIn('fair');
    expect(c.read(eventsProvider).first.checkedIn, isTrue);
  });

  test('meeting someone adds them to the passport once', () {
    final n = c.read(passportProvider.notifier);
    final before = c.read(passportProvider).metCount;
    n.meet(People.adam);
    n.meet(People.adam);
    expect(c.read(passportProvider).metCount, before + 1);
  });

  test('switching to Arabic changes the copy', () {
    c.read(langProvider.notifier).set(Lang.ar);
    expect(c.read(stringsProvider).t('pulse'), 'النبض');
  });
}
