/// English and Arabic UI copy. Arabic switches the whole app to right-to-left.
enum Lang { en, ar }

class S {
  const S(this.lang);
  final Lang lang;
  bool get ar => lang == Lang.ar;

  String t(String key) => (ar ? _ar[key] : _en[key]) ?? _en[key] ?? key;

  static const _en = <String, String>{
    'appName': 'Hallway',
    'welcomeHeadline': 'See what is happening on campus right now',
    'welcomeSub': 'Meet people in real life, not just online.',
    'getStarted': 'Get started',
    'haveAccount': 'I already have an account',
    'joinCampus': 'Join your campus',
    'joinSub': 'Only students with a university email can join.',
    'uniEmail': 'University email',
    'verifiedDomain': 'Coastline University, verified domain',
    'verificationCode': 'Verification code',
    'codeSent': 'Code sent, expires in 04:52',
    'verifyContinue': 'Verify and continue',
    'guidelines': 'By continuing you accept the Community Guidelines',
    'yourProfile': 'Your profile',
    'name': 'Name',
    'major': 'Major',
    'year': 'Year',
    'interests': 'Interests',
    'finish': 'Finish',
    'pulse': 'Pulse',
    'plans': 'Plans',
    'map': 'Map',
    'clubs': 'Clubs',
    'passport': 'Passport',
    'liveOnCampus': 'Live, 1,284 on campus',
    'same': 'Same',
    'votes': '312 votes, 18 min left',
    'hangouts': 'Hangouts',
    'events': 'Events',
    'today': 'Today',
    'thisWeek': 'This week',
    'join': 'Join',
    'joined': 'Joined',
    'spotsLeft': 'spots left',
    'noPlans': 'No plans yet today',
    'noPlansSub': 'Start one, small plans fill up fast.',
    'createHangout': 'Create a hangout',
    'newPost': 'New post',
  };

  static const _ar = <String, String>{
    'appName': 'هول واي',
    'welcomeHeadline': 'شاهد ما يحدث في الحرم الآن',
    'welcomeSub': 'تعرّف على الناس في الواقع، لا عبر الشاشة فقط.',
    'getStarted': 'ابدأ',
    'haveAccount': 'لدي حساب بالفعل',
    'pulse': 'النبض',
    'plans': 'الخطط',
    'map': 'الخريطة',
    'clubs': 'الأندية',
    'passport': 'الجواز',
    'liveOnCampus': 'مباشر، ١٬٢٨٤ في الحرم',
    'same': 'مثلي',
    'votes': '٣١٢ صوتا، باقي ١٨ دقيقة',
    'hangouts': 'اللقاءات',
    'events': 'الفعاليات',
    'today': 'اليوم',
    'thisWeek': 'هذا الأسبوع',
    'join': 'انضم',
    'joined': 'منضم',
    'spotsLeft': 'أماكن متبقية',
    'noPlans': 'لا توجد خطط اليوم',
    'noPlansSub': 'ابدأ واحدة، الخطط الصغيرة تمتلئ بسرعة.',
    'createHangout': 'أنشئ لقاء',
    'newPost': 'منشور جديد',
  };
}
