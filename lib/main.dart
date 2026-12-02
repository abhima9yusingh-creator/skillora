import 'ai_quiz_page.dart';
import 'progress_dashboard_page.dart';
import 'bitz_service.dart';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import 'video_call_page.dart';

import 'firebase_options.dart';

const navy = Color(0xFF080D1B);
const darkCard = Color(0xFF121C30);
const blue = Color(0xFF315EED);
const teal = Color(0xFF20CDB8);
const gold = Color(0xFFFFC857);

// Replace this with the email address used by your Firebase admin account.
const skilloraAdminEmail = 'abhima9yusingh@gmail.com';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await FirebaseAppCheck.instance.activate(
    providerAndroid: const AndroidDebugProvider(),
  );

  runApp(const SkilloraApp());
}

// ============================================================
// APP + THEME
// ============================================================

class SkilloraApp extends StatefulWidget {
  const SkilloraApp({super.key});

  static final ValueNotifier<ThemeMode> mode = ValueNotifier(ThemeMode.dark);

  @override
  State<SkilloraApp> createState() => _SkilloraAppState();
}

class _SkilloraAppState extends State<SkilloraApp> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: SkilloraApp.mode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Skillora',
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: _theme(false),
          darkTheme: _theme(true),
          home: const AuthGate(),
        );
      },
    );
  }

  ThemeData _theme(bool dark) {
    final scheme = ColorScheme.fromSeed(
      seedColor: blue,
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: dark ? const Color(0xFF91A9FF) : blue,
      secondary: teal,
      surface: dark ? darkCard : Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? navy : const Color(0xFFF4F6FB),
      cardColor: dark ? darkCard : Colors.white,
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? navy : const Color(0xFFF4F6FB),
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: dark ? Colors.white : const Color(0xFF111827),
          fontSize: 21,
          fontWeight: FontWeight.w800,
        ),
      ),
      textTheme:
          ThemeData(
            brightness: dark ? Brightness.dark : Brightness.light,
          ).textTheme.apply(
            bodyColor: dark ? const Color(0xFFE5E7EB) : const Color(0xFF374151),
            displayColor: dark ? Colors.white : const Color(0xFF111827),
          ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? darkCard : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: dark ? const Color(0xFF344158) : const Color(0xFFD0D5DD),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: blue, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: blue,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

bool get isDark => SkilloraApp.mode.value == ThemeMode.dark;

void toggleTheme() {
  SkilloraApp.mode.value = isDark ? ThemeMode.light : ThemeMode.dark;
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

class SkilloraMark extends StatelessWidget {
  final double size;

  const SkilloraMark({super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * .28),
        gradient: const LinearGradient(
          colors: [blue, teal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Text(
        'S',
        style: TextStyle(
          color: Colors.white,
          fontSize: size * .57,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

// ============================================================
// AUTH GATE
// ============================================================

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) return const SkilloraHome();
        return const AuthPage();
      },
    );
  }
}

// ============================================================
// LOGIN + SIGNUP
// ============================================================

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _login = true;
  bool _busy = false;
  bool _hidePassword = true;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String _authError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Email address valid nahi hai.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email ya password galat hai.';
      case 'email-already-in-use':
        return 'Is email se account pehle se hai.';
      case 'weak-password':
        return 'Password kam se kam 6 characters ka rakho.';
      case 'network-request-failed':
        return 'Internet connection check karo.';
      case 'too-many-requests':
        return 'Bahut attempts ho gaye. Thodi der baad try karo.';
      default:
        return e.message ?? 'Kuch galat ho gaya. Dobara try karo.';
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final email = _email.text.trim();
      final password = _password.text;

      if (_login) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        final result = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);

        final name = _name.text.trim();
        if (name.isNotEmpty) {
          await result.user?.updateDisplayName(name);
          await result.user?.reload();
        }
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() => _error = _authError(e));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unexpected error, try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _forgotPassword() async {
    final email = _email.text.trim();

    if (!email.contains('@')) {
      setState(() => _error = 'Pehle apna email enter karo.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) {
        showMessage(context, 'Password reset email bhej diya gaya hai.');
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = _authError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: toggleTheme,
                      icon: Icon(
                        isDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                      ),
                    ),
                  ),
                  const Center(child: SkilloraMark(size: 72)),
                  const SizedBox(height: 15),
                  Text(
                    'Skillora',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Learn something. Build something. Grow.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: theme.dividerColor),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _login ? 'Welcome back 👋' : 'Create account',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            _login
                                ? 'Log in and continue your journey.'
                                : 'Start sharing and learning new skills.',
                          ),
                          const SizedBox(height: 23),
                          if (!_login) ...[
                            TextFormField(
                              controller: _name,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Full name',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (v) {
                                if (!_login && (v?.trim().isEmpty ?? true)) {
                                  return 'Name enter karo.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 15),
                          ],
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            decoration: const InputDecoration(
                              labelText: 'Email address',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: (v) {
                              final value = v?.trim() ?? '';
                              if (!value.contains('@') ||
                                  !value.contains('.')) {
                                return 'Valid email enter karo.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 15),
                          TextFormField(
                            controller: _password,
                            obscureText: _hidePassword,
                            autofillHints: [
                              _login
                                  ? AutofillHints.password
                                  : AutofillHints.newPassword,
                            ],
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _hidePassword = !_hidePassword,
                                ),
                                icon: Icon(
                                  _hidePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Password enter karo.';
                              }
                              if (!_login && v.length < 6) {
                                return 'Kam se kam 6 characters chahiye.';
                              }
                              return null;
                            },
                          ),
                          if (_login)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _busy ? null : _forgotPassword,
                                child: const Text('Forgot password?'),
                              ),
                            )
                          else
                            const SizedBox(height: 17),
                          if (_error != null) ...[
                            Text(
                              _error!,
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                            const SizedBox(height: 12),
                          ],
                          FilledButton(
                            onPressed: _busy ? null : _submit,
                            child: _busy
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(_login ? 'Log in' : 'Create account'),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  _login
                                      ? 'New to Skillora?'
                                      : 'Already have an account?',
                                ),
                              ),
                              TextButton(
                                onPressed: _busy
                                    ? null
                                    : () => setState(() {
                                        _login = !_login;
                                        _error = null;
                                      }),
                                child: Text(_login ? 'Sign up' : 'Log in'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// HOME + BOTTOM NAVIGATION
// ============================================================

class SkilloraHome extends StatefulWidget {
  const SkilloraHome({super.key});

  @override
  State<SkilloraHome> createState() => _SkilloraHomeState();
}

class _SkilloraHomeState extends State<SkilloraHome> {
  int _index = 0;

  void _openTeachForm() {
    showTeachSkillForm(context);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeTab(
        onOpenWallet: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const WalletTab()),
          );
        },
      ),
      const ExploreTab(),
      const RankingsTab(),
      const ProfileTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const SkilloraMark(size: 36),
            const SizedBox(width: 10),
            const Text('Skillora'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Light mode' : 'Dark mode',
            onPressed: toggleTheme,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(index: _index, children: pages),
      floatingActionButton: FloatingActionButton(
        heroTag: 'teachSkillFab',
        onPressed: _openTeachForm,
        backgroundColor: teal,
        foregroundColor: navy,
        elevation: 5,
        shape: const CircleBorder(),
        tooltip: 'Teach a Skill',
        child: const Icon(Icons.add_rounded, size: 34),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        height: 74,
        padding: EdgeInsets.zero,
        shape: const CircularNotchedRectangle(),
        notchMargin: 9,
        child: Row(
          children: [
            _navItem(Icons.home_outlined, Icons.home_rounded, 'Home', 0),
            _navItem(
              Icons.explore_outlined,
              Icons.explore_rounded,
              'Explore',
              1,
            ),
            const Spacer(),
            _navItem(
              Icons.emoji_events_outlined,
              Icons.emoji_events_rounded,
              'Rankings',
              2,
            ),
            _navItem(
              Icons.person_outline_rounded,
              Icons.person_rounded,
              'Profile',
              3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    IconData selectedIcon,
    String label,
    int index,
  ) {
    final selected = _index == index;
    final color = selected ? blue : Theme.of(context).colorScheme.onSurface;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _index = index),
        child: SizedBox(
          height: 70,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? selectedIcon : icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w900 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// HOME DASHBOARD
// ============================================================

class HomeTab extends StatelessWidget {
  final VoidCallback onOpenWallet;

  const HomeTab({super.key, required this.onOpenWallet});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final theme = Theme.of(context);
    final name = user?.displayName?.trim();
    final greeting = name != null && name.isNotEmpty ? name : 'Learner';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(23),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF315EED), Color(0xFF176E9D)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: gold, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'YOUR SKILL JOURNEY',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Hey, $greeting 👋',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Learn new skills. Share your talent. Earn Bitz.',
                style: TextStyle(color: Colors.white70, height: 1.5),
              ),
              const SizedBox(height: 22),
              const Row(
                children: [
                  Icon(Icons.local_fire_department_rounded, color: gold),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your next big skill starts today!',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.account_balance_wallet_rounded,
                title: 'My Bitz',
                value: '0',
                subtitle: 'Available balance',
                color: teal,
                onTap: onOpenWallet,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: StatCard(
                icon: Icons.menu_book_rounded,
                title: 'Skills',
                value: '0',
                subtitle: 'Learning activity',
                color: blue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        Text('Quick actions', style: theme.textTheme.titleLarge),
        const SizedBox(height: 13),
        ActionTile(
          icon: Icons.account_balance_wallet_rounded,
          title: 'My Bitz wallet',
          subtitle: 'View your balance and rewards',
          onTap: onOpenWallet,
        ),
        const SizedBox(height: 12),
        ActionTile(
          icon: Icons.add_circle_outline_rounded,
          title: 'Teach a Skill',
          subtitle: 'Share your knowledge with others',
          onTap: () => showTeachSkillForm(context),
        ),
        const SizedBox(height: 12),
        ActionTile(
          icon: Icons.auto_awesome_rounded,
          title: 'AI Quiz Generator',
          subtitle: 'Generate a quiz with AI and test your knowledge',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AiQuizPage()),
            );
          },
        ),
        const SizedBox(height: 12),
        ActionTile(
          icon: Icons.insights_rounded,
          title: 'Learning Progress',
          subtitle: 'Track quiz scores and topic performance',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProgressDashboardPage()),
            );
          },
        ),
        const SizedBox(height: 12),
        ActionTile(
          icon: Icons.emoji_events_rounded,
          title: 'Skill rankings',
          subtitle: 'Check out the leaderboard',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RankingsTab()),
          ),
        ),
        const SizedBox(height: 24),
        Text('Popular skill categories', style: theme.textTheme.titleLarge),
        const SizedBox(height: 13),
        const Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            CategoryChip(icon: Icons.code_rounded, label: 'Technology'),
            CategoryChip(icon: Icons.palette_outlined, label: 'Design'),
            CategoryChip(
              icon: Icons.business_center_outlined,
              label: 'Business',
            ),
            CategoryChip(icon: Icons.campaign_outlined, label: 'Communication'),
          ],
        ),
      ],
    );
  }
}

// ============================================================
// EXPLORE
// ============================================================

class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  final _search = TextEditingController();
  String _category = 'All';

  static const _categories = <String>[
    'All',
    'Technology',
    'Design',
    'Business',
    'Creative',
    'Communication',
    'Personal Growth',
    'Other',
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'technology':
        return Icons.code_rounded;
      case 'design':
        return Icons.palette_outlined;
      case 'business':
        return Icons.business_center_outlined;
      case 'creative':
        return Icons.brush_outlined;
      case 'communication':
        return Icons.campaign_outlined;
      case 'personal growth':
        return Icons.psychology_outlined;
      default:
        return Icons.lightbulb_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _search.text.trim().toLowerCase();
    final skillsStream = FirebaseFirestore.instance
        .collection('skills')
        .where('status', isEqualTo: 'approved')
        .snapshots();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Explore skills', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 7),
        Text(
          'Find a skill you want to learn.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search skills...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _search.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 15),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _categories.map((category) {
              final selected = _category == category;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  onSelected: (_) => setState(() => _category = category),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 17),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: skillsStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.cloud_off_rounded, size: 38),
                    const SizedBox(height: 10),
                    const Text('Could not load skills from Firebase.'),
                    const SizedBox(height: 6),
                    Text(
                      'Check your internet connection and Firestore read rules.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final docs = snapshot.data?.docs ?? [];
            final skills = docs
                .map((doc) {
                  final data = doc.data();
                  return SkillItem(
                    id: doc.id,
                    icon: _iconForCategory(
                      data['category'] as String? ?? 'Other',
                    ),
                    title: data['title'] as String? ?? 'Untitled skill',
                    description: data['description'] as String? ?? '',
                    category: data['category'] as String? ?? 'Other',
                    teacherEmail: data['teacherEmail'] as String? ?? '',
                    teacherId: data['teacherId'] as String? ?? '',
                  );
                })
                .where((skill) {
                  final matchesSearch =
                      skill.title.toLowerCase().contains(query) ||
                      skill.description.toLowerCase().contains(query) ||
                      skill.category.toLowerCase().contains(query);
                  final matchesCategory =
                      _category == 'All' || skill.category == _category;
                  return matchesSearch && matchesCategory;
                })
                .toList();

            if (skills.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.search_off_rounded, size: 42),
                    const SizedBox(height: 10),
                    Text(
                      docs.isEmpty
                          ? 'No approved skills yet.'
                          : 'No matching skills found.',
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      docs.isEmpty
                          ? 'New skill submissions appear here after they are approved.'
                          : 'Try another search or category.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${skills.length} ${skills.length == 1 ? 'skill' : 'skills'}',
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                const SizedBox(height: 12),
                for (final skill in skills) ...[
                  ActionTile(
                    icon: skill.icon,
                    title: skill.title,
                    subtitle: '${skill.category} • ${skill.description}',
                    onTap: () => _showSkillDetails(context, skill),
                  ),
                  const SizedBox(height: 11),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Future<void> _chooseScheduleAndSend(
    BuildContext context,
    SkillItem skill,
  ) async {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'Choose your preferred class date',
      confirmText: 'Continue',
    );

    if (selectedDate == null || !mounted) return;

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 17, minute: 0),
      helpText: 'Choose your preferred class time',
    );

    if (selectedTime == null || !mounted) return;

    final scheduledAt = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    if (!scheduledAt.isAfter(DateTime.now().add(const Duration(minutes: 4)))) {
      showMessage(context, 'Please choose a future date and time.');
      return;
    }

    await _sendEnrollmentRequest(context, skill, scheduledAt);
  }

  Future<void> _sendEnrollmentRequest(
    BuildContext context,
    SkillItem skill,
    DateTime scheduledAt,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      showMessage(context, 'Please log in to request enrollment.');
      return;
    }

    if (skill.id.isEmpty || skill.teacherId.isEmpty) {
      showMessage(context, 'Skill information is incomplete.');
      return;
    }

    if (user.uid == skill.teacherId) {
      showMessage(context, 'You cannot enroll in your own skill.');
      return;
    }

    final requestId = '${skill.id}_${user.uid}';
    final requestRef = FirebaseFirestore.instance
        .collection('enrollmentRequests')
        .doc(requestId);

    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final existingRequest = await transaction.get(requestRef);

        if (existingRequest.exists) {
          throw Exception('REQUEST_ALREADY_EXISTS');
        }

        transaction.set(requestRef, {
          'skillId': skill.id,
          'skillTitle': skill.title,
          'skillCategory': skill.category,
          'studentId': user.uid,
          'studentEmail': user.email ?? '',
          'studentName': user.displayName ?? '',
          'teacherId': skill.teacherId,
          'teacherEmail': skill.teacherEmail,
          'scheduledAt': Timestamp.fromDate(scheduledAt),
          'durationMinutes': 60,
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });
      });

      if (!context.mounted) return;
      Navigator.of(context).pop();
      showMessage(context, 'Enrollment request sent to the teacher!');
    } on FirebaseException catch (error) {
      if (!context.mounted) return;

      showMessage(
        context,
        'Request failed: ${error.code} — ${error.message ?? "Check Firestore rules."}',
      );
    } catch (error) {
      if (!context.mounted) return;

      if (error.toString().contains('REQUEST_ALREADY_EXISTS')) {
        showMessage(context, 'You have already sent a request for this skill.');
      } else {
        showMessage(context, 'Unexpected error: $error');
      }
    }
  }

  void _showSkillDetails(BuildContext context, SkillItem skill) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(skill.icon, size: 40, color: blue),
            const SizedBox(height: 15),
            Text(
              skill.title,
              style: Theme.of(sheetContext).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(skill.description),
            const SizedBox(height: 12),
            CategoryChip(icon: Icons.category_outlined, label: skill.category),
            if (skill.teacherEmail.isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.person_outline_rounded, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Teacher: ${skill.teacherEmail}')),
                ],
              ),
            ],
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _chooseScheduleAndSend(context, skill),
                icon: const Icon(Icons.calendar_month_rounded),
                label: const Text('Choose Date & Time'),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose a preferred date and time. The teacher must accept your request before the class is confirmed.',
              style: Theme.of(sheetContext).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class SkillItem {
  final String id;
  final IconData icon;
  final String title;
  final String description;
  final String category;
  final String teacherEmail;
  final String teacherId;

  const SkillItem({
    required this.id,
    required this.icon,
    required this.title,
    required this.description,
    required this.category,
    required this.teacherEmail,
    required this.teacherId,
  });
}

// ============================================================
// RANKINGS / LEADERBOARD
// ============================================================

class RankingsTab extends StatelessWidget {
  const RankingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Rankings', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 7),
        Text(
          'Every skill you share can help you rise.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF315EED), Color(0xFF176E9D)],
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: const Column(
            children: [
              Icon(Icons.emoji_events_rounded, color: gold, size: 55),
              SizedBox(height: 10),
              Text(
                'SKILLORA LEADERBOARD',
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                  fontSize: 11,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Learn. Share. Rise.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Live rankings • Verified Bitz',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        Text('Top learners', style: theme.textTheme.titleLarge),
        const SizedBox(height: 13),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: BitzService.watchLeaderboard(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text(
                'Could not load rankings. Check your Firestore Rules.',
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data?.docs ?? [];

            if (docs.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'No verified Bitz yet. Rankings will appear here '
                  'when verified rewards are added.',
                ),
              );
            }

            int previousBitz = -1;
            int rank = 0;

            return Column(
              children: [
                for (int i = 0; i < docs.length; i++)
                  Builder(
                    builder: (context) {
                      final data = docs[i].data();
                      final bitz = (data['verifiedBitz'] as num?)?.toInt() ?? 0;
                      final name =
                          data['displayName'] as String? ?? 'Skillora Learner';

                      if (i == 0 || bitz != previousBitz) {
                        rank = i + 1;
                      }
                      previousBitz = bitz;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: theme.dividerColor),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: rank == 1
                                      ? gold.withValues(alpha: 0.20)
                                      : blue.withValues(alpha: 0.12),
                                ),
                                child: Text(
                                  '#$rank',
                                  style: TextStyle(
                                    color: rank == 1 ? gold : blue,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              CircleAvatar(
                                backgroundColor: teal.withValues(alpha: 0.15),
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                                  style: const TextStyle(
                                    color: teal,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  name,
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              const Icon(
                                Icons.bolt_rounded,
                                color: gold,
                                size: 19,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '$bitz Bitz',
                                style: const TextStyle(
                                  color: teal,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        Text(
          'Only verified Bitz count toward official rankings.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

// ============================================================
// BITZ WALLET
// ============================================================

class WalletTab extends StatefulWidget {
  const WalletTab({super.key});

  @override
  State<WalletTab> createState() => _WalletTabState();
}

class _WalletTabState extends State<WalletTab> {
  late final Future<void> _walletSetup;

  @override
  void initState() {
    super.initState();
    _walletSetup = BitzService.ensureWallet();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('My Bitz Wallet')),
      body: FutureBuilder<void>(
        future: _walletSetup,
        builder: (context, setupSnapshot) {
          if (setupSnapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not set up your wallet.\n'
                  '${setupSnapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (setupSnapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: BitzService.watchMyWallet(),
            builder: (context, walletSnapshot) {
              if (walletSnapshot.hasError) {
                return const Center(child: Text('Could not load your wallet.'));
              }

              if (!walletSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final wallet = walletSnapshot.data!.data() ?? {};
              final verified = (wallet['verifiedBitz'] as num?)?.toInt() ?? 0;

              return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: BitzService.watchMyClaims(),
                builder: (context, claimsSnapshot) {
                  if (claimsSnapshot.hasError) {
                    return const Center(
                      child: Text('Could not load unverified reward claims.'),
                    );
                  }

                  if (!claimsSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final claims = claimsSnapshot.data!.docs;
                  final unverified = claims.fold<int>(
                    0,
                    (total, claim) =>
                        total + ((claim.data()['bitz'] as num?)?.toInt() ?? 0),
                  );

                  return ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        'Your rewards',
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Keep learning and sharing your skills.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF315EED), Color(0xFF176E9D)],
                          ),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.bolt_rounded,
                              color: gold,
                              size: 35,
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'VERIFIED BITZ',
                              style: TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.4,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              '$verified Bitz',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 35,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Only verified rewards appear in official rankings.',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: theme.dividerColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Unverified Bitz',
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$unverified Bitz',
                              style: theme.textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${claims.length} reward claim(s). '
                              'These are client-reported estimates, '
                              'not verified rewards.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text('Ways to earn', style: theme.textTheme.titleLarge),
                      const SizedBox(height: 14),
                      const ActionTile(
                        icon: Icons.school_outlined,
                        title: 'Learn a new skill',
                        subtitle: 'Quiz rewards can be tracked as unverified.',
                      ),
                      const SizedBox(height: 12),
                      const ActionTile(
                        icon: Icons.share_outlined,
                        title: 'Teach a skill',
                        subtitle: 'Class rewards need verification.',
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
// ============================================================
// PROFILE
// ============================================================

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final theme = Theme.of(context);
    final name = user?.displayName?.trim();
    final displayName = name != null && name.isNotEmpty
        ? name
        : 'Skillora Learner';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('My profile', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            children: [
              const SkilloraMark(size: 57),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      user?.email ?? 'No email',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if ((user?.email ?? '').toLowerCase() ==
            skilloraAdminEmail.toLowerCase()) ...[
          ActionTile(
            icon: Icons.admin_panel_settings_rounded,
            title: 'Skill approvals',
            subtitle: 'Review pending teacher submissions',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminApprovalsPage()),
              );
            },
          ),
          const SizedBox(height: 12),
        ],

        const SizedBox(height: 12),
        ActionTile(
          icon: Icons.event_note_rounded,
          title: 'My Learning Requests',
          subtitle: 'Track teacher responses and class schedules',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StudentRequestsPage()),
            );
          },
        ),

        const SizedBox(height: 12),
        ActionTile(
          icon: Icons.school_rounded,
          title: 'Teacher Requests',
          subtitle: 'Review student requests to learn your skills',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TeacherRequestsPage()),
            );
          },
        ),

        const SizedBox(height: 20),
        ActionTile(
          icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          title: isDark ? 'Light mode' : 'Dark mode',
          subtitle: 'Change app appearance',
          onTap: toggleTheme,
        ),
        const SizedBox(height: 12),
        ActionTile(
          icon: Icons.lock_reset_rounded,
          title: 'Reset password',
          subtitle: 'Send a password reset email',
          onTap: () async {
            final email = user?.email;
            if (email == null || email.isEmpty) {
              showMessage(context, 'Account email unavailable.');
              return;
            }

            try {
              await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
              if (context.mounted) {
                showMessage(context, 'Password reset email sent.');
              }
            } on FirebaseAuthException catch (e) {
              if (context.mounted) {
                showMessage(
                  context,
                  e.message ?? 'Could not send reset email.',
                );
              }
            }
          },
        ),
        const SizedBox(height: 12),
        ActionTile(
          icon: Icons.logout_rounded,
          title: 'Log out',
          subtitle: 'Sign out of your Skillora account',
          iconColor: theme.colorScheme.error,
          onTap: () async {
            try {
              await FirebaseAuth.instance.signOut();
            } on FirebaseAuthException catch (e) {
              if (context.mounted) {
                showMessage(context, e.message ?? 'Logout failed.');
              }
            }
          },
        ),
      ],
    );
  }
}

class StudentRequestsPage extends StatelessWidget {
  const StudentRequestsPage({super.key});

  String _formatDateTime(dynamic value) {
    if (value is! Timestamp) return 'Schedule not available';
    final date = value.toDate().toLocal();
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$day/$month/${date.year} • $hour:$minute $period';
  }

  Color _statusColor(String status, BuildContext context) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Theme.of(context).colorScheme.error;
      default:
        return gold;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'approved':
        return 'ACCEPTED';
      case 'rejected':
        return 'REJECTED';
      default:
        return 'PENDING';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final theme = Theme.of(context);

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please log in again.')));
    }

    final requestsStream = FirebaseFirestore.instance
        .collection('enrollmentRequests')
        .where('studentId', isEqualTo: user.uid)
        .snapshots();

    return Scaffold(
      appBar: AppBar(title: const Text('My Learning Requests')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: requestsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load your requests.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final requests = [...(snapshot.data?.docs ?? [])];
          requests.sort((a, b) {
            final aDate = a.data()['createdAt'];
            final bDate = b.data()['createdAt'];
            final aMillis = aDate is Timestamp
                ? aDate.millisecondsSinceEpoch
                : 0;
            final bMillis = bDate is Timestamp
                ? bDate.millisecondsSinceEpoch
                : 0;
            return bMillis.compareTo(aMillis);
          });

          if (requests.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.event_note_rounded,
                      size: 56,
                      color: theme.colorScheme.secondary,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'No learning requests yet',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Explore skills and choose a date and time to send your first request.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final data = requests[index].data();
              final skillTitle =
                  data['skillTitle'] as String? ?? 'Unknown skill';
              final teacherEmail = data['teacherEmail'] as String? ?? 'Teacher';
              final status = data['status'] as String? ?? 'pending';
              final duration = data['durationMinutes'] as int? ?? 60;
              final statusColor = _statusColor(status, context);

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: blue.withValues(alpha: .13),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.menu_book_rounded,
                              color: blue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  skillTitle,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Teacher: $teacherEmail',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          const Icon(Icons.calendar_month_rounded, size: 19),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(_formatDateTime(data['scheduledAt'])),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          const Icon(Icons.timelapse_rounded, size: 19),
                          const SizedBox(width: 8),
                          Text('$duration-minute preferred session'),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: .13),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: statusColor.withValues(alpha: .5),
                              ),
                            ),
                            child: Text(
                              _statusLabel(status),
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.w900,
                                fontSize: 11,
                                letterSpacing: .5,
                              ),
                            ),
                          ),
                          if (status == 'approved') ...[
                            FilledButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => VideoCallPage(
                                      callID: requests[index].id,
                                      userID: user.uid,
                                      userName:
                                          user.displayName?.trim().isNotEmpty ==
                                              true
                                          ? user.displayName!.trim()
                                          : (user.email ?? 'Learner'),
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.video_call_rounded),
                              label: const Text('Join Video Call'),
                            ),
                            const Text(
                              'Teacher accepted your request!',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ] else if (status == 'rejected')
                            const Text('Try another skill or teacher.')
                          else
                            const Text('Waiting for teacher response.'),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class TeacherRequestsPage extends StatelessWidget {
  const TeacherRequestsPage({super.key});

  Future<void> _respond(
    BuildContext context,
    String requestId,
    String status,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('enrollmentRequests')
          .doc(requestId)
          .update({
            'status': status,
            'reviewedAt': FieldValue.serverTimestamp(),
          });

      if (context.mounted) {
        showMessage(
          context,
          status == 'approved'
              ? 'Student request accepted!'
              : 'Student request rejected.',
        );
      }
    } on FirebaseException catch (e) {
      if (context.mounted) {
        showMessage(context, 'Could not update request: ${e.code}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final theme = Theme.of(context);

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please log in again.')));
    }

    final requestsStream = FirebaseFirestore.instance
        .collection('enrollmentRequests')
        .where('teacherId', isEqualTo: user.uid)
        .snapshots();

    return Scaffold(
      appBar: AppBar(title: const Text('Teacher Requests')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: requestsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load requests.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final requests = snapshot.data?.docs ?? [];

          if (requests.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.inbox_rounded, size: 52),
                    const SizedBox(height: 12),
                    Text(
                      'No pending requests yet',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Student requests for your skills will appear here.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final doc = requests[index];
              final data = doc.data();
              final skillTitle =
                  data['skillTitle'] as String? ?? 'Unknown skill';
              final studentId =
                  data['studentId'] as String? ?? 'Unknown student';

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        skillTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Student: ${data['studentName'] as String? ?? 'Learner'}',
                      ),
                      Text('Student ID: $studentId'),
                      const SizedBox(height: 10),
                      Builder(
                        builder: (context) {
                          final scheduledAt = data['scheduledAt'];
                          if (scheduledAt is Timestamp) {
                            final date = scheduledAt.toDate().toLocal();
                            final dateText =
                                '${date.day.toString().padLeft(2, '0')}/'
                                '${date.month.toString().padLeft(2, '0')}/'
                                '${date.year}';
                            final hour = date.hour % 12 == 0
                                ? 12
                                : date.hour % 12;
                            final minute = date.minute.toString().padLeft(
                              2,
                              '0',
                            );
                            final period = date.hour >= 12 ? 'PM' : 'AM';
                            final duration =
                                data['durationMinutes'] as int? ?? 60;
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.event_available_rounded,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Preferred: $dateText at $hour:$minute $period'
                                    ' • $duration minutes',
                                  ),
                                ),
                              ],
                            );
                          }
                          return const Text('Preferred schedule not provided.');
                        },
                      ),
                      const SizedBox(height: 16),
                      if ((data['status'] as String? ?? 'pending') == 'pending')
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () =>
                                    _respond(context, doc.id, 'approved'),
                                icon: const Icon(Icons.check_rounded),
                                label: const Text('Accept'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    _respond(context, doc.id, 'rejected'),
                                icon: const Icon(Icons.close_rounded),
                                label: const Text('Reject'),
                              ),
                            ),
                          ],
                        )
                      else if ((data['status'] as String? ?? 'pending') ==
                          'approved') ...[
                        const Text(
                          'Request accepted',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => VideoCallPage(
                                    callID: doc.id,
                                    userID: user.uid,
                                    userName:
                                        user.displayName?.trim().isNotEmpty ==
                                            true
                                        ? user.displayName!.trim()
                                        : (user.email ?? 'Teacher'),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.video_call_rounded),
                            label: const Text('Join Video Call'),
                          ),
                        ),
                      ] else
                        const Text('Request rejected'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ============================================================
// ADMIN: SKILL APPROVALS
// ============================================================

class AdminApprovalsPage extends StatelessWidget {
  const AdminApprovalsPage({super.key});

  Future<void> _reviewSkill(
    BuildContext context, {
    required String skillId,
    required String title,
    required String status,
  }) async {
    final action = status == 'approved' ? 'approve' : 'reject';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${action == 'approve' ? 'Approve' : 'Reject'} skill?'),
        content: Text('Do you want to $action "$title"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(action == 'approve' ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    try {
      await FirebaseFirestore.instance.collection('skills').doc(skillId).update(
        {
          'status': status,
          'reviewedAt': FieldValue.serverTimestamp(),
          'reviewedBy': user?.email,
        },
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '"$title" ${status == 'approved' ? 'approved' : 'rejected'}.',
            ),
          ),
        );
      }
    } on FirebaseException catch (error) {
      if (!context.mounted) return;
      final message = error.code == 'permission-denied'
          ? 'Permission denied. Check the admin email and Firestore rules.'
          : 'Could not update this skill (${error.code}).';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Something went wrong. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pendingSkills = FirebaseFirestore.instance
        .collection('skills')
        .where('status', isEqualTo: 'pending')
        .snapshots();

    return Scaffold(
      appBar: AppBar(title: const Text('Skill approvals')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: pendingSkills,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load pending skills. Check that this account is configured as admin and Firestore rules are published.\n\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.task_alt_rounded,
                      size: 54,
                      color: theme.colorScheme.secondary,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'All caught up!',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'There are no skills waiting for approval.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(18),
            itemCount: docs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();
              final title = data['title'] as String? ?? 'Untitled skill';
              final category = data['category'] as String? ?? 'Other';
              final description = data['description'] as String? ?? '';
              final teacherEmail =
                  data['teacherEmail'] as String? ?? 'Unknown teacher';

              return Card(
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: theme.colorScheme.primaryContainer,
                            child: Icon(
                              Icons.lightbulb_outline_rounded,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$category • $teacherEmail',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.hourglass_top_rounded, color: gold),
                        ],
                      ),
                      if (description.isNotEmpty) ...[
                        const SizedBox(height: 13),
                        Text(description),
                      ],
                      const SizedBox(height: 17),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _reviewSkill(
                                context,
                                skillId: doc.id,
                                title: title,
                                status: 'rejected',
                              ),
                              icon: const Icon(Icons.close_rounded),
                              label: const Text('Reject'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: theme.colorScheme.error,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => _reviewSkill(
                                context,
                                skillId: doc.id,
                                title: title,
                                status: 'approved',
                              ),
                              icon: const Icon(Icons.check_rounded),
                              label: const Text('Approve'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ============================================================
// TEACH A SKILL FORM
// ============================================================

void showTeachSkillForm(BuildContext context) {
  showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const _TeachSkillSheet(),
  ).then((title) {
    if (title == null || !context.mounted) return;

    showMessage(context, '"$title" submitted successfully for review!');
  });
}

class _TeachSkillSheet extends StatefulWidget {
  const _TeachSkillSheet();

  @override
  State<_TeachSkillSheet> createState() => _TeachSkillSheetState();
}

class _TeachSkillSheetState extends State<_TeachSkillSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _category = 'Technology';
  bool _isSubmitting = false;

  static const _categories = <String>[
    'Technology',
    'Design',
    'Business',
    'Creative',
    'Communication',
    'Personal Growth',
    'Other',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_isSubmitting) return;

    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in before submitting a skill.'),
        ),
      );
      return;
    }

    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    setState(() => _isSubmitting = true);

    try {
      await FirebaseFirestore.instance.collection('skills').add({
        'title': title,
        'category': _category,
        'description': description,
        'teacherId': user.uid,
        'teacherEmail': user.email,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      Navigator.of(context).pop(title);
    } on FirebaseException catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      final message = error.code == 'permission-denied'
          ? 'Permission denied. Check your Firestore security rules.'
          : 'Could not submit skill (${error.code}). Please try again.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const SkilloraMark(size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Teach a Skill',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close form',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Share what you know and help others grow.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 22),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 60,
                decoration: const InputDecoration(
                  labelText: 'Skill name',
                  hintText: 'e.g. Flutter Development',
                  prefixIcon: Icon(Icons.lightbulb_outline_rounded),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final title = value?.trim() ?? '';
                  if (title.isEmpty) return 'Skill name is required.';
                  if (title.length < 3) return 'Enter at least 3 characters.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((item) {
                  return DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null && mounted) {
                    setState(() => _category = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 5,
                maxLength: 300,
                decoration: const InputDecoration(
                  labelText: 'Skill description',
                  hintText: 'What will learners discover?',
                  alignLabelWithHint: true,
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 48),
                    child: Icon(Icons.notes_rounded),
                  ),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final description = value?.trim() ?? '';
                  if (description.length < 10) {
                    return 'Description must be at least 10 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _isSubmitting ? null : _submitForm,
                icon: const Icon(Icons.send_rounded),
                label: Text(_isSubmitting ? 'Submitting…' : 'Submit Skill'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Category: $_category',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// REUSABLE UI WIDGETS
// ============================================================

class StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    this.color = blue,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(21),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(21),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 27),
              const SizedBox(height: 15),
              Text(title, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 5),
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(subtitle, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Color? iconColor;

  const ActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            children: [
              Container(
                width: 47,
                height: 47,
                decoration: BoxDecoration(
                  color: (iconColor ?? blue).withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor ?? blue),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurface.withValues(alpha: .55),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const CategoryChip({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 17, color: blue),
      label: Text(label),
      side: BorderSide(color: Theme.of(context).dividerColor),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
