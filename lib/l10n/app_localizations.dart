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
      'app_name': 'SEGA-25',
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
      'brand_tagline': 'The authentic game of Upper Egypt',
      'brand_footer': 'Made with love in Upper Egypt',
      'start_subtitle': 'A heritage game, reborn.',
      'start_welcome': 'Welcome to SEGA-25',
      'play_now': 'Play now',
      'play_now_hint':
          'Jump straight into the first available online match. No sign-up needed.',
      'play_as_guest': 'Play as guest',
      'install_app': 'Install the game',
      'install_steps':
          'If the install option is not showing: on Android, open Chrome\'s menu and tap "Install app". On iPhone, tap Share in Safari, then "Add to Home Screen".',
      'install_done': 'Done! The game is now on your device.',
      'sign_in_or_up': 'Sign in / Create account',
      'skip_to_menu': 'Skip straight to the menu',
      'heritage_badge': 'From the heart of Upper Egypt',
      'play_local_hint': 'Two players on the same device',
      'offline_banner':
          'Offline mode: online play is temporarily unavailable.',
      'offline_online_hint': 'Available only with an internet connection',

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
      'join_community': 'Join the SEGA-25 community',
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
      'chat': 'Chat',
      'chat_hint': 'Type a message...',
      'send': 'Send',
      'no_messages': 'No messages yet. Say hi!',
      'message_failed': 'Could not send the message. Try again.',
      'new_chat_message': 'New message from your opponent',
      'open_chat': 'Open chat',
      'guest': 'Guest',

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
      'open_room': 'Enter room',
      'copied': 'Game ID copied',
      'room_not_found': 'Game not found. Check the ID and try again.',
      'online_hint':
          'Play a quick match with the first available player, or create a private room and share its code.',
      'quick_match': 'Quick match',
      'quick_match_hint':
          'We will pair you with the first available player. If no one is waiting, we will open a public room for you.',
      'quick_match_searching': 'Looking for a match...',
      'public_room': 'Public room',
      'private_room': 'Private room',
      'public_waiting_title': 'Waiting for any player',
      'public_waiting_body':
          'This room is public. The first player who joins starts the match automatically. You can also share the invite.',
      'online_footer':
          'Online play needs an internet connection. Chat is available inside the match.',
      'online_waiting_title': 'Waiting for your friend',
      'online_waiting_body':
          'Share the room code. The match starts as soon as they join.',
      'online_joined_title': 'Your friend joined!',
      'online_joined_body': 'Enter the room and start the match.',
      'waiting_opponent_short': 'Waiting for opponent...',
      'opponent_left': 'Your opponent left the match.',
      'opponent_left_body':
          'The match was abandoned. Head back and start a new room.',
      'opponent_offline': 'Your opponent is offline right now.',
      'opponent_offline_body':
          'Wait a moment for them to reconnect. If they do not come back, leave and start a new room.',
      'room_full': 'This room is full or the match already started.',
      'cannot_join_own': 'You cannot join your own room.',
      'cancel_room': 'Cancel room',
      'leave_match': 'Leave match',
      'leave_confirm':
          'Leave the match? Your opponent will be notified.',
      'stay': 'Keep playing',
      'leave': 'Leave',
      'copy_code': 'Copy code',
      'room_code': 'Room code',
      'share_room': 'Share this code with your friend',
      'share_on_whatsapp': 'Share on WhatsApp',
      'invite_title': 'You have been invited to a match!',
      'invite_body':
          'Room {code} is waiting for you. Join as a guest in one tap.',
      'join_match_now': 'Join the match',
      'invite_message':
          'Let\'s play SEGA-25 👇\nOpen this link and you will be inside my room:\n{link}\n\nOr enter room code: {code}\nFree online play, no sign-up needed.',
      'link_copied': 'Invite link copied',
      'share_result': 'Share result',
      'share_app': 'Share the game',
      'share_app_message':
          'Play SEGA-25 with me — the authentic game of Upper Egypt. Free and no sign-up:\n{link}',
      'share_result_message':
          'I just played SEGA-25 and finished {red}-{gold}! Can you beat me?\n{link}',
      'share_copied': 'Text copied',
      'you_are': 'You are',
      'opponent': 'Opponent',
      'host': 'Host',
      'guest_player': 'Guest',
      'turn_yours': 'Your turn',
      'turn_theirs': "Opponent's turn",
      'match_finished': 'Match finished',
      'online_ready': 'Ready',
      'back_to_lobby': 'Back to rooms',
      'clear': 'Clear',

      // Errors
      'error': 'Error',
      'invalid_credentials': 'Invalid username or password',
      'user_not_found': 'User not found',
      'username_exists': 'Username already exists',
    },
    'ar': {
      // Main Menu
      'app_name': 'SEGA-25',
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
      'brand_tagline': 'لعبة الصعيد الأصيلة',
      'brand_footer': 'صُنعت بحب في الصعيد',
      'start_subtitle': 'لعبة الأجداد... بروح جديدة.',
      'start_welcome': 'أهلاً بيك في SEGA-25',
      'play_now': 'العب دلوقتي',
      'play_now_hint':
          'ادخل على أول ماتش أونلاين متاح على طول، من غير تسجيل.',
      'play_as_guest': 'العب كضيف',
      'install_app': 'ثبّت اللعبة على جهازك',
      'install_steps':
          'لو التثبيت مش ظاهر: على أندرويد من Chrome دوس على قائمة ⋮ واختار «تثبيت التطبيق». على آيفون من Safari دوس «مشاركة» واختار «إضافة إلى الشاشة الرئيسية».',
      'install_done': 'تمام! اللعبة بقت على جهازك.',
      'sign_in_or_up': 'تسجيل الدخول / حساب جديد',
      'skip_to_menu': 'دخول سريع للقائمة',
      'heritage_badge': 'من قلب الصعيد',
      'play_local_hint': 'لاعبين على نفس الجهاز',
      'offline_banner':
          'وضع أوفلاين: اللعب أونلاين متوقف مؤقتًا لحد ما الاتصال يرجع.',
      'offline_online_hint': 'متاح فقط عند الاتصال بالإنترنت',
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
      'join_community': 'انضم إلى مجتمع SEGA-25',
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
      'chat': 'الدردشة',
      'chat_hint': 'اكتب رسالة...',
      'send': 'إرسال',
      'no_messages': 'مفيش رسائل لسه. ابدأ الكلام!',
      'message_failed': 'تعذر إرسال الرسالة. حاول تاني.',
      'new_chat_message': 'وصلتك رسالة جديدة من الخصم',
      'open_chat': 'افتح الشات',
      'guest': 'ضيف',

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
      'open_room': 'ادخل الغرفة',
      'copied': 'تم نسخ معرف اللعبة',
      'room_not_found': 'اللعبة مش موجودة. راجع الكود وحاول تاني.',
      'online_hint':
          'العب ماتش سريع مع أول لاعب متاح، أو اعمل غرفة خاصة وابعت الكود لصاحبك.',
      'quick_match': 'لعب سريع',
      'quick_match_hint':
          'هنوصلك بأول لاعب متاح. لو مفيش حد مستني، هنعملك غرفة عامة وتستنى لحظة.',
      'quick_match_searching': 'بندور على ماتش...',
      'public_room': 'غرفة عامة',
      'private_room': 'غرفة خاصة',
      'public_waiting_title': 'مستنيين أي لاعب',
      'public_waiting_body':
          'الغرفة دي عامة. أول لاعب يدخل هيبدأ الماتش على طول. تقدر كمان تبعت الدعوة لصاحبك.',
      'online_footer':
          'اللعب أونلاين محتاج اتصال بالإنترنت. الدردشة متاحة جوه الماتش.',
      'online_waiting_title': 'مستنيين صاحبك',
      'online_waiting_body':
          'ابعت كود الغرفة لصاحبك. الماتش هيبدأ أول ما ينضم.',
      'online_joined_title': 'صاحبك انضم!',
      'online_joined_body': 'ادخل الغرفة وابدأ الماتش.',
      'waiting_opponent_short': 'مستنيين الخصم...',
      'opponent_left': 'الخصم خرج من الماتش.',
      'opponent_left_body':
          'الماتش اتلغى لأن الخصم خرج. ارجع واعمل غرفة جديدة.',
      'opponent_offline': 'الخصم مش متصل دلوقتي.',
      'opponent_offline_body':
          'استنى شوية يمكن يرجع. لو مرجعش، اخرج واعمل غرفة جديدة.',
      'room_full': 'الغرفة مشغولة أو الماتش بدأ خلاص.',
      'cannot_join_own': 'مش ممكن تنضم لغرفتك.',
      'cancel_room': 'إلغاء الغرفة',
      'leave_match': 'خروج من الماتش',
      'leave_confirm': 'تحب تخرج من الماتش؟ الخصم هيعرف إنك خرجت.',
      'stay': 'أكمل اللعب',
      'leave': 'خروج',
      'copy_code': 'انسخ الكود',
      'room_code': 'كود الغرفة',
      'share_room': 'شارك الكود ده مع صاحبك',
      'share_on_whatsapp': 'ابعتها على واتساب',
      'invite_title': 'صاحبك عزمك على ماتش!',
      'invite_body': 'غرفة {code} مستنياك. ادخل كضيف على طول من غير تسجيل.',
      'join_match_now': 'دخول الماتش',
      'invite_message':
          'تعالى العب معايا SEGA-25 👇\nافتح اللينك وهتلاقي نفسك جوه الغرفة:\n{link}\n\nأو اكتب كود الغرفة: {code}\nاللعب أونلاين مجاني ومش محتاج تسجيل.',
      'link_copied': 'تم نسخ لينك الدعوة',
      'share_result': 'شارك النتيجة',
      'share_app': 'شارك اللعبة',
      'share_app_message':
          'تعالى العب معايا SEGA-25 — لعبة الصعيد الأصلية. مجانًا ومن غير تسجيل:\n{link}',
      'share_result_message':
          'لعبت SEGA-25 وخلصت {red}-{gold}! تقدر تتحداني من هنا:\n{link}',
      'share_copied': 'تم نسخ النص',
      'you_are': 'أنت',
      'opponent': 'الخصم',
      'host': 'المضيف',
      'guest_player': 'الضيف',
      'turn_yours': 'دورك',
      'turn_theirs': 'دور الخصم',
      'match_finished': 'الماتش خلص',
      'online_ready': 'جاهز',
      'back_to_lobby': 'رجوع للغرف',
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
  String get brandTagline => translate('brand_tagline');
  String get brandFooter => translate('brand_footer');
  String get startSubtitle => translate('start_subtitle');
  String get startWelcome => translate('start_welcome');
  String get playNow => translate('play_now');
  String get playNowHint => translate('play_now_hint');
  String get playAsGuest => translate('play_as_guest');
  String get installApp => translate('install_app');
  String get installSteps => translate('install_steps');
  String get installDone => translate('install_done');
  String get signInOrUp => translate('sign_in_or_up');
  String get skipToMenu => translate('skip_to_menu');
  String get heritageBadge => translate('heritage_badge');
  String get playLocalHint => translate('play_local_hint');
  String get offlineBanner => translate('offline_banner');
  String get offlineOnlineHint => translate('offline_online_hint');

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
  String get chat => translate('chat');
  String get chatHint => translate('chat_hint');
  String get send => translate('send');
  String get noMessages => translate('no_messages');
  String get messageFailed => translate('message_failed');
  String get newChatMessage => translate('new_chat_message');
  String get openChat => translate('open_chat');
  String get guest => translate('guest');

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
  String get openRoom => translate('open_room');
  String get copied => translate('copied');
  String get roomNotFound => translate('room_not_found');
  String get onlineHint => translate('online_hint');
  String get quickMatch => translate('quick_match');
  String get quickMatchHint => translate('quick_match_hint');
  String get quickMatchSearching => translate('quick_match_searching');
  String get publicRoom => translate('public_room');
  String get privateRoom => translate('private_room');
  String get publicWaitingTitle => translate('public_waiting_title');
  String get publicWaitingBody => translate('public_waiting_body');
  String get onlineFooter => translate('online_footer');
  String get onlineWaitingTitle => translate('online_waiting_title');
  String get onlineWaitingBody => translate('online_waiting_body');
  String get onlineJoinedTitle => translate('online_joined_title');
  String get onlineJoinedBody => translate('online_joined_body');
  String get waitingOpponentShort => translate('waiting_opponent_short');
  String get opponentLeft => translate('opponent_left');
  String get opponentLeftBody => translate('opponent_left_body');
  String get opponentOffline => translate('opponent_offline');
  String get opponentOfflineBody => translate('opponent_offline_body');
  String get roomFull => translate('room_full');
  String get cannotJoinOwn => translate('cannot_join_own');
  String get cancelRoom => translate('cancel_room');
  String get leaveMatch => translate('leave_match');
  String get leaveConfirm => translate('leave_confirm');
  String get stay => translate('stay');
  String get leave => translate('leave');
  String get copyCode => translate('copy_code');
  String get roomCode => translate('room_code');
  String get shareRoom => translate('share_room');
  String get shareOnWhatsapp => translate('share_on_whatsapp');
  String get inviteTitle => translate('invite_title');
  String inviteBody(String code) =>
      translate('invite_body').replaceAll('{code}', code);
  String get joinMatchNow => translate('join_match_now');
  String inviteMessage(String code, String link) =>
      translate('invite_message')
          .replaceAll('{code}', code)
          .replaceAll('{link}', link);
  String get linkCopied => translate('link_copied');
  String get shareResult => translate('share_result');
  String get shareApp => translate('share_app');
  String shareAppMessage(String link) =>
      translate('share_app_message').replaceAll('{link}', link);
  String shareResultMessage(int red, int gold, String link) =>
      translate('share_result_message')
          .replaceAll('{red}', '$red')
          .replaceAll('{gold}', '$gold')
          .replaceAll('{link}', link);
  String get shareCopied => translate('share_copied');
  String get youAre => translate('you_are');
  String get opponent => translate('opponent');
  String get host => translate('host');
  String get guestPlayer => translate('guest_player');
  String get turnYours => translate('turn_yours');
  String get turnTheirs => translate('turn_theirs');
  String get matchFinished => translate('match_finished');
  String get onlineReady => translate('online_ready');
  String get backToLobby => translate('back_to_lobby');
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
