import 'package:flutter/material.dart';

import '../domain/models.dart';

const _img = 'assets/images';

class People {
  static const noor = Person('noor', 'Noor Haddad', 'Computer Science, Year 3', '$_img/avatar-noor.jpg', nameAr: 'نور حداد');
  static const omar = Person('omar', 'Omar Saleh', 'Engineering', '$_img/avatar-omar.jpg', nameAr: 'عمر صالح');
  static const lina = Person('lina', 'Lina Farouk', 'Design', '$_img/avatar-lina.jpg', nameAr: 'لينا فاروق');
  static const yusuf = Person('yusuf', 'Yusuf Rahman', 'Business', '$_img/avatar-yusuf.jpg');
  static const maya = Person('maya', 'Maya Chen', 'Architecture', '$_img/avatar-maya.jpg');
  static const khalid = Person('khalid', 'Khalid Mansour', 'Law', '$_img/avatar-khalid.jpg');
  static const sara = Person('sara', 'Sara Idris', 'Medicine', '$_img/avatar-sara.jpg');
  static const adam = Person('adam', 'Adam Nasser', 'Physics', '$_img/avatar-adam.jpg');
}

class Mock {
  static const poll = Poll(
    question: 'Which library floor is the quietest right now?',
    questionAr: 'أي طابق في المكتبة الأهدأ الآن؟',
    options: [
      PollOption('Floor 3', 143, labelAr: 'الطابق ٣'),
      PollOption('Floor 1', 97, labelAr: 'الطابق ١'),
      PollOption('Basement', 72, labelAr: 'الطابق السفلي'),
    ],
  );

  static const posts = [
    Post(
      id: 'p1', author: People.omar, ago: '12 min', comments: 12, same: 84,
      text: 'Free coffee at the Student Center until 2 pm, bring your own cup',
      textAr: 'قهوة مجانية في مركز الطلاب حتى الساعة ٢، أحضر كوبك',
      image: '$_img/post-coffee.jpg',
    ),
    Post(
      id: 'p2', author: People.lina, ago: '25 min', comments: 8, same: 41,
      text: 'Anyone else stuck on the 4 pm shuttle?',
      textAr: 'هل علق أحد في حافلة الساعة ٤؟',
    ),
    Post(
      id: 'p3', author: People.khalid, ago: '40 min', comments: 5, same: 19,
      text: 'Debate practice is open to first years this Thursday, Room 210.',
      textAr: 'تدريب المناظرة مفتوح لطلاب السنة الأولى يوم الخميس، القاعة ٢١٠.',
    ),
  ];

  static const plans = [
    Plan(
      id: 'padel', title: 'Padel doubles, need 2 more', place: 'Sports Hall, court 2', time: 'Today, 8:00 pm',
      category: PlanCategory.sports, cover: '$_img/plan-padel.jpg', host: People.yusuf,
      going: [People.yusuf, People.omar, People.maya, People.khalid], spots: 6,
      moments: [
        Moment('$_img/plan-padel.jpg', People.yusuf),
        Moment('$_img/moment-lanterns.jpg', People.maya, clipSeconds: 9),
      ],
    ),
    Plan(
      id: 'karak', title: 'Karak and study session', place: 'Library cafe', time: 'Today, 5:30 pm',
      category: PlanCategory.study, cover: '$_img/plan-karak.jpg', host: People.sara,
      going: [People.sara, People.adam, People.lina, People.omar], spots: 6,
    ),
    Plan(
      id: 'walk', title: 'Sunset walk on the waterfront path', place: 'Waterfront gate', time: 'Today, 6:15 pm',
      category: PlanCategory.walk, cover: '$_img/plan-waterfront.jpg', host: People.maya,
      going: [People.maya, People.lina, People.sara, People.adam, People.khalid, People.yusuf, People.omar], spots: 10,
    ),
    Plan(
      id: 'games', title: 'Board games night', place: 'Student Center room 104', time: 'Thu, 9:00 pm',
      category: PlanCategory.games, cover: '$_img/plan-boardgames.jpg', host: People.adam,
      going: [People.adam, People.khalid, People.lina], spots: 6, when: PlanWhen.week,
    ),
  ];

  static const events = [
    CampusEvent(
      id: 'fair', title: 'Spring Food Fair', when: 'Thu 14 May, 6:00 pm', place: 'Main Quad',
      cover: '$_img/event-foodfair.jpg', ticketId: 'HW-2026-04817', hasTicket: true,
      moments: [
        Moment('$_img/event-foodfair.jpg', People.noor, clipSeconds: 12),
        Moment('$_img/moment-dessert.jpg', People.yusuf),
        Moment('$_img/welcome-hero.jpg', People.omar),
        Moment('$_img/moment-grill.jpg', People.noor, clipSeconds: 9),
        Moment('$_img/moment-lanterns.jpg', People.lina),
        Moment('$_img/camera-cafe.jpg', People.maya),
      ],
    ),
    CampusEvent(
      id: 'debate', title: 'Debate night: Freshers cup', when: 'Thu 14 May, 7:30 pm', place: 'Auditorium B',
      cover: '$_img/club-debate.jpg', ticketId: 'HW-2026-05120', contributors: 4,
    ),
  ];

  static final clubs = [
    const Club(id: 'cs3', name: 'CS Year 3', members: 24, image: '$_img/club-robotics.jpg', blurb: 'Your class circle', joined: true, isCircle: true, newCount: 3),
    const Club(id: 'runners', name: 'Morning runners', members: 11, image: '$_img/plan-waterfront.jpg', blurb: '6:30 am, South Oval', joined: true, isCircle: true),
    Club(
      id: 'debate', name: 'Debate Society', members: 186, image: '$_img/club-debate.jpg', online: 12, joined: true,
      blurb: 'Parliamentary debate and weekly campus forums.',
      pinned: 'Practice moved to Room 210 on Thursday',
      messages: [
        const ChatMessage(People.khalid, 'Who has the motion for Thursday?', '3:24 pm'),
        const ChatMessage(People.sara, 'This house would ban homework, I will send the brief', '3:26 pm'),
        const ChatMessage(null, 'I can be first speaker', '3:28 pm'),
        ChatMessage(People.khalid, 'Pizza after practice?', '3:30 pm',
            poll: const Poll(question: 'Pizza after practice?', options: [PollOption('Yes', 14), PollOption('No', 2)])),
      ],
    ),
    const Club(id: 'photo', name: 'Photography Club', members: 142, image: '$_img/club-photography.jpg', blurb: 'Meets Tuesdays'),
    const Club(id: 'robotics', name: 'Robotics Lab', members: 98, image: '$_img/club-robotics.jpg', blurb: 'Engineering Hub'),
    const Club(id: 'volunteer', name: 'Volunteer Network', members: 230, image: '$_img/club-volunteer.jpg', blurb: 'Community outreach'),
  ];

  static final stamps = [
    Stamp('First hangout', Icons.handshake_outlined),
    Stamp('Food Fair 2026', Icons.restaurant_outlined),
    Stamp('Early bird', Icons.wb_sunny_outlined),
    Stamp('Club founder', Icons.workspace_premium_outlined),
    Stamp('Debate night', Icons.record_voice_over_outlined, earned: false),
    Stamp('Explorer', Icons.explore_outlined, earned: false),
  ];

  static final notifications = [
    AppNotification('Yusuf accepted you into Padel doubles', '2 min', avatar: People.yusuf.avatar, unread: true),
    AppNotification('Spring Food Fair starts in 1 hour, your ticket is ready', '48 min', icon: Icons.confirmation_number_outlined, unread: true),
    AppNotification('84 people said Same to your post', '1 h', icon: Icons.join_inner, unread: true),
    AppNotification('Debate Society: practice moved to Room 210', 'Yesterday', avatar: '$_img/club-debate.jpg', today: false),
    AppNotification('You earned the Early bird stamp', 'Yesterday', icon: Icons.wb_sunny_outlined, today: false),
  ];

  static const places = [
    MapPlace('library', 'Library cafe', 0.30, 0.30, planId: 'karak', kind: PinKind.plan),
    MapPlace('sports', 'Sports Hall', 0.70, 0.42, planId: 'padel', kind: PinKind.plan),
    MapPlace('quad', 'Main Quad', 0.52, 0.60, eventId: 'fair', kind: PinKind.event),
    MapPlace('center', 'Student Center', 0.26, 0.70),
  ];
}
