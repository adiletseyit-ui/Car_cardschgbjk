import 'dart:math';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// ════════════════════════════════════════════════════════════════════════════
// MAIN
// ════════════════════════════════════════════════════════════════════════════

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  await GameData.init();
  runApp(const MyApp());
}

// ════════════════════════════════════════════════════════════════════════════
// GAME DATA (SharedPreferences)
// ════════════════════════════════════════════════════════════════════════════

class GameData {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static int get coins => _prefs.getInt('coins') ?? 0;
  static set coins(int v) => _prefs.setInt('coins', v);

  static String get activeSkin => _prefs.getString('skin') ?? 'default';
  static set activeSkin(String v) => _prefs.setString('skin', v);

  static List<String> get ownedSkins =>
      _prefs.getStringList('owned') ?? ['default'];
  static set ownedSkins(List<String> v) => _prefs.setStringList('owned', v);

  static List<Map<String, dynamic>> get leaderboard {
    final raw = _prefs.getString('leaderboard') ?? '[]';
    final list = jsonDecode(raw) as List;
    return list.cast<Map<String, dynamic>>();
  }

  static void addScore(int score, String difficulty) {
    final board = leaderboard;
    board.add({
      'score': score,
      'diff': difficulty,
      'date': DateTime.now().toIso8601String(),
    });
    board.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
    final top = board.take(10).toList();
    _prefs.setString('leaderboard', jsonEncode(top));
  }

  static List<String> get unlockedAchievements =>
      _prefs.getStringList('achievements') ?? [];

  static void unlockAchievement(String id) {
    final list = unlockedAchievements;
    if (!list.contains(id)) {
      list.add(id);
      _prefs.setStringList('achievements', list);
    }
  }

  static bool get soundEnabled => _prefs.getBool('sound') ?? true;
  static set soundEnabled(bool v) => _prefs.setBool('sound', v);

  static bool get vibrationEnabled => _prefs.getBool('vibration') ?? true;
  static set vibrationEnabled(bool v) => _prefs.setBool('vibration', v);

  static int get highScore => _prefs.getInt('highscore') ?? 0;
  static set highScore(int v) => _prefs.setInt('highscore', v);
}

// ════════════════════════════════════════════════════════════════════════════
// SKINS
// ════════════════════════════════════════════════════════════════════════════

class SkinTheme {
  final String id;
  final String name;
  final String emoji;
  final int price;
  final Color bgColor;
  final Color surfaceColor;
  final Color accentColor;
  final List<Color> squareColors;
  final String description;

  const SkinTheme({
    required this.id,
    required this.name,
    required this.emoji,
    required this.price,
    required this.bgColor,
    required this.surfaceColor,
    required this.accentColor,
    required this.squareColors,
    required this.description,
  });
}

const List<SkinTheme> allSkins = [
  SkinTheme(
    id: 'default',
    name: 'VOID',
    emoji: '🌑',
    price: 0,
    bgColor: Color(0xFF0A0A0F),
    surfaceColor: Color(0xFF12121A),
    accentColor: Color(0xFF4FC3FF),
    squareColors: [
      Color(0xFF4FFFB0),
      Color(0xFF4FC3FF),
      Color(0xFFFFD166),
      Color(0xFFFF6B6B),
      Color(0xFFB388FF),
    ],
    description: 'Classic dark void',
  ),
  SkinTheme(
    id: 'neon',
    name: 'NEON',
    emoji: '🟣',
    price: 150,
    bgColor: Color(0xFF0D001A),
    surfaceColor: Color(0xFF1A0030),
    accentColor: Color(0xFFFF00FF),
    squareColors: [
      Color(0xFFFF00FF),
      Color(0xFF00FFFF),
      Color(0xFFFF0090),
      Color(0xFF7B00FF),
      Color(0xFF00FF90),
    ],
    description: 'Cyberpunk neon vibes',
  ),
  SkinTheme(
    id: 'lava',
    name: 'LAVA',
    emoji: '🔴',
    price: 200,
    bgColor: Color(0xFF0F0500),
    surfaceColor: Color(0xFF1A0A00),
    accentColor: Color(0xFFFF4500),
    squareColors: [
      Color(0xFFFF4500),
      Color(0xFFFF8C00),
      Color(0xFFFFD700),
      Color(0xFFFF2D55),
      Color(0xFFFF6B35),
    ],
    description: 'Molten fire energy',
  ),
  SkinTheme(
    id: 'forest',
    name: 'FOREST',
    emoji: '🌿',
    price: 180,
    bgColor: Color(0xFF020A04),
    surfaceColor: Color(0xFF061209),
    accentColor: Color(0xFF4FFFB0),
    squareColors: [
      Color(0xFF4FFFB0),
      Color(0xFF00E676),
      Color(0xFFA5D6A7),
      Color(0xFF69F0AE),
      Color(0xFFB9F6CA),
    ],
    description: 'Deep jungle calm',
  ),
  SkinTheme(
    id: 'arctic',
    name: 'ARCTIC',
    emoji: '❄️',
    price: 220,
    bgColor: Color(0xFF01060F),
    surfaceColor: Color(0xFF051020),
    accentColor: Color(0xFF80D8FF),
    squareColors: [
      Color(0xFF80D8FF),
      Color(0xFFE1F5FE),
      Color(0xFF4FC3F7),
      Color(0xFFB3E5FC),
      Color(0xFF81D4FA),
    ],
    description: 'Frozen tundra silence',
  ),
  SkinTheme(
    id: 'gold',
    name: 'GOLD',
    emoji: '👑',
    price: 500,
    bgColor: Color(0xFF0A0800),
    surfaceColor: Color(0xFF1A1400),
    accentColor: Color(0xFFFFD700),
    squareColors: [
      Color(0xFFFFD700),
      Color(0xFFFFC107),
      Color(0xFFFFB300),
      Color(0xFFFF8F00),
      Color(0xFFFFE57F),
    ],
    description: 'For champions only',
  ),
];

SkinTheme get activeSkinTheme => allSkins.firstWhere(
  (s) => s.id == GameData.activeSkin,
  orElse: () => allSkins.first,
);

// ════════════════════════════════════════════════════════════════════════════
// ACHIEVEMENTS
// ════════════════════════════════════════════════════════════════════════════

class Achievement {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final int rewardCoins;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.rewardCoins,
  });
}

const List<Achievement> allAchievements = [
  Achievement(
    id: 'first_game',
    title: 'First Blood',
    description: 'Play your first game',
    emoji: '🎮',
    rewardCoins: 20,
  ),
  Achievement(
    id: 'score_10',
    title: 'Getting Warm',
    description: 'Score 10 points',
    emoji: '🔥',
    rewardCoins: 30,
  ),
  Achievement(
    id: 'score_50',
    title: 'On Fire',
    description: 'Score 50 points',
    emoji: '💥',
    rewardCoins: 50,
  ),
  Achievement(
    id: 'score_100',
    title: 'Century',
    description: 'Score 100 points',
    emoji: '💯',
    rewardCoins: 100,
  ),
  Achievement(
    id: 'hyper_win',
    title: 'Masochist',
    description: 'Finish a ГИПЕРДУПЕР game',
    emoji: '💀',
    rewardCoins: 150,
  ),
  Achievement(
    id: 'buy_skin',
    title: 'Shopaholic',
    description: 'Buy your first skin',
    emoji: '🛍️',
    rewardCoins: 10,
  ),
  Achievement(
    id: 'collect_500',
    title: 'Rich',
    description: 'Collect 500 coins total',
    emoji: '💰',
    rewardCoins: 50,
  ),
  Achievement(
    id: 'rank_s',
    title: 'S-Tier',
    description: 'Get rank S',
    emoji: '⭐',
    rewardCoins: 200,
  ),
];

// ════════════════════════════════════════════════════════════════════════════
// DIFFICULTY CONFIG
// ════════════════════════════════════════════════════════════════════════════

enum Difficulty { easy, normal, hyper }

class DifficultyConfig {
  final String name;
  final String subtitle;
  final Color color;
  final int squareCount;
  final double minSize;
  final double maxSize;
  final double minLife;
  final double maxLife;
  final int gameTime;
  final String emoji;

  const DifficultyConfig({
    required this.name,
    required this.subtitle,
    required this.color,
    required this.squareCount,
    required this.minSize,
    required this.maxSize,
    required this.minLife,
    required this.maxLife,
    required this.gameTime,
    required this.emoji,
  });
}

const Map<Difficulty, DifficultyConfig> diffConfigs = {
  Difficulty.easy: DifficultyConfig(
    name: 'EASY',
    subtitle: 'For humans',
    color: Color(0xFF4FFFB0),
    squareCount: 2,
    minSize: 80,
    maxSize: 130,
    minLife: 3.0,
    maxLife: 5.0,
    gameTime: 40,
    emoji: '🌿',
  ),
  Difficulty.normal: DifficultyConfig(
    name: 'NORMAL',
    subtitle: 'For gamers',
    color: Color(0xFF4FC3FF),
    squareCount: 3,
    minSize: 50,
    maxSize: 110,
    minLife: 1.5,
    maxLife: 3.0,
    gameTime: 30,
    emoji: '⚡',
  ),
  Difficulty.hyper: DifficultyConfig(
    name: 'ГИПЕРДУПЕР\nПУПЕРСЛОЖНАЯ',
    subtitle: 'God mode',
    color: Color(0xFFFF2D55),
    squareCount: 5,
    minSize: 30,
    maxSize: 70,
    minLife: 0.7,
    maxLife: 1.6,
    gameTime: 20,
    emoji: '💀',
  ),
};

// ════════════════════════════════════════════════════════════════════════════
// APP
// ════════════════════════════════════════════════════════════════════════════

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A0F),
      ),
      home: const MenuScreen(),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// SCREEN 1 — MENU
// ════════════════════════════════════════════════════════════════════════════

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});
  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final skin = activeSkinTheme;
    return Scaffold(
      backgroundColor: skin.bgColor,
      body: FadeTransition(
        opacity: _fade,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 48),
                // Logo
                Row(
                  children: [
                    Container(
                      width: 5,
                      height: 52,
                      decoration: BoxDecoration(
                        color: skin.accentColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TAP',
                          style: TextStyle(
                            color: skin.accentColor,
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            height: 1,
                            letterSpacing: -1,
                          ),
                        ),
                        const Text(
                          'BLITZ',
                          style: TextStyle(
                            color: Color(0xFFEEEEF5),
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            height: 1,
                            letterSpacing: -1,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Coins
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: skin.surfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF2A2A3A)),
                      ),
                      child: Row(
                        children: [
                          const Text('🪙', style: TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          Text(
                            '${GameData.coins}',
                            style: TextStyle(
                              color: skin.accentColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                Text(
                  'Best: ${GameData.highScore}',
                  style: const TextStyle(
                    color: Color(0xFF7A7A9A),
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 44),

                // Nav buttons
                _NavButton(
                  icon: Icons.play_arrow_rounded,
                  label: 'PLAY',
                  accent: skin.accentColor,
                  filled: true,
                  onTap: () => _go(
                    DifficultyScreen(
                      onSelected: (d) => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GameScreenWrapper(difficulty: d),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _SmallNavBtn(
                        icon: '🏆',
                        label: 'Leaderboard',
                        skin: skin,
                        onTap: () => _go(const LeaderboardScreen()),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SmallNavBtn(
                        icon: '🎨',
                        label: 'Skins',
                        skin: skin,
                        onTap: () =>
                            _push(ShopScreen(onChanged: () => setState(() {}))),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: _SmallNavBtn(
                        icon: '🏅',
                        label: 'Achievements',
                        skin: skin,
                        onTap: () => _go(const AchievementsScreen()),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SmallNavBtn(
                        icon: '⚙️',
                        label: 'Settings',
                        skin: skin,
                        onTap: () => _go(const SettingsScreen()),
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                // Tutorial hint
                GestureDetector(
                  onTap: () => _go(const TutorialScreen()),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: skin.surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF2A2A3A)),
                    ),
                    child: Row(
                      children: [
                        const Text('📖', style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'New here? Check the tutorial',
                            style: TextStyle(
                              color: Color(0xFF7A7A9A),
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          color: Color(0xFF3A3A5A),
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _go(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  void _push(Widget screen) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => screen),
  ).then((_) => setState(() {}));
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;
  final bool filled;
  final VoidCallback onTap;
  const _NavButton({
    required this.icon,
    required this.label,
    required this.accent,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      height: 62,
      decoration: BoxDecoration(
        color: filled ? accent : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: filled ? null : Border.all(color: accent.withOpacity(0.3)),
        boxShadow: filled
            ? [
                BoxShadow(
                  color: accent.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: filled ? const Color(0xFF0A0A0F) : accent,
            size: 22,
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              color: filled ? const Color(0xFF0A0A0F) : accent,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    ),
  );
}

class _SmallNavBtn extends StatelessWidget {
  final String icon;
  final String label;
  final SkinTheme skin;
  final VoidCallback onTap;
  const _SmallNavBtn({
    required this.icon,
    required this.label,
    required this.skin,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 72,
      decoration: BoxDecoration(
        color: skin.surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2A2A3A)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF7A7A9A),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    ),
  );
}

// ════════════════════════════════════════════════════════════════════════════
// SCREEN 2 — TUTORIAL
// ════════════════════════════════════════════════════════════════════════════

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});
  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  int _page = 0;

  final _pages = const [
    _TutPage(
      emoji: '👆',
      title: 'TAP FAST',
      body:
          'Colored squares appear on screen.\nTap them before they disappear!',
    ),
    _TutPage(
      emoji: '⏱️',
      title: 'BEAT THE CLOCK',
      body:
          'You have limited time depending on difficulty.\nEvery second counts.',
    ),
    _TutPage(
      emoji: '📐',
      title: 'SIZE MATTERS',
      body: 'Smaller squares give MORE points.\nDon\'t ignore the tiny ones!',
    ),
    _TutPage(
      emoji: '🪙',
      title: 'EARN COINS',
      body:
          'Your score = coins earned.\nUse coins in the shop to unlock skins.',
    ),
    _TutPage(
      emoji: '🏆',
      title: 'GET RANKED',
      body: 'Score 80+ for S rank.\nChase achievements for bonus coins!',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final skin = activeSkinTheme;
    final isLast = _page == _pages.length - 1;

    return Scaffold(
      backgroundColor: skin.bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 32),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: Color(0xFF7A7A9A)),
                  ),
                  const Spacer(),
                  Text(
                    '${_page + 1} / ${_pages.length}',
                    style: const TextStyle(
                      color: Color(0xFF7A7A9A),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 48),

              // Step indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _page ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page
                          ? skin.accentColor
                          : const Color(0xFF2A2A3A),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),

              const Spacer(),

              Text(_pages[_page].emoji, style: const TextStyle(fontSize: 72)),
              const SizedBox(height: 28),
              Text(
                _pages[_page].title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: skin.accentColor,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _pages[_page].body,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF7A7A9A),
                  fontSize: 16,
                  height: 1.6,
                ),
              ),

              const Spacer(),

              GestureDetector(
                onTap: () {
                  if (isLast) {
                    Navigator.pop(context);
                  } else {
                    setState(() => _page++);
                  }
                },
                child: Container(
                  width: double.infinity,
                  height: 60,
                  decoration: BoxDecoration(
                    color: skin.accentColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: skin.accentColor.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      isLast ? 'LET\'S GO!' : 'NEXT',
                      style: TextStyle(
                        color: skin.bgColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }
}

class _TutPage {
  final String emoji, title, body;
  const _TutPage({
    required this.emoji,
    required this.title,
    required this.body,
  });
}

// ════════════════════════════════════════════════════════════════════════════
// SCREEN 3 — DIFFICULTY SELECT
// ════════════════════════════════════════════════════════════════════════════

class DifficultyScreen extends StatefulWidget {
  final void Function(Difficulty) onSelected;
  const DifficultyScreen({super.key, required this.onSelected});
  @override
  State<DifficultyScreen> createState() => _DifficultyScreenState();
}

class _DifficultyScreenState extends State<DifficultyScreen> {
  Difficulty _sel = Difficulty.normal;

  @override
  Widget build(BuildContext context) {
    final skin = activeSkinTheme;
    final cfg = diffConfigs[_sel]!;

    return Scaffold(
      backgroundColor: skin.bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(
                  Icons.arrow_back_ios,
                  color: Color(0xFF7A7A9A),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'SELECT\nDIFFICULTY',
                style: TextStyle(
                  color: Color(0xFFEEEEF5),
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 36),

              ...Difficulty.values.map((d) {
                final c = diffConfigs[d]!;
                final sel = _sel == d;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () => setState(() => _sel = d),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: sel
                            ? c.color.withOpacity(0.1)
                            : skin.surfaceColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: sel
                              ? c.color.withOpacity(0.7)
                              : const Color(0xFF2A2A3A),
                          width: sel ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(c.emoji, style: const TextStyle(fontSize: 28)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.name,
                                  style: TextStyle(
                                    color: sel
                                        ? c.color
                                        : const Color(0xFFEEEEF5),
                                    fontSize: c.name.contains('\n') ? 11 : 16,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  c.subtitle,
                                  style: const TextStyle(
                                    color: Color(0xFF7A7A9A),
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    _DiffStat(
                                      '${c.squareCount} squares',
                                      c.color,
                                      sel,
                                    ),
                                    const SizedBox(width: 8),
                                    _DiffStat('${c.gameTime}s', c.color, sel),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (sel)
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: c.color,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Color(0xFF0A0A0F),
                                size: 14,
                              ),
                            )
                          else
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF2A2A3A),
                                  width: 1.5,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              const Spacer(),

              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  widget.onSelected(_sel);
                },
                child: Container(
                  width: double.infinity,
                  height: 62,
                  decoration: BoxDecoration(
                    color: cfg.color,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: cfg.color.withOpacity(0.35),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '${cfg.emoji}  START GAME',
                      style: TextStyle(
                        color: skin.bgColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiffStat extends StatelessWidget {
  final String text;
  final Color color;
  final bool active;
  const _DiffStat(this.text, this.color, this.active);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: active ? color.withOpacity(0.15) : const Color(0xFF1C1C28),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: active ? color : const Color(0xFF7A7A9A),
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

// ════════════════════════════════════════════════════════════════════════════
// SCREEN 4 — GAME
// ════════════════════════════════════════════════════════════════════════════

class GameScreenWrapper extends StatelessWidget {
  final Difficulty difficulty;
  const GameScreenWrapper({super.key, required this.difficulty});

  @override
  Widget build(BuildContext context) {
    final game = TapGame(context: context, difficulty: difficulty);
    return Scaffold(body: GameWidget(game: game));
  }
}

class TapGame extends FlameGame {
  final BuildContext context;
  final Difficulty difficulty;
  late final DifficultyConfig cfg;
  late final SkinTheme skin;

  int score = 0;
  double timeLeft = 0;

  late TextComponent scoreVal;
  late TextComponent timerVal;

  TapGame({required this.context, required this.difficulty}) {
    cfg = diffConfigs[difficulty]!;
    skin = activeSkinTheme;
    timeLeft = cfg.gameTime.toDouble();
  }

  @override
  Future<void> onLoad() async {
    add(RectangleComponent(size: size, paint: Paint()..color = skin.bgColor));
    add(
      RectangleComponent(
        size: Vector2(size.x, 1),
        position: Vector2(0, 76),
        paint: Paint()..color = const Color(0xFF2A2A3A),
      ),
    );

    _hudLabel('SCORE', Vector2(20, 14));
    scoreVal = _hudValue('0', Vector2(20, 28), skin.accentColor);

    _hudLabel('TIME', Vector2(size.x / 2 - 18, 14));
    timerVal = _hudValue(
      cfg.gameTime.toString(),
      Vector2(size.x / 2 - 14, 28),
      const Color(0xFFEEEEF5),
    );

    add(PauseBtn(skin: skin, onPause: _pauseGame));
    for (int i = 0; i < cfg.squareCount; i++) _spawn();
    GameData.unlockAchievement('first_game');
  }

  TextComponent _hudLabel(String t, Vector2 pos) {
    final c = TextComponent(
      text: t,
      position: pos,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFF7A7A9A),
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 2,
        ),
      ),
    );
    add(c);
    return c;
  }

  TextComponent _hudValue(String t, Vector2 pos, Color color) {
    final c = TextComponent(
      text: t,
      position: pos,
      textRenderer: TextPaint(
        style: TextStyle(
          color: color,
          fontSize: 26,
          fontWeight: FontWeight.w900,
          letterSpacing: -1,
        ),
      ),
    );
    add(c);
    return c;
  }

  void _spawn() {
    add(
      Square(
        cfg: cfg,
        skin: skin,
        onTapped: (pts) {
          score += pts;
          scoreVal.text = score.toString();
          if (score >= 10) GameData.unlockAchievement('score_10');
          if (score >= 50) GameData.unlockAchievement('score_50');
          if (score >= 100) GameData.unlockAchievement('score_100');
        },
        spawnNew: _spawn,
      ),
    );
  }

  void _pauseGame() {
    pauseEngine();
    Navigator.push(
      context,
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (_, __, ___) => PauseScreen(
          skin: skin,
          onResume: () {
            Navigator.pop(context);
            resumeEngine();
          },
          onMenu: () {
            resumeEngine();
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const MenuScreen()),
              (_) => false,
            );
          },
        ),
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    timeLeft -= dt;
    timerVal.text = timeLeft.ceil().clamp(0, cfg.gameTime).toString();
    if (timeLeft <= 0) {
      timeLeft = 0;
      _endGame();
    }
  }

  void _endGame() {
    pauseEngine();
    GameData.coins += score;
    if (score > GameData.highScore) GameData.highScore = score;
    GameData.addScore(score, cfg.name.replaceAll('\n', ' '));
    if (difficulty == Difficulty.hyper) GameData.unlockAchievement('hyper_win');
    if (GameData.coins >= 500) GameData.unlockAchievement('collect_500');
    final rank = score >= 80
        ? 'S'
        : score >= 60
        ? 'A'
        : score >= 40
        ? 'B'
        : score >= 20
        ? 'C'
        : 'D';
    if (rank == 'S') GameData.unlockAchievement('rank_s');

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => GameOverScreen(score: score, difficulty: difficulty),
      ),
      (_) => false,
    );
  }
}

class Square extends PositionComponent with TapCallbacks {
  final DifficultyConfig cfg;
  final SkinTheme skin;
  final void Function(int) onTapped;
  final VoidCallback spawnNew;
  final Random _r = Random();
  double _life = 0, _maxLife = 0;
  bool _tapped = false;
  late Color _color;

  Square({
    required this.cfg,
    required this.skin,
    required this.onTapped,
    required this.spawnNew,
  });

  @override
  Future<void> onLoad() async {
    final game = findGame() as TapGame;
    final s = cfg.minSize + _r.nextDouble() * (cfg.maxSize - cfg.minSize);
    size = Vector2.all(s);
    position = Vector2(
      _r.nextDouble() * (game.size.x - s),
      _r.nextDouble() * (game.size.y - s - 88) + 88,
    );
    _maxLife = cfg.minLife + _r.nextDouble() * (cfg.maxLife - cfg.minLife);
    _color = skin.squareColors[_r.nextInt(skin.squareColors.length)];
  }

  int get _pts => ((cfg.maxSize - size.x) / (cfg.maxSize - cfg.minSize) * 9 + 1)
      .round()
      .clamp(1, 10);

  @override
  void render(Canvas canvas) {
    final progress = _life / _maxLife;
    final op = (progress > 0.65 ? (1 - progress) / 0.35 : 1.0).clamp(0.05, 1.0);
    final r = Radius.circular(size.x * 0.18);
    final rect = RRect.fromRectAndRadius(size.toRect(), r);

    canvas.drawRRect(rect, Paint()..color = _color.withOpacity(op * 0.15));
    canvas.drawRRect(
      rect,
      Paint()
        ..color = _color.withOpacity(op * 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, size.y - 4, size.x * (1 - progress), 4),
        const Radius.circular(2),
      ),
      Paint()..color = _color.withOpacity(op),
    );
    final tp = TextPainter(
      text: TextSpan(
        text: '+$_pts',
        style: TextStyle(
          color: _color.withOpacity(op),
          fontSize: size.x * 0.26,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(size.x / 2 - tp.width / 2, size.y / 2 - tp.height / 2),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _life += dt;
    if (_life >= _maxLife && !_tapped) {
      spawnNew();
      removeFromParent();
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_tapped) return;
    _tapped = true;
    onTapped(_pts);
    spawnNew();
    removeFromParent();
  }
}

class PauseBtn extends PositionComponent with TapCallbacks {
  final SkinTheme skin;
  final VoidCallback onPause;
  PauseBtn({required this.skin, required this.onPause});

  @override
  Future<void> onLoad() async {
    final game = findGame() as TapGame;
    size = Vector2(44, 44);
    position = Vector2(game.size.x - 56, 16);
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(size.toRect(), const Radius.circular(10)),
      Paint()..color = skin.surfaceColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(size.toRect(), const Radius.circular(10)),
      Paint()
        ..color = const Color(0xFF2A2A3A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    final bar = Paint()..color = skin.accentColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(13, 12, 6, 20),
        const Radius.circular(3),
      ),
      bar,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(25, 12, 6, 20),
        const Radius.circular(3),
      ),
      bar,
    );
  }

  @override
  void onTapDown(TapDownEvent event) => onPause();
}

// ════════════════════════════════════════════════════════════════════════════
// SCREEN 5 — PAUSE
// ════════════════════════════════════════════════════════════════════════════

class PauseScreen extends StatelessWidget {
  final SkinTheme skin;
  final VoidCallback onResume, onMenu;
  const PauseScreen({
    super.key,
    required this.skin,
    required this.onResume,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.7),
      body: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: skin.surfaceColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF2A2A3A)),
            boxShadow: [
              BoxShadow(
                color: skin.accentColor.withOpacity(0.1),
                blurRadius: 60,
                spreadRadius: 10,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: skin.accentColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: skin.accentColor.withOpacity(0.3)),
                ),
                child: Icon(Icons.pause, color: skin.accentColor, size: 26),
              ),
              const SizedBox(height: 20),
              const Text(
                'PAUSED',
                style: TextStyle(
                  color: Color(0xFFEEEEF5),
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 28),
              _Btn(
                label: 'RESUME',
                color: skin.accentColor,
                filled: true,
                bg: skin.surfaceColor,
                onTap: onResume,
              ),
              const SizedBox(height: 10),
              _Btn(
                label: 'MAIN MENU',
                color: const Color(0xFF7A7A9A),
                filled: false,
                bg: skin.surfaceColor,
                onTap: onMenu,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// SCREEN 6 — GAME OVER
// ════════════════════════════════════════════════════════════════════════════

class GameOverScreen extends StatelessWidget {
  final int score;
  final Difficulty difficulty;
  const GameOverScreen({
    super.key,
    required this.score,
    required this.difficulty,
  });

  String _rank() {
    if (score >= 80) return 'S';
    if (score >= 60) return 'A';
    if (score >= 40) return 'B';
    if (score >= 20) return 'C';
    return 'D';
  }

  Color _rankColor(String r) => switch (r) {
    'S' => const Color(0xFFFFD700),
    'A' => const Color(0xFF4FFFB0),
    'B' => const Color(0xFF4FC3FF),
    'C' => const Color(0xFFFFD166),
    _ => const Color(0xFFFF2D55),
  };

  @override
  Widget build(BuildContext context) {
    final cfg = diffConfigs[difficulty]!;
    final skin = activeSkinTheme;
    final rank = _rank();
    final rc = _rankColor(rank);
    final isHighScore = score == GameData.highScore && score > 0;

    return Scaffold(
      backgroundColor: skin.bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              Text(
                'GAME\nOVER',
                style: TextStyle(
                  color: cfg.color,
                  fontSize: 52,
                  fontWeight: FontWeight.w900,
                  height: 0.95,
                  letterSpacing: -2,
                ),
              ),
              const SizedBox(height: 40),

              // Score card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: skin.surfaceColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF2A2A3A)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'FINAL SCORE',
                            style: TextStyle(
                              color: Color(0xFF7A7A9A),
                              fontSize: 11,
                              letterSpacing: 2,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$score',
                            style: const TextStyle(
                              color: Color(0xFFEEEEF5),
                              fontSize: 52,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -2,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                '${cfg.emoji}  ',
                                style: const TextStyle(fontSize: 12),
                              ),
                              Text(
                                cfg.name.replaceAll('\n', ' '),
                                style: TextStyle(
                                  color: cfg.color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              if (isHighScore) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFFFFD700,
                                    ).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'NEW BEST',
                                    style: TextStyle(
                                      color: Color(0xFFFFD700),
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: rc.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: rc.withOpacity(0.4),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          rank,
                          style: TextStyle(
                            color: rc,
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Coins earned
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: skin.surfaceColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF2A2A3A)),
                ),
                child: Row(
                  children: [
                    const Text('🪙', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 10),
                    Text(
                      '+$score coins earned',
                      style: const TextStyle(
                        color: Color(0xFFEEEEF5),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Total: ${GameData.coins}',
                      style: const TextStyle(
                        color: Color(0xFF7A7A9A),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              _Btn(
                label: 'PLAY AGAIN',
                color: cfg.color,
                filled: true,
                bg: skin.bgColor,
                onTap: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GameScreenWrapper(difficulty: difficulty),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _Btn(
                label: 'MAIN MENU',
                color: const Color(0xFF7A7A9A),
                filled: false,
                bg: skin.bgColor,
                onTap: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const MenuScreen()),
                  (_) => false,
                ),
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// SCREEN 7 — LEADERBOARD
// ════════════════════════════════════════════════════════════════════════════

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final skin = activeSkinTheme;
    final board = GameData.leaderboard;

    return Scaffold(
      backgroundColor: skin.bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: Color(0xFF7A7A9A),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'LEADERBOARD',
                    style: TextStyle(
                      color: Color(0xFFEEEEF5),
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              if (board.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🏆', style: TextStyle(fontSize: 52)),
                        const SizedBox(height: 16),
                        const Text(
                          'No scores yet',
                          style: TextStyle(
                            color: Color(0xFF7A7A9A),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: board.length,
                    itemBuilder: (_, i) {
                      final entry = board[i];
                      final medal = i == 0
                          ? '🥇'
                          : i == 1
                          ? '🥈'
                          : i == 2
                          ? '🥉'
                          : '${i + 1}.';
                      final date = DateTime.parse(entry['date']);
                      final dateStr = '${date.day}/${date.month}/${date.year}';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: i == 0
                              ? const Color(0xFFFFD700).withOpacity(0.07)
                              : skin.surfaceColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: i == 0
                                ? const Color(0xFFFFD700).withOpacity(0.3)
                                : const Color(0xFF2A2A3A),
                          ),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 36,
                              child: Text(
                                medal,
                                style: const TextStyle(fontSize: 18),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${entry['score']} pts',
                                    style: const TextStyle(
                                      color: Color(0xFFEEEEF5),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '${entry['diff']}  •  $dateStr',
                                    style: const TextStyle(
                                      color: Color(0xFF7A7A9A),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// SCREEN 8 — ACHIEVEMENTS
// ════════════════════════════════════════════════════════════════════════════

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final skin = activeSkinTheme;
    final unlocked = GameData.unlockedAchievements;
    final count = unlocked.length;

    return Scaffold(
      backgroundColor: skin.bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: Color(0xFF7A7A9A),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'ACHIEVEMENTS',
                    style: TextStyle(
                      color: Color(0xFFEEEEF5),
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$count/${allAchievements.length}',
                    style: TextStyle(
                      color: skin.accentColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: skin.surfaceColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              FractionallySizedBox(
                widthFactor: allAchievements.isEmpty
                    ? 0
                    : count / allAchievements.length,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: skin.accentColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Expanded(
                child: ListView.builder(
                  itemCount: allAchievements.length,
                  itemBuilder: (_, i) {
                    final a = allAchievements[i];
                    final done = unlocked.contains(a.id);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: done
                            ? skin.accentColor.withOpacity(0.07)
                            : skin.surfaceColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: done
                              ? skin.accentColor.withOpacity(0.3)
                              : const Color(0xFF2A2A3A),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            done ? a.emoji : '🔒',
                            style: TextStyle(
                              fontSize: 28,
                              color: done ? null : const Color(0xFF3A3A5A),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  a.title,
                                  style: TextStyle(
                                    color: done
                                        ? const Color(0xFFEEEEF5)
                                        : const Color(0xFF4A4A6A),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  a.description,
                                  style: const TextStyle(
                                    color: Color(0xFF7A7A9A),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: done
                                  ? const Color(0xFFFFD700).withOpacity(0.1)
                                  : skin.surfaceColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: done
                                    ? const Color(0xFFFFD700).withOpacity(0.3)
                                    : const Color(0xFF2A2A3A),
                              ),
                            ),
                            child: Text(
                              '+${a.rewardCoins}🪙',
                              style: TextStyle(
                                color: done
                                    ? const Color(0xFFFFD700)
                                    : const Color(0xFF4A4A6A),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// SCREEN 9 — SHOP  ← ИЗМЕНЁН: анимированный фон при смене скина
// ════════════════════════════════════════════════════════════════════════════

class ShopScreen extends StatefulWidget {
  final VoidCallback onChanged;
  const ShopScreen({super.key, required this.onChanged});
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  @override
  Widget build(BuildContext context) {
    final skin = activeSkinTheme;
    final owned = GameData.ownedSkins;

    return Scaffold(
      // ← Убираем backgroundColor из Scaffold, фон теперь в AnimatedContainer
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        color: skin.bgColor,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.arrow_back_ios,
                        color: Color(0xFF7A7A9A),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'SKINS',
                      style: TextStyle(
                        color: Color(0xFFEEEEF5),
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    const Spacer(),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: skin.surfaceColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF2A2A3A)),
                      ),
                      child: Row(
                        children: [
                          const Text('🪙', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 6),
                          Text(
                            '${GameData.coins}',
                            style: TextStyle(
                              color: skin.accentColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Expanded(
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                    itemCount: allSkins.length,
                    itemBuilder: (_, i) {
                      final s = allSkins[i];
                      final isOwned = owned.contains(s.id);
                      final isActive = GameData.activeSkin == s.id;

                      return GestureDetector(
                        onTap: () {
                          if (isActive) return;
                          if (isOwned) {
                            GameData.activeSkin = s.id;
                            widget.onChanged();
                            setState(() {});
                          } else if (GameData.coins >= s.price) {
                            GameData.coins -= s.price;
                            final list = GameData.ownedSkins;
                            list.add(s.id);
                            GameData.ownedSkins = list;
                            GameData.activeSkin = s.id;
                            GameData.unlockAchievement('buy_skin');
                            widget.onChanged();
                            setState(() {});
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Not enough coins!'),
                                backgroundColor: Color(0xFF1C1C28),
                              ),
                            );
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          decoration: BoxDecoration(
                            color: isActive
                                ? s.accentColor.withOpacity(0.12)
                                : s.bgColor,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isActive
                                  ? s.accentColor
                                  : const Color(0xFF2A2A3A),
                              width: isActive ? 2 : 1,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      s.emoji,
                                      style: const TextStyle(fontSize: 28),
                                    ),
                                    const Spacer(),
                                    if (isActive)
                                      AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 300,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: s.accentColor,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          'ON',
                                          style: TextStyle(
                                            color: s.bgColor,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  s.name,
                                  style: TextStyle(
                                    color: isActive
                                        ? s.accentColor
                                        : const Color(0xFFEEEEF5),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  s.description,
                                  style: const TextStyle(
                                    color: Color(0xFF7A7A9A),
                                    fontSize: 11,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: s.squareColors
                                      .take(4)
                                      .map(
                                        (c) => Container(
                                          width: 14,
                                          height: 14,
                                          margin: const EdgeInsets.only(
                                            right: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: c,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                                const SizedBox(height: 8),
                                if (isOwned && !isActive)
                                  const Text(
                                    'TAP TO EQUIP',
                                    style: TextStyle(
                                      color: Color(0xFF7A7A9A),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1,
                                    ),
                                  )
                                else if (!isOwned)
                                  Row(
                                    children: [
                                      const Text(
                                        '🪙',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${s.price}',
                                        style: TextStyle(
                                          color: GameData.coins >= s.price
                                              ? const Color(0xFFEEEEF5)
                                              : const Color(0xFF7A7A9A),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// SCREEN 10 — SETTINGS
// ════════════════════════════════════════════════════════════════════════════

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final skin = activeSkinTheme;

    return Scaffold(
      backgroundColor: skin.bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: Color(0xFF7A7A9A),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'SETTINGS',
                    style: TextStyle(
                      color: Color(0xFFEEEEF5),
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              _SettingToggle(
                icon: '🔊',
                label: 'Sound Effects',
                subtitle: 'In-game sound feedback',
                value: GameData.soundEnabled,
                accentColor: skin.accentColor,
                surfaceColor: skin.surfaceColor,
                onChanged: (v) => setState(() => GameData.soundEnabled = v),
              ),
              const SizedBox(height: 12),
              _SettingToggle(
                icon: '📳',
                label: 'Vibration',
                subtitle: 'Haptic feedback on tap',
                value: GameData.vibrationEnabled,
                accentColor: skin.accentColor,
                surfaceColor: skin.surfaceColor,
                onChanged: (v) => setState(() => GameData.vibrationEnabled = v),
              ),

              const SizedBox(height: 28),
              const Text(
                'DATA',
                style: TextStyle(
                  color: Color(0xFF7A7A9A),
                  fontSize: 11,
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),

              _InfoRow(
                label: 'Total coins',
                value: '${GameData.coins} 🪙',
                skin: skin,
              ),
              const SizedBox(height: 10),
              _InfoRow(
                label: 'High score',
                value: '${GameData.highScore} pts',
                skin: skin,
              ),
              const SizedBox(height: 10),
              _InfoRow(
                label: 'Achievements',
                value:
                    '${GameData.unlockedAchievements.length}/${allAchievements.length}',
                skin: skin,
              ),
              const SizedBox(height: 10),
              _InfoRow(
                label: 'Skins owned',
                value: '${GameData.ownedSkins.length}/${allSkins.length}',
                skin: skin,
              ),

              const SizedBox(height: 28),

              GestureDetector(
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: skin.surfaceColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(color: Color(0xFF2A2A3A)),
                    ),
                    title: const Text(
                      'Reset All Data?',
                      style: TextStyle(color: Color(0xFFEEEEF5)),
                    ),
                    content: const Text(
                      'This will delete all scores, coins and achievements.',
                      style: TextStyle(color: Color(0xFF7A7A9A)),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'CANCEL',
                          style: TextStyle(color: Color(0xFF7A7A9A)),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          GameData.coins = 0;
                          GameData.highScore = 0;
                          GameData.activeSkin = 'default';
                          GameData.ownedSkins = ['default'];
                          Navigator.pop(context);
                          setState(() {});
                        },
                        child: const Text(
                          'RESET',
                          style: TextStyle(color: Color(0xFFFF2D55)),
                        ),
                      ),
                    ],
                  ),
                ),
                child: Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF2D55).withOpacity(0.07),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFFF2D55).withOpacity(0.2),
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      'RESET ALL DATA',
                      style: TextStyle(
                        color: Color(0xFFFF2D55),
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
              Center(
                child: Text(
                  'TAP BLITZ v1.0',
                  style: const TextStyle(
                    color: Color(0xFF3A3A5A),
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingToggle extends StatelessWidget {
  final String icon, label, subtitle;
  final bool value;
  final Color accentColor, surfaceColor;
  final ValueChanged<bool> onChanged;
  const _SettingToggle({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.accentColor,
    required this.surfaceColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    decoration: BoxDecoration(
      color: surfaceColor,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFF2A2A3A)),
    ),
    child: Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFFEEEEF5),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF7A7A9A), fontSize: 12),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: accentColor,
          inactiveTrackColor: const Color(0xFF2A2A3A),
        ),
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  final SkinTheme skin;
  const _InfoRow({
    required this.label,
    required this.value,
    required this.skin,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    decoration: BoxDecoration(
      color: skin.surfaceColor,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFF2A2A3A)),
    ),
    child: Row(
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF7A7A9A), fontSize: 13),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFFEEEEF5),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

// ════════════════════════════════════════════════════════════════════════════
// SHARED BUTTON
// ════════════════════════════════════════════════════════════════════════════

class _Btn extends StatelessWidget {
  final String label;
  final Color color;
  final bool filled;
  final Color bg;
  final VoidCallback onTap;
  const _Btn({
    required this.label,
    required this.color,
    required this.filled,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      height: 58,
      decoration: BoxDecoration(
        color: filled ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: filled ? null : Border.all(color: color.withOpacity(0.3)),
        boxShadow: filled
            ? [
                BoxShadow(
                  color: color.withOpacity(0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: filled ? bg : color,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
      ),
    ),
  );
}
