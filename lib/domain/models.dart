import 'package:flutter/widgets.dart';

/// Domain models for the campus app. Everything is in-memory mock data in this POC.
class Person {
  const Person(this.id, this.name, this.major, this.avatar, {this.nameAr});
  final String id;
  final String name;
  final String major;
  final String avatar;
  final String? nameAr;
  String get first => name.split(' ').first;
}

class PollOption {
  const PollOption(this.label, this.votes, {this.labelAr});
  final String label;
  final String? labelAr;
  final int votes;
  PollOption vote() => PollOption(label, votes + 1, labelAr: labelAr);
}

class Poll {
  const Poll({required this.question, required this.options, this.questionAr, this.myVote});
  final String question;
  final String? questionAr;
  final List<PollOption> options;
  final int? myVote;
  int get total => options.fold(0, (a, o) => a + o.votes);
}

class Post {
  const Post({
    required this.id,
    required this.author,
    required this.ago,
    required this.text,
    this.textAr,
    this.image,
    required this.same,
    this.comments = 0,
    this.saidSame = false,
  });
  final String id;
  final Person author;
  final String ago;
  final String text;
  final String? textAr;
  final String? image;
  final int same;
  final int comments;
  final bool saidSame;

  Post toggleSame() => Post(
        id: id, author: author, ago: ago, text: text, textAr: textAr, image: image,
        same: saidSame ? same - 1 : same + 1, comments: comments, saidSame: !saidSame,
      );
}

enum PlanCategory { study, food, sports, games, walk }

class Moment {
  const Moment(this.image, this.by, {this.clipSeconds});
  final String image;
  final Person by;
  final int? clipSeconds;
}

/// A hangout: a small plan any student can create and join.
class Plan {
  const Plan({
    required this.id,
    required this.title,
    required this.place,
    required this.time,
    required this.category,
    required this.cover,
    required this.host,
    required this.going,
    required this.spots,
    this.moments = const [],
    this.joined = false,
    this.when = PlanWhen.today,
  });
  final String id;
  final String title;
  final String place;
  final String time;
  final PlanCategory category;
  final String cover;
  final Person host;
  final List<Person> going;
  final int spots;
  final List<Moment> moments;
  final bool joined;
  final PlanWhen when;

  int get left => spots - going.length;

  Plan copyWith({List<Person>? going, List<Moment>? moments, bool? joined}) => Plan(
        id: id, title: title, place: place, time: time, category: category, cover: cover, host: host,
        going: going ?? this.going, spots: spots, moments: moments ?? this.moments,
        joined: joined ?? this.joined, when: when,
      );
}

enum PlanWhen { today, week }

class CampusEvent {
  const CampusEvent({
    required this.id,
    required this.title,
    required this.when,
    required this.place,
    required this.cover,
    required this.ticketId,
    this.hasTicket = false,
    this.checkedIn = false,
    this.moments = const [],
    this.contributors = 19,
  });
  final String id;
  final String title;
  final String when;
  final String place;
  final String cover;
  final String ticketId;
  final bool hasTicket;
  final bool checkedIn;
  final List<Moment> moments;
  final int contributors;

  CampusEvent copyWith({bool? hasTicket, bool? checkedIn, List<Moment>? moments}) => CampusEvent(
        id: id, title: title, when: when, place: place, cover: cover, ticketId: ticketId,
        hasTicket: hasTicket ?? this.hasTicket, checkedIn: checkedIn ?? this.checkedIn,
        moments: moments ?? this.moments, contributors: contributors,
      );
}

class ChatMessage {
  const ChatMessage(this.from, this.text, this.time, {this.poll});
  final Person? from; // null = me
  final String text;
  final String time;
  final Poll? poll;
}

class Club {
  const Club({
    required this.id,
    required this.name,
    required this.members,
    required this.image,
    required this.blurb,
    this.joined = false,
    this.isCircle = false,
    this.newCount = 0,
    this.pinned,
    this.messages = const [],
    this.online = 0,
  });
  final String id;
  final String name;
  final int members;
  final String image;
  final String blurb;
  final bool joined;
  final bool isCircle;
  final int newCount;
  final String? pinned;
  final List<ChatMessage> messages;
  final int online;

  Club copyWith({bool? joined, List<ChatMessage>? messages, int? members}) => Club(
        id: id, name: name, members: members ?? this.members, image: image, blurb: blurb,
        joined: joined ?? this.joined, isCircle: isCircle, newCount: newCount, pinned: pinned,
        messages: messages ?? this.messages, online: online,
      );
}

class Stamp {
  const Stamp(this.label, this.icon, {this.earned = true});
  final String label;
  final IconData icon;
  final bool earned;
}

class AppNotification {
  const AppNotification(this.text, this.ago, {this.avatar, this.icon, this.unread = false, this.today = true});
  final String text;
  final String ago;
  final String? avatar;
  final IconData? icon;
  final bool unread;
  final bool today;
}

/// A place on the campus map. Pins are only ever places and plans, never people.
class MapPlace {
  const MapPlace(this.id, this.name, this.x, this.y, {this.planId, this.eventId, this.kind = PinKind.place});
  final String id;
  final String name;
  final double x; // 0..1 of map width
  final double y; // 0..1 of map height
  final String? planId;
  final String? eventId;
  final PinKind kind;
}

enum PinKind { place, plan, event }
