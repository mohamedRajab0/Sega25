import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en', ''),
    Locale('ar', ''),
  ];

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // Main Menu
      'app_name': 'Sega 25',
      'login': 'Login',
      'signup': 'Sign Up',
      'logout': 'Logout',
      'play_vs_ai': 'Play vs AI',
      'play_local': 'Play Local',
      'play_online': 'Play Online',
      'instructions': 'Instructions',
      'account': 'Account',
      'statistics': 'Statistics',
      'profile': 'Profile',
      'strategy_game': 'Strategy Game',
      'welcome': 'Welcome,',

      // Difficulty
      'select_difficulty': 'Select Difficulty',
      'easy': 'Easy',
      'medium': 'Medium',
      'hard': 'Hard',
      'expert': 'Expert',

      // Login Screen
      'welcome_back': 'Welcome Back',
      'username': 'Username',
      'password': 'Password',
      'login_button': 'Login',
      'dont_have_account': "Don't have an account?",
      'create_account': 'Create Account',
      'show_password': 'Show password',
      'hide_password': 'Hide password',

      // Signup Screen
      'create_new_account': 'Create New Account',
      'join_community': 'Join Sega 25 Community',
      'email': 'Email',
      'age': 'Age',
      'confirm_password': 'Confirm Password',
      'email_required': 'Email is required',
      'invalid_email': 'Enter a valid email',
      'password_required': 'Password is required',
      'password_min_length': 'Password must be at least 8 characters',
      'passwords_dont_match': 'Passwords do not match',
      'username_required': 'Username is required',
      'age_required': 'Age is required',
      'age_invalid': 'Enter a valid age',
      'already_have_account': 'Already have an account?',
      'login_success': 'Logged in successfully!',
      'signup_success': 'Account created successfully!',

      // Profile Screen
      'rating': 'Rating',
      'best_rating': 'Best Rating',
      'win_rate': 'Win Rate',
      'games': 'Games',
      'wins': 'Wins',
      'losses': 'Losses',
      'draws': 'Draws',
      'no_match_history': 'No Match History',
      'win': 'Win',
      'loss': 'Loss',
      'draw': 'Draw',

      // Account Screen
      'player_account': 'Player Account',
      'name': 'Name',
      'save': 'Save',
      'name_required': 'Name is required',
      'account_created': 'Account created successfully',
      'account_updated': 'Account updated successfully',
      'logged_out': 'Logged out',

      // Game Screen
      'game_over': 'Game Over',
      'player_wins': 'Player wins!',
      'ai_wins': 'AI wins!',
      'wins_game': 'wins!',
      'draw_game': "It's a draw!",
      'play_again': 'Play Again',
      'main_menu': 'Main Menu',
      'turn': 'Turn',
      'thinking': 'Thinking...',
      'waiting_opponent': 'Waiting for opponent...',
      'game_id': 'Game ID',
      'copy': 'Copy',

      // Game Phases & Colors
      'placement_phase': 'Placement Phase',
      'play_phase': 'Play Phase',
      'red': 'Red',
      'gold': 'Gold',
      'you': 'You',

      // Game Screen Actions
      'reply_last_move': 'Reply to last move',
      'ai_level': 'AI Level',
      'ai_thinking': 'AI is thinking...',

      // Hints & Dialogs
      'hint_placement':
          'Place two pieces each turn. Center square is forbidden during placement.',
      'hint_extra_capture':
          'You have an extra capture! Use the same piece to continue.',
      'hint_play':
          'Select your piece then move to an adjacent empty square. Look for capture opportunities!',
      'hint_red_wins': 'Great victory for Red! 🎉',
      'hint_gold_wins': 'Great victory for Gold! 🎉',
      'hint_draw': 'Draw! Excellent play from both sides 🤝',
      'move_log': 'Move Log',
      'close': 'Close',

      // Instructions
      'game_instructions': 'Game Instructions',
      'objective': 'Objective',
      'objective_text':
          'Win by capturing every opponent piece, or by having more pieces when no one can move after placement ends.',
      'how_to_play': 'How to Play',
      'rule_1': '1. The board is 5x5 and the center cell is blocked.',
      'rule_2':
          '2. Placement phase: each turn place two of your 12 pieces on empty cells (not the center).',
      'rule_3':
          '3. After both sides place 12 pieces, move one piece per turn to an orthogonally adjacent empty cell.',
      'rule_4':
          '4. Capture by sandwiching an enemy between two of your pieces in a straight line; captured pieces are removed.',
      'rule_5':
          '5. If your move captures and another capture is available with the same piece, you must continue capturing with it.',
      'rule_6':
          '6. You win by removing all opponent pieces, or by having more pieces when no moves remain; tie = draw.',
      'got_it': 'Got It',

      // Statistics
      'your_statistics': 'Your Statistics',
      'overall_rating': 'Overall Rating',
      'total_games': 'Total Games',
      'win_loss_draw': 'Win / Loss / Draw',
      'games_by_difficulty': 'Games by Difficulty',

      // Online
      'create_game': 'Create Game',
      'join_game': 'Join Game',
      'enter_game_id': 'Enter Game ID',
      'join': 'Join',
      'waiting_for_player': 'Waiting for another player...',
      'share_game_id': 'Share this Game ID with your friend',
      'clear': 'Clear',

      // Errors
      'error': 'Error',
      'invalid_credentials': 'Invalid username or password',
      'user_not_found': 'User not found',
      'username_exists': 'Username already exists',
    },
    'ar': {
      // Main Menu
      'app_name': 'سيجا 25',
      'login': 'تسجيل الدخول',
      'signup': 'إنشاء حساب',
      'logout': 'تسجيل الخروج',
      'play_vs_ai': 'العب ضد الذكاء الاصطناعي',
      'play_local': 'لعب محلي',
      'play_online': 'العب أونلاين',
      'instructions': 'التعليمات',
      'account': 'الحساب',
      'statistics': 'الإحصائيات',
      'profile': 'الملف الشخصي',
      'strategy_game': 'لعبة استراتيجية',
      'welcome': 'مرحبًا،',

      // Difficulty
      'select_difficulty': 'اختر مستوى الصعوبة',
      'easy': 'سهل',
      'medium': 'متوسط',
      'hard': 'صعب',
      'expert': 'خبير',

      // Login Screen
      'welcome_back': 'مرحبًا بعودتك',
      'username': 'اسم المستخدم',
      'password': 'كلمة المرور',
      'login_button': 'تسجيل الدخول',
      'dont_have_account': 'ليس لديك حساب؟',
      'create_account': 'إنشاء حساب',
      'show_password': 'إظهار كلمة المرور',
      'hide_password': 'إخفاء كلمة المرور',

      // Signup Screen
      'create_new_account': 'إنشاء حساب جديد',
      'join_community': 'انضم إلى مجتمع سيجا 25',
      'email': 'البريد الإلكتروني',
      'age': 'العمر',
      'confirm_password': 'تأكيد كلمة المرور',
      'email_required': 'البريد الإلكتروني مطلوب',
      'invalid_email': 'أدخل بريد إلكتروني صحيح',
      'password_required': 'كلمة المرور مطلوبة',
      'password_min_length': 'كلمة المرور يجب أن تكون 8 أحرف على الأقل',
      'passwords_dont_match': 'كلمتا المرور غير متطابقتين',
      'username_required': 'اسم المستخدم مطلوب',
      'age_required': 'العمر مطلوب',
      'age_invalid': 'أدخل عمرًا صحيحًا',
      'already_have_account': 'لديك حساب بالفعل؟',
      'login_success': 'تم تسجيل الدخول بنجاح!',
      'signup_success': 'تم إنشاء الحساب بنجاح!',

      // Profile Screen
      'rating': 'التصنيف',
      'best_rating': 'أفضل تصنيف',
      'win_rate': 'نسبة الفوز',
      'games': 'المباريات',
      'wins': 'انتصارات',
      'losses': 'هزائم',
      'draws': 'تعادلات',
      'no_match_history': 'لا يوجد سجل مباريات',
      'win': 'فوز',
      'loss': 'خسارة',
      'draw': 'تعادل',

      // Account Screen
      'player_account': 'حساب اللاعب',
      'name': 'الاسم',
      'save': 'حفظ',
      'name_required': 'الاسم مطلوب',
      'account_created': 'تم إنشاء الحساب بنجاح',
      'account_updated': 'تم تحديث الحساب بنجاح',
      'logged_out': 'تم تسجيل الخروج',

      // Game Screen
      'game_over': 'انتهت اللعبة',
      'player_wins': 'اللاعب فاز!',
      'ai_wins': 'الذكاء الاصطناعي فاز!',
      'wins_game': 'فاز!',
      'draw_game': 'تعادل!',
      'play_again': 'العب مرة أخرى',
      'main_menu': 'القائمة الرئيسية',
      'turn': 'دور',
      'thinking': 'يفكر...',
      'waiting_opponent': 'في انتظار الخصم...',
      'game_id': 'معرف اللعبة',
      'copy': 'نسخ',

      // Game Phases & Colors
      'placement_phase': 'مرحلة التوزيع',
      'play_phase': 'مرحلة اللعب',
      'red': 'الأحمر',
      'gold': 'الذهبي',
      'you': 'أنت',

      // Game Screen Actions
      'reply_last_move': 'رد على الحركة الأخيرة',
      'ai_level': 'مستوى الذكاء',
      'ai_thinking': 'الذكاء الاصطناعي يفكر...',

      // Hints & Dialogs
      'hint_placement':
          'ضع قطعتين في كل دور. المربع الأوسط ممنوع أثناء التوزيع.',
      'hint_extra_capture': 'لديك فرصة أكل إضافية! استخدم نفس القطعة للمتابعة.',
      'hint_play': 'اختر قطعتك ثم انقلها لمربع فارغ مجاور. ابحث عن فرص الأكل!',
      'hint_red_wins': 'انتصار رائع للأحمر! 🎉',
      'hint_gold_wins': 'انتصار رائع للذهبي! 🎉',
      'hint_draw': 'تعادل! لعبة متميزة من الطرفين 🤝',
      'move_log': 'سجل الحركات',
      'close': 'إغلاق',

      // Instructions
      'game_instructions': 'تعليمات اللعبة',
      'objective': 'الهدف',
      'objective_text':
          'تفوز إذا أزلت كل قطع الخصم، أو إذا توقفت الحركات بعد التوزيع وكان لديك قطع أكثر (تعادل عند التساوي).',
      'how_to_play': 'كيفية اللعب',
      'rule_1': '1. اللوحة 5×5 والخلية الوسطى محجوبة.',
      'rule_2':
          '2. مرحلة التوزيع: في كل دور ضع قطعتين من أصل 12 في خلايا فارغة (ما عدا الوسط).',
      'rule_3':
          '3. بعد وضع 12 قطعة لكل لاعب تبدأ مرحلة اللعب؛ في دورك حرّك قطعة واحدة إلى خانة خالية مجاورة أفقيًا أو عموديًا.',
      'rule_4':
          '4. الأكل يتم بالكماشة: قطعة خصم بين قطعتين لك في خط مستقيم تُزال.',
      'rule_5':
          '5. إذا حققت الحركة أكلًا وبقي أكل آخر متاح بنفس القطعة، يجب أن تتابع بالأكل بتلك القطعة.',
      'rule_6':
          '6. تفوز بإزالة جميع قطع الخصم، أو إذا توقفت الحركات وكان لديك قطع أكثر؛ التعادل عند التساوي.',
      'got_it': 'فهمت',

      // Statistics
      'your_statistics': 'إحصائياتك',
      'overall_rating': 'التصنيف الإجمالي',
      'total_games': 'إجمالي المباريات',
      'win_loss_draw': 'فوز / خسارة / تعادل',
      'games_by_difficulty': 'المباريات حسب الصعوبة',

      // Online
      'create_game': 'إنشاء لعبة',
      'join_game': 'الانضمام للعبة',
      'enter_game_id': 'أدخل معرف اللعبة',
      'join': 'انضم',
      'waiting_for_player': 'في انتظار لاعب آخر...',
      'share_game_id': 'شارك معرف اللعبة هذا مع صديقك',
      'clear': 'مسح',

      // Errors
      'error': 'خطأ',
      'invalid_credentials': 'اسم المستخدم أو كلمة المرور غير صحيحة',
      'user_not_found': 'المستخدم غير موجود',
      'username_exists': 'اسم المستخدم موجود بالفعل',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }

  /// Public get method for dynamic key access
  String get(String key) => translate(key);

  String get appName => translate('app_name');
  String get login => translate('login');
  String get signup => translate('signup');
  String get logout => translate('logout');
  String get playVsAi => translate('play_vs_ai');
  String get playLocal => translate('play_local');
  String get playOnline => translate('play_online');
  String get instructions => translate('instructions');
  String get account => translate('account');
  String get statistics => translate('statistics');
  String get profile => translate('profile');
  String get strategyGame => translate('strategy_game');
  String get welcome => translate('welcome');

  String get selectDifficulty => translate('select_difficulty');
  String get easy => translate('easy');
  String get medium => translate('medium');
  String get hard => translate('hard');
  String get expert => translate('expert');

  String get welcomeBack => translate('welcome_back');
  String get username => translate('username');
  String get password => translate('password');
  String get loginButton => translate('login_button');
  String get dontHaveAccount => translate('dont_have_account');
  String get createAccount => translate('create_account');
  String get showPassword => translate('show_password');
  String get hidePassword => translate('hide_password');

  String get createNewAccount => translate('create_new_account');
  String get joinCommunity => translate('join_community');
  String get email => translate('email');
  String get age => translate('age');
  String get confirmPassword => translate('confirm_password');
  String get emailRequired => translate('email_required');
  String get invalidEmail => translate('invalid_email');
  String get passwordRequired => translate('password_required');
  String get passwordMinLength => translate('password_min_length');
  String get passwordsDontMatch => translate('passwords_dont_match');
  String get usernameRequired => translate('username_required');
  String get ageRequired => translate('age_required');
  String get ageInvalid => translate('age_invalid');
  String get alreadyHaveAccount => translate('already_have_account');
  String get loginSuccess => translate('login_success');
  String get signupSuccess => translate('signup_success');

  String get rating => translate('rating');
  String get bestRating => translate('best_rating');
  String get winRate => translate('win_rate');
  String get games => translate('games');
  String get wins => translate('wins');
  String get losses => translate('losses');
  String get draws => translate('draws');
  String get noMatchHistory => translate('no_match_history');
  String get win => translate('win');
  String get loss => translate('loss');
  String get draw => translate('draw');

  String get playerAccount => translate('player_account');
  String get name => translate('name');
  String get save => translate('save');
  String get nameRequired => translate('name_required');
  String get accountCreated => translate('account_created');
  String get accountUpdated => translate('account_updated');
  String get loggedOut => translate('logged_out');

  String get gameOver => translate('game_over');
  String get playerWins => translate('player_wins');
  String get aiWins => translate('ai_wins');
  String get winsGame => translate('wins_game');
  String get drawGame => translate('draw_game');
  String get playAgain => translate('play_again');
  String get mainMenu => translate('main_menu');
  String get turn => translate('turn');
  String get thinking => translate('thinking');
  String get waitingOpponent => translate('waiting_opponent');
  String get gameId => translate('game_id');
  String get copy => translate('copy');

  // Game Phases & Colors
  String get placementPhase => translate('placement_phase');
  String get playPhase => translate('play_phase');
  String get red => translate('red');
  String get gold => translate('gold');
  String get you => translate('you');

  // Game Screen Actions
  String get replyLastMove => translate('reply_last_move');
  String get aiLevel => translate('ai_level');
  String get aiThinking => translate('ai_thinking');

  // Hints & Dialogs
  String get hintPlacement => translate('hint_placement');
  String get hintExtraCapture => translate('hint_extra_capture');
  String get hintPlay => translate('hint_play');
  String get hintRedWins => translate('hint_red_wins');
  String get hintGoldWins => translate('hint_gold_wins');
  String get hintDraw => translate('hint_draw');
  String get moveLog => translate('move_log');
  String get close => translate('close');

  String get gameInstructions => translate('game_instructions');
  String get objective => translate('objective');
  String get objectiveText => translate('objective_text');
  String get howToPlay => translate('how_to_play');
  String get rule1 => translate('rule_1');
  String get rule2 => translate('rule_2');
  String get rule3 => translate('rule_3');
  String get rule4 => translate('rule_4');
  String get rule5 => translate('rule_5');
  String get rule6 => translate('rule_6');
  String get gotIt => translate('got_it');

  String get yourStatistics => translate('your_statistics');
  String get overallRating => translate('overall_rating');
  String get totalGames => translate('total_games');
  String get winLossDraw => translate('win_loss_draw');
  String get gamesByDifficulty => translate('games_by_difficulty');

  String get createGame => translate('create_game');
  String get joinGame => translate('join_game');
  String get enterGameId => translate('enter_game_id');
  String get join => translate('join');
  String get waitingForPlayer => translate('waiting_for_player');
  String get shareGameId => translate('share_game_id');
  String get clear => translate('clear');

  String get error => translate('error');
  String get invalidCredentials => translate('invalid_credentials');
  String get userNotFound => translate('user_not_found');
  String get usernameExists => translate('username_exists');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
