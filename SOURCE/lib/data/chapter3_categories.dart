// Chapter 3 — Your Values. Transcribed from ZYRA/APP/Onboarding/
// SEEKER ONBOARDING QUESTIONS/Questions Chapter 3 Your Values.md (Draft V2,
// 2026-06-28), retaining original IDs. ch4Status per Chapter 3
// Classification — Ch4 Mapping.md (V3 Approved). This is the single
// source of data for both Chapter 3 (About You) and Chapter 4 (Your
// Preferences, auto-derived from every question with ch4Status != none).
// Founder direction on 2026-08-19 reorganises the unchanged bank into 11
// clearer Values groups below. Culture, Language & Location is the twelfth
// compatibility category and comes from Chapter 2 rather than being repeated.
//
// Q26 (Views on Polygamy) has two gender-conditional variants with
// different option lists, per spec — both share id 'ch3_q26'; only one
// is ever visible for a given user (genderVisibility handles this).

import '../models/onboarding_question.dart';

// DR-ZYRA-459, amended 7 Dec 2026: removed from the active bank.
// Existing saved values pass through unchanged and never count as active answers.
const retiredChapter3QuestionIds = <String>{
  'ch3_q10',
  'ch3_q17',
  'ch3_q21',
  'ch3_q27',
  'ch3_q32',
  'ch3_q41',
  'ch3_q42',
  'ch3_q45',
  'ch3_q58',
  'ch3_q59',
  'ch3_q62',
  'ch3_q69',
  'ch3_q76',
  'ch3_q77',
  'ch3_q79',
  'ch3_q80',
  'ch3_q82',
  'ch3_q83',
  'ch3_q88',
  'ch3_q89',
  'ch3_q91',
  'ch3_q92',
  'ch3_q93',
  'ch3_q94',
  'ch3_q96',
  'ch3_q98',
  'ch3_q99',
  'ch3_q100',
  'ch3_q101',
  'ch3_q102',
  'ch3_q103',
  'ch3_q104',
};

const List<OnboardingCategory> _sourceQuestionGroups = [
  OnboardingCategory(
    id: 'family',
    name: 'Family',
    questions: [
      OnboardingQuestion(
        id: 'ch3_q1',
        prompt: "What's your current marriage status?",
        options: [
          'Never married',
          'Separated',
          'Divorced',
          'Annulled',
          'Widowed',
          'Currently married',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q2',
        prompt: 'Do you have any children?',
        options: [
          'No',
          'Yes, living with me',
          'Yes, shared custody',
          'Yes, living elsewhere',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q3',
        prompt: 'Would you like to have children in the future?',
        options: ['Yes', 'No', "I'm open, whatever Allah wills", 'Unsure'],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q4',
        prompt:
            'How involved would you like your parents or family to be during your marriage?',
        options: [
          'Very involved',
          'Some involvement',
          'Only when needed',
          'Minimal involvement',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q5',
        prompt: 'How often do you usually visit your family?',
        options: [
          'Daily',
          'Weekly',
          'Fortnightly',
          'Monthly',
          'Occasionally',
          'Rarely',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q6',
        prompt:
            'Ideally, how close would you like to live to your parents after marriage?',
        options: [
          'Same home',
          'Same neighbourhood',
          'Same city',
          'Same country',
          'No preference',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q7',
        prompt:
            'Do you currently provide financial support to your parents or family?',
        options: ['Yes, regularly', 'Occasionally', 'Not currently'],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q8',
        prompt:
            'If needed, what are your expectations around caring for ageing parents?',
        options: [
          'I expect us both to help',
          'I would mainly take responsibility',
          "I'd support where possible",
          'It depends on the circumstances',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q9',
        prompt: 'Would you expect to live with your in-laws after marriage?',
        options: ['Yes', 'For a short period only', 'Only if necessary', 'No'],
        ch4Status: Ch4Status.required,
      ),
    ],
  ),
  OnboardingCategory(
    id: 'education_finances',
    name: 'Education & Finances',
    questions: [
      OnboardingQuestion(
        id: 'ch3_q11',
        prompt: 'What is your highest completed level of education?',
        options: [
          'No Formal Qualification',
          'Secondary School / GCSE',
          'College / A Levels / Equivalent',
          'Diploma',
          "Bachelor's Degree",
          "Master's Degree",
          'Doctorate (PhD)',
          'Islamic Studies Qualification',
          'Other',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q12',
        prompt: 'Which income range best describes your annual income?',
        options: [
          'Under £20,000',
          '£20,000 – £39,999',
          '£40,000 – £59,999',
          '£60,000 – £79,999',
          '£80,000 – £99,999',
          '£100,000+',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q13',
        prompt: 'How financially prepared do you feel for marriage?',
        options: [
          'Ready now',
          'Mostly ready',
          'Still preparing',
          'Just beginning my journey',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q14',
        prompt: 'Which best describes your savings habits?',
        options: [
          'I save consistently',
          'I save when I can',
          "I'm just starting to save",
          "I'm not currently saving",
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q15',
        prompt: 'How would you describe the way you manage your finances?',
        options: [
          'Very organised',
          'Mostly organised',
          'Fairly relaxed',
          'Improving my financial habits',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q16',
        prompt:
            'Where does your career sit in your plans for the next few years?',
        options: [
          'A top priority',
          'Important, alongside family',
          'Steady work is enough for me',
          'Not a focus right now',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q18',
        prompt: 'Which best describes your view on working after marriage?',
        options: [
          'I plan to continue working',
          "I'd prefer to reduce my working hours",
          "I'd prefer not to work",
          'It depends on our circumstances',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q19',
        prompt: 'Which best reflects your expectations regarding Mahr?',
        options: [
          'Simple and modest',
          'Moderate',
          'Flexible depending on circumstances',
          "I'd rather discuss it together",
        ],
      ),
      OnboardingQuestion(
        id: 'ch3_q20',
        prompt: 'Which best describes your current debt situation?',
        options: [
          'No debt',
          'Mortgage only',
          'Student finance only',
          'Personal debt',
          'Business debt',
          'Multiple types of debt',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q22',
        prompt: 'How would you describe your spending habits?',
        options: [
          'Very careful spender',
          'Balanced spender',
          'Enjoy spending when appropriate',
          'Working on improving my spending habits',
        ],
        ch4Status: Ch4Status.optional,
      ),
    ],
  ),
  OnboardingCategory(
    id: 'marriage_goals',
    name: 'Marriage Goals',
    questions: [
      OnboardingQuestion(
        id: 'ch3_q23',
        prompt: 'When would you ideally like to get married?',
        options: [
          'As soon as possible',
          'Within 6 months',
          'Within 1 year',
          'Within 2 years',
          "I'm flexible",
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        // THE ONLY BRANCH IN THIS FILE, and deliberately so. If someone has
        // said they do not want children, "when would you like to start a
        // family?" is not a question, it is a mistake. Every other rule the
        // 2026-08-05 UX review proposed described follow-up questions that do
        // not exist in this set — see OA-ZYRA-188.
        showIf: ShowIf('ch3_q3', notAnyOf: ['No']),
        id: 'ch3_q24',
        prompt:
            'If Allah blesses you with children, when would you ideally like to start a family?',
        options: [
          'As soon as possible',
          'Within 1 year',
          'Within 2–3 years',
          'After 3 years',
          "I'll decide together with my spouse",
          'If Allah wills',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q25',
        prompt: 'Which type of marriage are you seeking?',
        options: [
          'Monogamous Marriage',
          'Open to Polygamous Marriage',
          'Currently in a Polygamous Marriage',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q26',
        prompt: 'Which statement best reflects your view on polygamy?',
        options: [
          'I only wish to have one wife',
          "I'm open to more than one wife in the future",
          'I already have more than one wife',
          'I am married and looking for another wife',
          "I'm unsure",
        ],
        ch4Status: Ch4Status.required,
        genderVisibility: GenderVisibility.menOnly,
      ),
      OnboardingQuestion(
        id: 'ch3_q26',
        prompt: 'Which statement best reflects your view on polygamy?',
        options: [
          'I would only marry as the only wife',
          'I would consider being a first wife in a future polygamous marriage',
          'I would consider being an additional wife',
          "I'm unsure",
        ],
        ch4Status: Ch4Status.required,
        genderVisibility: GenderVisibility.womenOnly,
      ),
      OnboardingQuestion(
        id: 'ch3_q28',
        prompt: 'Would you be willing to relocate after marriage?',
        options: [
          'Yes, anywhere in the world',
          'Yes, within my country',
          'Only nearby',
          'No, I need to stay where I am',
          'It depends',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q29',
        prompt: 'What are your views on homeschooling children?',
        options: [
          'I would prefer homeschooling',
          'I would prefer mainstream schooling',
          'I would consider either',
          "I haven't thought about it yet",
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q30',
        prompt: 'How often would you like to travel together?',
        options: [
          'Several trips a year',
          'About once a year',
          'Now and then',
          'Rarely, I prefer home',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q31',
        prompt: 'How would you like your marriage journey to progress?',
        options: [
          "I'd like to move quickly if we're compatible",
          'A balanced pace',
          "I'd prefer to take things slowly",
          'It depends on the situation',
        ],
        ch4Status: Ch4Status.optional,
      ),
    ],
  ),
  OnboardingCategory(
    id: 'faith',
    name: 'Faith',
    questions: [
      OnboardingQuestion(
        id: 'ch3_q33',
        prompt: 'How consistently do you perform your five daily prayers?',
        options: [
          'Every prayer, every day',
          'Usually all five prayers',
          'Most days',
          'Occasionally',
          "I'm working towards praying consistently",
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q34',
        prompt: "How often do you read the Qur'an?",
        options: [
          'Daily',
          'Several times a week',
          'Weekly',
          'Occasionally',
          "I'm working towards reading more regularly",
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q35',
        prompt: "How much of the Qur'an have you memorised?",
        options: [
          'None yet',
          "Juz 'Amma (30th Juz)",
          '2–5 Juz',
          '6–10 Juz',
          '11–20 Juz',
          'More than 20 Juz',
          'Hafiz / Hafizah',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q36',
        prompt: 'Do you fast during Ramadan?',
        options: [
          'Every year',
          'Most years',
          'Sometimes',
          'I have valid exemptions',
          "I'm working towards fasting consistently",
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q37',
        prompt: 'Which Sunnah fasts do you usually observe?',
        options: [
          'None',
          'Mondays',
          'Thursdays',
          'White Days (13th, 14th & 15th)',
          'Day of Arafah',
          'Ashura',
          'Six Days of Shawwal',
          "During Sha'ban",
          'Other Sunnah Fasts',
        ],
        selectionType: QuestionSelectionType.multi,
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q38',
        prompt: 'If Zakat is due upon you, do you pay it?',
        options: [
          'Always',
          'Usually',
          'Sometimes',
          "I'm still learning about Zakat",
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q39',
        prompt:
            'How often do you attend the Masjid for congregational prayers?',
        options: [
          'Every prayer, every day',
          'Most daily prayers',
          "Jumu'ah (Friday) only",
          'Occasionally',
          "I'm working towards attending more regularly",
        ],
        ch4Status: Ch4Status.required,
        genderVisibility: GenderVisibility.menOnly,
      ),
      OnboardingQuestion(
        id: 'ch3_q40',
        prompt: 'How often do you give voluntary charity (Sadaqah)?',
        options: [
          'Regularly',
          'Occasionally',
          'Rarely',
          'Whenever I have the opportunity',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q43',
        prompt: 'How do you seek Islamic knowledge?',
        options: [
          'I study regularly with a teacher or course',
          'I learn on my own most weeks',
          'Now and then, through talks and reading',
          "I'd like to start",
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q44',
        prompt: 'How often do you attend Islamic classes or study circles?',
        options: [
          'Weekly',
          'Monthly',
          'Occasionally',
          'Rarely',
          'Not currently',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q46',
        prompt: 'Do you follow a particular Madhhab?',
        options: [
          'Hanafi',
          'Maliki',
          "Shafi'i",
          'Hanbali',
          "Ja'fari",
          "I don't follow one madhhab",
          'I benefit from all recognised madhhabs',
          "I'm still learning",
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q47',
        prompt:
            'Which statement best reflects your approach to interest-based financial products?',
        options: [
          'I completely avoid them',
          'I avoid them whenever possible',
          "I'm currently trying to move away from them",
          "I'm still learning about this topic",
          'I use them when I need to',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q48',
        prompt: 'How would you like your children to learn their deen?',
        options: [
          'Full-time Islamic school',
          'Evening or weekend madrasa',
          'Mainly taught at home',
          'A mix of these',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q49',
        prompt: 'How often do you pray Tahajjud?',
        options: [
          'Regularly',
          'Occasionally',
          'Rarely',
          "I'm working towards it",
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q50',
        prompt: 'How often do you recite your morning and evening Adhkar?',
        options: [
          'Daily',
          'Most days',
          'Occasionally',
          'Rarely',
          "I'm working towards making it a habit",
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q51',
        prompt:
            'Which statement best reflects your views regarding pictures or statues displayed in the home?',
        options: [
          'I avoid both pictures and statues',
          'I avoid statues but accept photographs',
          "I don't mind either",
          "I'm still learning about this topic",
        ],
        ch4Status: Ch4Status.optional,
      ),
    ],
  ),
  OnboardingCategory(
    id: 'lifestyle',
    name: 'Lifestyle',
    questions: [
      OnboardingQuestion(
        id: 'ch3_q52',
        prompt: 'Do you smoke or vape?',
        options: [
          'No',
          'I vape',
          'I smoke',
          'I smoke and vape',
          'I smoke shisha now and then',
          "I'm trying to quit",
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q53',
        prompt: 'Do you drink alcohol?',
        options: [
          'Never',
          'Not any more',
          "I'm trying to stop",
          'Occasionally',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q54',
        prompt: 'Which best describes your diet?',
        options: [
          'I only eat halal food',
          "I avoid pork and alcohol, and eat other meat when halal isn't available",
          "I'm improving in this area",
          "I don't strictly follow halal",
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q55',
        prompt:
            'Which statement best reflects your view on listening to music?',
        options: [
          'I completely avoid music',
          'I mostly avoid music',
          'I listen occasionally',
          'I listen regularly',
          "I'm still learning about this topic",
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q56',
        prompt: 'How physically active are you?',
        options: [
          'Very active',
          'Active',
          'Occasionally active',
          'Rarely active',
          "I'm working on becoming more active",
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q57',
        prompt: 'How do you feel about pets?',
        options: [
          'I enjoy having pets',
          "I'm happy either way",
          "I'd prefer not to have pets",
          'It depends on the type of pet',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q60',
        prompt: 'How do you feel about hosting family and guests?',
        options: [
          'I love hosting',
          "I'm happy to host occasionally",
          'Only for close family',
          "I'd rather keep things private",
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q61',
        prompt: 'Which best describes your personality?',
        options: ['Introvert', 'A mix of both', 'Extrovert'],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q63',
        prompt: 'How do you balance work and family?',
        options: [
          'Family always comes first',
          'Family and career equally',
          'Career is my priority for now',
          'It depends on my stage of life',
        ],
        ch4Status: Ch4Status.optional,
      ),
    ],
  ),
  OnboardingCategory(
    id: 'household_roles',
    name: 'Household Roles & Expectations',
    questions: [
      OnboardingQuestion(
        id: 'ch3_q64',
        prompt:
            'How do you believe household responsibilities, such as cooking and cleaning, should be shared after marriage?',
        options: [
          'Mostly traditional roles',
          'Shared equally',
          'Depends on our work and circumstances',
          "We'll decide together",
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q65',
        prompt: 'Which best reflects your approach to cooking?',
        options: [
          'I enjoy cooking regularly',
          "I don't mind cooking",
          "I'd prefer to share cooking responsibilities",
          "I'd rather cook only occasionally",
          'It depends on our circumstances',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q66',
        prompt: 'How should household cleaning be managed?',
        options: [
          'Shared equally',
          'Mostly by me',
          'Mostly by my spouse',
          'Whoever has more time',
          'We would consider hiring help if possible',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q67',
        prompt:
            'Who do you believe should primarily provide financially for the household?',
        options: [
          'Husband',
          'Mostly husband, but both may contribute',
          'Shared responsibility',
          'Depends on our circumstances',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q68',
        prompt: 'How would you prefer household finances to be managed?',
        options: [
          'Completely shared finances',
          'Mostly shared with some personal finances',
          'Mostly separate finances',
          "We'd decide together after marriage",
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q70',
        prompt: 'How should important household decisions be made?',
        options: [
          'Husband leads after discussion',
          'Joint decision every time',
          'Depends on the decision',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q71',
        prompt: 'Which type of home environment do you prefer?',
        options: [
          'Quiet and peaceful',
          'Family-centred and lively',
          'Frequently hosting guests',
          'A balance of both',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q72',
        prompt: 'How structured do you like your daily home routine to be?',
        options: [
          'Highly structured',
          'Fairly organised',
          'Flexible',
          'I prefer not to follow a routine',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q73',
        prompt: 'How much time on your own do you need in a marriage?',
        options: [
          'Some every day',
          'A few hours a week',
          'Now and then',
          'Very little, I prefer being together',
        ],
        ch4Status: Ch4Status.optional,
      ),
    ],
  ),
  OnboardingCategory(
    id: 'communication',
    name: 'Communication & Emotional Intelligence',
    questions: [
      OnboardingQuestion(
        id: 'ch3_q74',
        prompt: 'Which best describes your communication style?',
        options: [
          'Open and direct',
          'Calm and thoughtful',
          "Quiet until I'm comfortable",
          'It depends on the situation',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q75',
        prompt: 'When disagreements happen, what usually describes you best?',
        options: [
          'I like to sort it out straight away',
          'I need time to think first',
          'It depends on the situation',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q78',
        prompt: 'How do you prefer to make important life decisions?',
        options: [
          'After discussing everything together',
          'I like taking the lead after discussion',
          'I prefer my spouse to lead after discussion',
          'It depends on the situation',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q81',
        prompt:
            'If your marriage faced significant challenges, what would you be most open to?',
        options: [
          'Islamic mediation',
          'Professional marriage counselling',
          'Family mediation',
          'A combination depending on the situation',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q84',
        prompt: 'How often would you want time together, just the two of you?',
        options: [
          'Every day',
          'A few times a week',
          'Once a week',
          'Whenever life allows',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q85',
        prompt: 'How private would you like your marriage to be?',
        options: [
          'Completely private',
          'Mostly private',
          'Comfortable sharing major milestones',
          'Fairly open with close family and friends',
        ],
        ch4Status: Ch4Status.required,
      ),
    ],
  ),
  OnboardingCategory(
    id: 'technology',
    name: 'Technology & Digital Lifestyle',
    questions: [
      OnboardingQuestion(
        id: 'ch3_q86',
        prompt: 'Which best describes your use of social media?',
        options: [
          "I don't use social media",
          'Private accounts for family and friends only',
          'Active but mostly private',
          'Public and regularly active',
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q87',
        prompt:
            'How comfortable are you sharing your marriage or family life on social media?',
        options: [
          'I prefer to keep everything private',
          'I am happy sharing major milestones only',
          'Occasionally sharing is fine',
          'I am comfortable sharing regularly',
        ],
        ch4Status: Ch4Status.required,
      ),
      OnboardingQuestion(
        id: 'ch3_q90',
        prompt: 'How strict would you like phone rules to be at home?',
        options: [
          'Phones away at set times',
          'A few simple rules',
          'Only if it gets out of hand',
          'No rules needed',
        ],
        ch4Status: Ch4Status.optional,
      ),
    ],
  ),
  OnboardingCategory(
    id: 'health',
    name: 'Health & Well-being',
    questions: [
      OnboardingQuestion(
        id: 'ch3_q95',
        prompt: 'How important is maintaining your physical health?',
        options: [
          'Extremely important',
          'Very important',
          'Moderately important',
          "I'm trying to make it more important",
        ],
        ch4Status: Ch4Status.optional,
      ),
      OnboardingQuestion(
        id: 'ch3_q97',
        prompt: 'Do you have any dietary requirements?',
        options: [
          'None',
          'Vegetarian',
          'Vegan',
          'Gluten Free',
          'Dairy Free',
          'Nut Allergy',
          'Seafood Allergy',
          'Other Food Allergy',
        ],
        selectionType: QuestionSelectionType.multi,
        ch4Status: Ch4Status.optional,
      ),
    ],
  ),
];

List<OnboardingQuestion> _questions(List<String> ids) => [
  for (final group in _sourceQuestionGroups)
    for (final question in group.questions)
      if (ids.contains(question.id)) question,
];

/// Founder-approved presentation order for Your Values.
///
/// Question IDs, options and preference classifications remain unchanged, so
/// existing stored answers and the server's dynamic scoring loop continue to
/// understand them. Only the human-facing grouping has changed.
final List<OnboardingCategory> chapter3Categories = [
  OnboardingCategory(
    id: 'deen_practice',
    name: 'Deen & Islamic Practice',
    questions: _questions([
      'ch3_q33',
      'ch3_q34',
      'ch3_q35',
      'ch3_q36',
      'ch3_q37',
      'ch3_q38',
      'ch3_q39',
      'ch3_q40',
      'ch3_q43',
      'ch3_q44',
      'ch3_q46',
      'ch3_q49',
      'ch3_q50',
      'ch3_q51',
    ]),
  ),
  OnboardingCategory(
    id: 'marriage_intentions',
    name: 'Marriage Intentions & Structure',
    questions: _questions([
      'ch3_q1',
      'ch3_q23',
      'ch3_q25',
      'ch3_q26',
      'ch3_q28',
      'ch3_q31',
    ]),
  ),
  OnboardingCategory(
    id: 'children_parenting',
    name: 'Children & Parenting',
    questions: _questions([
      'ch3_q2',
      'ch3_q3',
      'ch3_q24',
      'ch3_q29',
      'ch3_q48',
    ]),
  ),
  OnboardingCategory(
    id: 'family_in_laws',
    name: 'Family & In-Laws',
    questions: _questions([
      'ch3_q4',
      'ch3_q5',
      'ch3_q6',
      'ch3_q7',
      'ch3_q8',
      'ch3_q9',
    ]),
  ),
  OnboardingCategory(
    id: 'finances_provision',
    name: 'Finances & Provision',
    questions: _questions([
      'ch3_q12',
      'ch3_q13',
      'ch3_q14',
      'ch3_q15',
      'ch3_q19',
      'ch3_q20',
      'ch3_q22',
      'ch3_q47',
      'ch3_q67',
      'ch3_q68',
    ]),
  ),
  OnboardingCategory(
    id: 'education_career',
    name: 'Education, Career & Work',
    questions: _questions(['ch3_q11', 'ch3_q16', 'ch3_q18', 'ch3_q63']),
  ),
  OnboardingCategory(
    id: 'home_roles',
    name: 'Home Life & Household Roles',
    questions: _questions([
      'ch3_q64',
      'ch3_q65',
      'ch3_q66',
      'ch3_q70',
      'ch3_q71',
      'ch3_q72',
      'ch3_q73',
    ]),
  ),
  OnboardingCategory(
    id: 'communication_conflict',
    name: 'Communication & Conflict',
    questions: _questions(['ch3_q74', 'ch3_q75', 'ch3_q78', 'ch3_q81']),
  ),
  OnboardingCategory(
    id: 'personality_connection',
    name: 'Personality & Connection',
    questions: _questions(['ch3_q61', 'ch3_q84']),
  ),
  OnboardingCategory(
    id: 'lifestyle_wellbeing',
    name: 'Lifestyle, Health & Well-being',
    questions: _questions([
      'ch3_q30',
      'ch3_q52',
      'ch3_q53',
      'ch3_q54',
      'ch3_q55',
      'ch3_q56',
      'ch3_q57',
      'ch3_q60',
      'ch3_q95',
      'ch3_q97',
    ]),
  ),
  OnboardingCategory(
    id: 'digital_boundaries',
    name: 'Digital Life, Privacy & Boundaries',
    questions: _questions(['ch3_q85', 'ch3_q86', 'ch3_q87', 'ch3_q90']),
  ),
];
