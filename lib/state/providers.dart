import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock.dart';
import '../domain/models.dart';
import '../l10n/strings.dart';

/// UI language. Arabic flips the app to right-to-left.
class LangNotifier extends Notifier<Lang> {
  @override
  Lang build() => Lang.en;
  void set(Lang l) => state = l;
}

final langProvider = NotifierProvider<LangNotifier, Lang>(LangNotifier.new);
final stringsProvider = Provider<S>((ref) => S(ref.watch(langProvider)));

/// Onboarding: signed in after the university email is verified and the profile is saved.
class Session {
  const Session({this.signedIn = false, this.year = 3, this.interests = const {'Coffee', 'Design', 'Gaming'}});
  final bool signedIn;
  final int year;
  final Set<String> interests;
  Session copyWith({bool? signedIn, int? year, Set<String>? interests}) =>
      Session(signedIn: signedIn ?? this.signedIn, year: year ?? this.year, interests: interests ?? this.interests);
}

class SessionNotifier extends Notifier<Session> {
  @override
  Session build() => const Session();
  void finish() => state = state.copyWith(signedIn: true);
  void setYear(int y) => state = state.copyWith(year: y);
  void toggleInterest(String i) {
    final s = {...state.interests};
    s.contains(i) ? s.remove(i) : s.add(i);
    state = state.copyWith(interests: s);
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, Session>(SessionNotifier.new);

/// Pulse: the live campus feed with a poll and the "Same" button.
class Feed {
  const Feed({required this.poll, required this.posts, this.hidden = const {}});
  final Poll poll;
  final List<Post> posts;
  final Set<String> hidden; // reported posts and posts by blocked people
  List<Post> get visible => posts.where((p) => !hidden.contains(p.id)).toList();
}

class FeedNotifier extends Notifier<Feed> {
  @override
  Feed build() => const Feed(poll: Mock.poll, posts: Mock.posts);

  void toggleSame(String id) => state = Feed(
        poll: state.poll,
        posts: [for (final p in state.posts) p.id == id ? p.toggleSame() : p],
        hidden: state.hidden,
      );

  void vote(int i) {
    if (state.poll.myVote != null) return;
    final opts = [for (var k = 0; k < state.poll.options.length; k++) k == i ? state.poll.options[k].vote() : state.poll.options[k]];
    state = Feed(
      poll: Poll(question: state.poll.question, questionAr: state.poll.questionAr, options: opts, myVote: i),
      posts: state.posts,
      hidden: state.hidden,
    );
  }

  void post(String text) => state = Feed(
        poll: state.poll,
        posts: [Post(id: 'me${state.posts.length}', author: People.noor, ago: 'now', text: text, same: 0), ...state.posts],
        hidden: state.hidden,
      );

  /// Report a post; blocking also hides everything else by that author.
  void report(String id, {required bool block}) {
    final author = state.posts.firstWhere((p) => p.id == id).author.id;
    final hide = {...state.hidden, id, if (block) ...state.posts.where((p) => p.author.id == author).map((p) => p.id)};
    state = Feed(poll: state.poll, posts: state.posts, hidden: hide);
    if (block) ref.read(blockedProvider.notifier).block(author);
  }
}

final feedProvider = NotifierProvider<FeedNotifier, Feed>(FeedNotifier.new);

class BlockedNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};
  void block(String personId) => state = {...state, personId};
}

final blockedProvider = NotifierProvider<BlockedNotifier, Set<String>>(BlockedNotifier.new);

/// Hangouts: small plans any student can create and join.
class PlansNotifier extends Notifier<List<Plan>> {
  @override
  List<Plan> build() => Mock.plans;

  void toggleJoin(String id) => state = [
        for (final p in state)
          if (p.id != id)
            p
          else if (p.joined)
            p.copyWith(joined: false, going: p.going.where((g) => g.id != People.noor.id).toList())
          else if (p.left > 0)
            p.copyWith(joined: true, going: [...p.going, People.noor])
          else
            p,
      ];

  Plan create({required String title, required PlanCategory category, required String place, required String time, required int spots}) {
    final plan = Plan(
      id: 'new${state.length}', title: title, place: place, time: time, category: category,
      cover: 'assets/images/plan-karak.jpg', host: People.noor, going: const [People.noor], spots: spots, joined: true,
    );
    state = [plan, ...state];
    return plan;
  }

  void addMoment(String planId, Moment m) =>
      state = [for (final p in state) p.id == planId ? p.copyWith(moments: [...p.moments, m]) : p];
}

final plansProvider = NotifierProvider<PlansNotifier, List<Plan>>(PlansNotifier.new);

/// Plans tab filters: "Today" vs "This week" and an optional category.
class PlanFilter {
  const PlanFilter({this.when = PlanWhen.today, this.category});
  final PlanWhen when;
  final PlanCategory? category;
}

class PlanFilterNotifier extends Notifier<PlanFilter> {
  @override
  PlanFilter build() => const PlanFilter();
  void when(PlanWhen w) => state = PlanFilter(when: w, category: state.category);
  void category(PlanCategory? c) => state = PlanFilter(when: state.when, category: c == state.category ? null : c);
}

final planFilterProvider = NotifierProvider<PlanFilterNotifier, PlanFilter>(PlanFilterNotifier.new);

final visiblePlansProvider = Provider<List<Plan>>((ref) {
  final f = ref.watch(planFilterProvider);
  return ref
      .watch(plansProvider)
      .where((p) => (f.when == PlanWhen.week || p.when == PlanWhen.today) && (f.category == null || p.category == f.category))
      .toList();
});

/// Events with QR tickets and check in.
class EventsNotifier extends Notifier<List<CampusEvent>> {
  @override
  List<CampusEvent> build() => Mock.events;
  void getTicket(String id) => state = [for (final e in state) e.id == id ? e.copyWith(hasTicket: true) : e];

  /// Simulates the gate scanner reading the ticket QR.
  void checkIn(String id) {
    state = [for (final e in state) e.id == id ? e.copyWith(checkedIn: true) : e];
    ref.read(passportProvider.notifier).earnStamp('Food Fair 2026');
  }

  void addMoment(String id, Moment m) =>
      state = [for (final e in state) e.id == id ? e.copyWith(moments: [m, ...e.moments]) : e];
}

final eventsProvider = NotifierProvider<EventsNotifier, List<CampusEvent>>(EventsNotifier.new);

/// Clubs and circles with group chat.
class ClubsNotifier extends Notifier<List<Club>> {
  @override
  List<Club> build() => Mock.clubs;

  void toggleJoin(String id) => state = [
        for (final c in state) c.id == id ? c.copyWith(joined: !c.joined, members: c.members + (c.joined ? -1 : 1)) : c,
      ];

  void send(String id, String text) => state = [
        for (final c in state) c.id == id ? c.copyWith(messages: [...c.messages, ChatMessage(null, text, 'now')]) : c,
      ];
}

final clubsProvider = NotifierProvider<ClubsNotifier, List<Club>>(ClubsNotifier.new);

/// Passport: people met (by scanning each other's QR) and stamps.
class Passport {
  const Passport({required this.met, required this.extraMet, required this.stamps, this.plansDone = 9});
  final List<Person> met;
  final int extraMet;
  final List<Stamp> stamps;
  final int plansDone;
  int get metCount => met.length + extraMet;
  int get stampCount => stamps.where((s) => s.earned).length + 10;
}

class PassportNotifier extends Notifier<Passport> {
  @override
  Passport build() => Passport(
        met: const [People.omar, People.sara, People.lina, People.yusuf, People.khalid, People.maya],
        extraMet: 32,
        stamps: Mock.stamps,
      );

  /// Simulated QR scan of another student's passport.
  void meet(Person p) {
    if (state.met.any((m) => m.id == p.id)) return;
    state = Passport(met: [p, ...state.met], extraMet: state.extraMet, stamps: state.stamps, plansDone: state.plansDone);
  }

  void earnStamp(String label) => state = Passport(
        met: state.met,
        extraMet: state.extraMet,
        stamps: [for (final s in state.stamps) s.label == label ? Stamp(s.label, s.icon) : s],
        plansDone: state.plansDone,
      );
}

final passportProvider = NotifierProvider<PassportNotifier, Passport>(PassportNotifier.new);

class NotificationsNotifier extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() => Mock.notifications;
  void markAllRead() => state = [
        for (final n in state) AppNotification(n.text, n.ago, avatar: n.avatar, icon: n.icon, today: n.today),
      ];
}

final notificationsProvider = NotifierProvider<NotificationsNotifier, List<AppNotification>>(NotificationsNotifier.new);
final unreadProvider = Provider<int>((ref) => ref.watch(notificationsProvider).where((n) => n.unread).length);

/// Bottom tab index.
class TabNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void go(int i) => state = i;
}

final tabProvider = NotifierProvider<TabNotifier, int>(TabNotifier.new);
