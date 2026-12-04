// LOCK 53 (DOC-ZYRA-0588): exact fixed-V518 question and sample copy.
// Preview data only; the storage-compatible IDs retain journey_questions.dart.

class ZyraInsideQuestion {
  const ZyraInsideQuestion({
    required this.id,
    required this.topic,
    required this.text,
    required this.mySample,
    required this.peerSample,
  });

  final String id;
  final String topic;
  final String text;
  final String mySample;
  final String peerSample;

  String questionText({String child = 'daughter'}) =>
      text.replaceAll('{c}', child);
}

abstract final class ZyraInsideContent {
  static List<ZyraInsideQuestion> questions(int stage) => switch (stage) {
    4 => _faith,
    5 => _building,
    6 => _navigating,
    7 => _family,
    _ => const <ZyraInsideQuestion>[],
  };

  static String guidingPrompt(int stage) => switch (stage) {
    4 => 'Are we fundamentally compatible?',
    5 => 'Could we realistically build a life together?',
    6 => 'Can we navigate life together?',
    7 => 'Can our families come together?',
    _ => '',
  };

  static String nextStageName(int stage) => switch (stage) {
    4 => 'Building a Life',
    5 => 'Navigating Life',
    6 => 'Family Compatibility',
    7 => 'Open Conversation',
    _ => '',
  };

  static const List<ZyraInsideQuestion> _faith = [
    ZyraInsideQuestion(
      id: 'p1_q1',
      topic: 'Faith in daily life',
      text:
          'How would you describe your relationship with your faith day to day?',
      mySample:
          'It is the centre of my day. I try to keep my prayers on time and let it shape how I treat people.',
      peerSample:
          'Steady and personal. My faith is where I turn first, in good times and hard ones.',
    ),
    ZyraInsideQuestion(
      id: 'p1_q2',
      topic: 'Prayer and worship',
      text:
          'What does practising Islam look like in your daily routine — prayer, worship, and beyond?',
      mySample:
          'Five prayers, Qur’an after Fajr when I can, and Jumu’ah at the mosque every week.',
      peerSample:
          'I pray five times a day, read Qur’an most evenings, and fast on Mondays when I am able.',
    ),
    ZyraInsideQuestion(
      id: 'p1_q3',
      topic: 'Intentions for marriage',
      text: 'What is drawing you to marriage at this point in your life?',
      mySample:
          'I feel ready to build a home and share my life, with both our families’ blessing.',
      peerSample:
          'I want a companionship built on faith, and I feel settled enough to give it properly.',
    ),
    ZyraInsideQuestion(
      id: 'p1_q4',
      topic: 'Core values',
      text:
          'What are two or three core values you would never compromise on in a marriage?',
      mySample: 'Honesty, mercy, and keeping family ties.',
      peerSample:
          'Honesty, kindness, and putting Allah first in our decisions.',
    ),
    ZyraInsideQuestion(
      id: 'p1_q5',
      topic: 'Non-negotiables',
      text:
          'Is there anything you consider a non-negotiable when choosing a spouse?',
      mySample: 'Prayer, and honesty even when it is uncomfortable.',
      peerSample: 'Someone who prays, and who treats his parents well.',
    ),
    ZyraInsideQuestion(
      id: 'p1_q6',
      topic: 'Daily routine',
      text: 'What does a typical weekday look like for you right now?',
      mySample:
          'Work from nine to six, the gym twice a week, and evenings with my family.',
      peerSample:
          'Teaching until four, then family, reading, and a walk most evenings.',
    ),
    ZyraInsideQuestion(
      id: 'p1_q7',
      topic: 'Personality',
      text: 'How would people close to you describe your personality?',
      mySample: 'Calm and dependable. A little quiet until I know you.',
      peerSample: 'Warm, organised, and quick to laugh.',
    ),
    ZyraInsideQuestion(
      id: 'p1_q8',
      topic: 'Family influence',
      text: 'What role does your family play in your day-to-day decisions?',
      mySample:
          'I ask my father’s advice on big decisions, and decide with him, not around him.',
      peerSample:
          'My parents are my first counsel. I value their view, and I make my own choice.',
    ),
  ];

  static const List<ZyraInsideQuestion> _building = [
    ZyraInsideQuestion(
      id: 'p2_q1',
      topic: 'Children',
      text:
          'How do you feel about having children, and if so, roughly how many and when?',
      mySample:
          'I would love children, in sha Allah. Two or three, starting within the first few years.',
      peerSample:
          'I hope for children, perhaps two or three, when we are settled and ready together.',
    ),
    ZyraInsideQuestion(
      id: 'p2_q2',
      topic: 'Career ambitions',
      text: 'What are your career ambitions over the next five to ten years?',
      mySample:
          'To lead a small team at work and, one day, start something of my own.',
      peerSample:
          'To keep teaching and train as a head of year, with time for my own studies.',
    ),
    ZyraInsideQuestion(
      id: 'p2_q3',
      topic: 'Finances',
      text:
          'What are your expectations around finances — earning, saving, and spending — in a marriage?',
      mySample:
          'I see providing as my duty. We plan together, save each month and stay clear of debt.',
      peerSample:
          'Open about money, a shared plan, and saving before spending on things we do not need.',
    ),
    ZyraInsideQuestion(
      id: 'p2_q4',
      topic: 'Where you would live',
      text:
          'Where would you want to live, and how do you feel about living near or with extended family?',
      mySample:
          'Near my parents in London, in our own home, close enough to visit every week.',
      peerSample:
          'In our own home, ideally not far from both families. I am open on the city.',
    ),
    ZyraInsideQuestion(
      id: 'p2_q5',
      topic: 'Sharing the home',
      text:
          'How do you picture household responsibilities being shared between spouses?',
      mySample:
          'Shared by what each of us does well, and both of us helping when life gets busy.',
      peerSample:
          'Fairly shared, talked about openly, and adjusted when one of us has more on.',
    ),
    ZyraInsideQuestion(
      id: 'p2_q6',
      topic: 'Work and home life',
      text:
          'How do you currently balance work with the rest of your life, and how do you want that to look in marriage?',
      mySample:
          'I keep evenings for family and work late only when it matters. I want home to come first.',
      peerSample:
          'I finish at four and protect my evenings. In marriage I want time together every day.',
    ),
    ZyraInsideQuestion(
      id: 'p2_q7',
      topic: 'Working after marriage',
      text:
          'Would you expect your spouse to work outside the home, and does that depend on circumstances?',
      mySample:
          'That is her choice. I will support whatever she decides, especially once we have children.',
      peerSample:
          'I would like to keep teaching, at least part time, and decide together as things change.',
    ),
  ];

  static const List<ZyraInsideQuestion> _navigating = [
    ZyraInsideQuestion(
      id: 'p3_q1',
      topic: 'Handling disagreement',
      text:
          'When you disagree with someone close to you, how do you usually handle it?',
      mySample:
          'I take a moment, then talk it through calmly. I do not like leaving things unsaid.',
      peerSample:
          'I listen first and say my side once I understand theirs. I would rather resolve it the same day.',
    ),
    ZyraInsideQuestion(
      id: 'p3_q2',
      topic: 'Communication',
      text:
          'How would you describe your communication style, especially during a difficult conversation?',
      mySample:
          'Direct but gentle. I say what I mean and try to keep my voice low.',
      peerSample:
          'Honest and careful with words. I ask questions before I decide what someone meant.',
    ),
    ZyraInsideQuestion(
      id: 'p3_q3',
      topic: 'Family expectations',
      text:
          'What expectations do you think your family will have of your spouse?',
      mySample:
          'That she is treated as a daughter, visits often and is part of family events.',
      peerSample:
          'That he is close to my parents, honest with them, and makes time for family.',
    ),
    ZyraInsideQuestion(
      id: 'p3_q4',
      topic: 'The long term',
      text:
          'Where do you see yourself, personally and spiritually, in ten years?',
      mySample:
          'Settled with a family, closer to my deen, and helping run a project in our community.',
      peerSample:
          'Raising a family, stronger in my faith, and mentoring younger teachers.',
    ),
    ZyraInsideQuestion(
      id: 'p3_q5',
      topic: 'Health',
      text:
          'Is there anything about your health, past or present, that you feel is important for a future spouse to understand?',
      mySample:
          'Nothing serious. I had a knee operation a few years ago and keep it strong with exercise.',
      peerSample: 'I have mild asthma, well controlled. Nothing else to share.',
    ),
    ZyraInsideQuestion(
      id: 'p3_q6',
      topic: 'Facing hardship',
      text:
          'Can you describe a difficult period in your life and how you got through it?',
      mySample:
          'When my grandfather passed. Prayer, my family and keeping busy carried me through.',
      peerSample:
          'My first year teaching was very hard. My mother’s advice and patience got me through it.',
    ),
    ZyraInsideQuestion(
      id: 'p3_q7',
      topic: 'Personal growth',
      text:
          'What is something you are actively working to improve about yourself?',
      mySample: 'Patience, and saying what I feel instead of keeping it in.',
      peerSample: 'Saying no when I am stretched too thin.',
    ),
  ];

  static const List<ZyraInsideQuestion> _family = [
    ZyraInsideQuestion(
      id: 'fam_wts_q1',
      topic: 'Why you want to marry',
      text: 'Why do you want to marry?',
      mySample:
          'To complete half my deen, and build a home with someone I can grow with.',
      peerSample:
          'I want a home built on faith and kindness, and I feel ready to give it my best.',
    ),
    ZyraInsideQuestion(
      id: 'fam_wts_q2',
      topic: 'Your intentions',
      text: 'What are your long-term intentions with my {c}?',
      mySample:
          'To marry her, look after her, and build a family with her for life, in sha Allah.',
      peerSample:
          'To be a true partner to him, and build a lasting, happy home together.',
    ),
    ZyraInsideQuestion(
      id: 'fam_wts_q3',
      topic: 'Providing for a family',
      text: 'How will you support a family, financially and otherwise?',
      mySample:
          'With a steady job and savings, and by being present, patient and involved at home.',
      peerSample:
          'I will keep teaching for now, and bring care, planning and patience to our home.',
    ),
    ZyraInsideQuestion(
      id: 'fam_wts_q4',
      topic: 'Involving family',
      text: 'How do you plan to involve our family in your life together?',
      mySample:
          'Regular visits, Eid together, and asking your advice on the big decisions.',
      peerSample:
          'Visiting often, and keeping both families close in every celebration.',
    ),
  ];

  // V518 order: the other Main Guardian’s answer, then your Main Guardian’s.

  static const List<ZyraInsideQuestion> familyResponses = [
    ZyraInsideQuestion(
      id: 'fam_stw_q1',
      topic: 'Expectations for the marriage',
      text: 'What are your expectations for this marriage?',
      mySample:
          'That you are kind to each other, keep your prayers, and come to us when you need help.',
      peerSample:
          'Honesty, patience and respect on both sides, and a home where Allah is remembered.',
    ),
    ZyraInsideQuestion(
      id: 'fam_stw_q2',
      topic: 'How involved the family will be',
      text: 'How involved would you like to be in your life together?',
      mySample: 'Close, but never in the way. We are here whenever you ask.',
      peerSample:
          'Near enough to help and visit often. The decisions stay yours.',
    ),
    ZyraInsideQuestion(
      id: 'fam_stw_q3',
      topic: 'Their hopes for you',
      text: 'What are your hopes for your {c} in this marriage?',
      mySample:
          'That she is happy and respected, and keeps growing in her deen and her work.',
      peerSample:
          'That he becomes a good husband and father, and stays close to his deen.',
    ),
    ZyraInsideQuestion(
      id: 'fam_stw_q4',
      topic: 'Understanding each other’s families',
      text:
          'Is there anything about our family you would like to understand better before we go further?',
      mySample:
          'How your family marks Eid and family occasions, so we can plan them together.',
      peerSample:
          'A little more about Aisha’s grandparents, whom we hope to meet soon.',
    ),
  ];
}
