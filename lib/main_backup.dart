import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';

const navy = Color(0xFF080D1B);
const darkCard = Color(0xFF121C30);
const blue = Color(0xFF315EED);
const teal = Color(0xFF20CDB8);

const lightText = Color(0xFF111827);
const lightBody = Color(0xFF374151);
const lightMuted = Color(0xFF596579);
const darkText = Color(0xFFF9FAFB);
const darkBody = Color(0xFFE5E7EB);
const darkMuted = Color(0xFFB9C4D5);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SkilloraApp());
}

class SkilloraApp extends StatefulWidget {
  const SkilloraApp({super.key});

  static final ValueNotifier<ThemeMode> mode = ValueNotifier<ThemeMode>(
    ThemeMode.dark,
  );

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
          theme: _lightTheme(),
          darkTheme: _darkTheme(),
          home: const AuthGate(),
        );
      },
    );
  }

  ThemeData _lightTheme() {
    const scheme = ColorScheme.light(
      primary: blue,
      onPrimary: Colors.white,
      secondary: teal,
      onSecondary: lightText,
      surface: Colors.white,
      onSurface: lightText,
      error: Color(0xFFB42318),
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF4F6FB),
      canvasColor: const Color(0xFFF4F6FB),
      cardColor: Colors.white,
      dividerColor: const Color(0xFFD9DFEA),
      disabledColor: const Color(0xFF98A2B3),
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: lightText),
        displayMedium: TextStyle(color: lightText),
        displaySmall: TextStyle(color: lightText),
        headlineLarge: TextStyle(color: lightText, fontWeight: FontWeight.w800),
        headlineMedium: TextStyle(
          color: lightText,
          fontWeight: FontWeight.w800,
        ),
        headlineSmall: TextStyle(color: lightText, fontWeight: FontWeight.w700),
        titleLarge: TextStyle(color: lightText, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(color: lightText, fontWeight: FontWeight.w600),
        titleSmall: TextStyle(color: lightText, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: lightBody),
        bodyMedium: TextStyle(color: lightBody),
        bodySmall: TextStyle(color: lightMuted),
        labelLarge: TextStyle(color: lightText, fontWeight: FontWeight.w700),
        labelMedium: TextStyle(color: lightBody),
        labelSmall: TextStyle(color: lightBody),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF4F6FB),
        foregroundColor: lightText,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: lightText,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
        iconTheme: IconThemeData(color: lightText),
      ),
      iconTheme: const IconThemeData(color: lightText),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: const TextStyle(color: lightBody),
        floatingLabelStyle: const TextStyle(color: blue),
        hintStyle: const TextStyle(color: lightMuted),
        prefixIconColor: lightMuted,
        suffixIconColor: lightMuted,
        errorStyle: const TextStyle(color: Color(0xFFB42318)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD0D5DD)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD0D5DD)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: blue, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFB42318)),
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: blue,
        selectionColor: Color(0x55315EED),
        selectionHandleColor: blue,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: blue,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFB5C2F4),
          disabledForegroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(foregroundColor: blue),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: blue),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: Color(0xFFDDE6FF),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(color: lightText, fontWeight: FontWeight.w600),
        ),
        iconTheme: WidgetStatePropertyAll(IconThemeData(color: lightBody)),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: Color(0xFF172033),
        contentTextStyle: TextStyle(color: Colors.white),
      ),
    );
  }

  ThemeData _darkTheme() {
    const scheme = ColorScheme.dark(
      primary: Color(0xFF91A9FF),
      onPrimary: navy,
      secondary: teal,
      onSecondary: navy,
      surface: darkCard,
      onSurface: darkText,
      error: Color(0xFFFF8A80),
      onError: navy,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: navy,
      canvasColor: navy,
      cardColor: darkCard,
      dividerColor: const Color(0xFF2C3950),
      disabledColor: const Color(0xFF8290A8),
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: darkText),
        displayMedium: TextStyle(color: darkText),
        displaySmall: TextStyle(color: darkText),
        headlineLarge: TextStyle(color: darkText, fontWeight: FontWeight.w800),
        headlineMedium: TextStyle(color: darkText, fontWeight: FontWeight.w800),
        headlineSmall: TextStyle(color: darkText, fontWeight: FontWeight.w700),
        titleLarge: TextStyle(color: darkText, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(color: darkText, fontWeight: FontWeight.w600),
        titleSmall: TextStyle(color: darkText, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: darkBody),
        bodyMedium: TextStyle(color: darkBody),
        bodySmall: TextStyle(color: darkMuted),
        labelLarge: TextStyle(color: darkText, fontWeight: FontWeight.w700),
        labelMedium: TextStyle(color: darkBody),
        labelSmall: TextStyle(color: darkBody),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: navy,
        foregroundColor: darkText,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: darkText,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
        iconTheme: IconThemeData(color: darkText),
      ),
      iconTheme: const IconThemeData(color: darkText),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkCard,
        labelStyle: const TextStyle(color: darkBody),
        floatingLabelStyle: const TextStyle(color: Color(0xFF91A9FF)),
        hintStyle: const TextStyle(color: darkMuted),
        prefixIconColor: darkMuted,
        suffixIconColor: darkMuted,
        errorStyle: const TextStyle(color: Color(0xFFFF8A80)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF344158)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF344158)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF91A9FF), width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFFF8A80)),
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: Color(0xFF91A9FF),
        selectionColor: Color(0x5591A9FF),
        selectionHandleColor: Color(0xFF91A9FF),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: blue,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFB4C5FF),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: const Color(0xFFB4C5FF)),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: darkCard,
        indicatorColor: Color(0xFF2A3C64),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(color: darkText, fontWeight: FontWeight.w600),
        ),
        iconTheme: WidgetStatePropertyAll(IconThemeData(color: darkBody)),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: Color(0xFFF2F4F7),
        contentTextStyle: TextStyle(color: lightText),
      ),
    );
  }
}

bool get isDark => SkilloraApp.mode.value == ThemeMode.dark;

void toggleTheme() {
  SkilloraApp.mode.value = isDark ? ThemeMode.light : ThemeMode.dark;
}

class SkilloraMark extends StatelessWidget {
  final double size;

  const SkilloraMark({super.key, this.size = 54});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.29),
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
          fontSize: size * 0.58,
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
    );
  }
}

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

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();

  bool _login = true;
  bool _busy = false;
  bool _hidePassword = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  String _errorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      case 'email-already-in-use':
        return 'This email already has an account. Please log in.';
      case 'weak-password':
        return 'Use a password with at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      default:
        return e.message ?? 'Something went wrong. Please try again.';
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
        }
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = _errorMessage(e));
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      setState(() => _error = 'Enter your email address first.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset email sent.')),
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = _errorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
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
                    alignment: Alignment.topRight,
                    child: IconButton.filledTonal(
                      onPressed: toggleTheme,
                      tooltip: isDark ? 'Light mode' : 'Dark mode',
                      icon: Icon(
                        isDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Center(child: SkilloraMark(size: 68)),
                  const SizedBox(height: 16),
                  Text(
                    'Skillora',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: textColor,
                      fontSize: 36,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _login
                        ? 'Your next skill starts here.'
                        : 'Create your account and start growing.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.brightness == Brightness.light
                          ? lightBody
                          : darkBody,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: theme.dividerColor),
                      boxShadow: theme.brightness == Brightness.light
                          ? [
                              BoxShadow(
                                color: const Color(0xFF344054)
                                    .withValues(alpha: 0.07),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ]
                          : null,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _login ? 'Welcome back' : 'Create account',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: textColor,
                              fontSize: 24,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _login
                                ? 'Log in to continue to Skillora.'
                                : 'Enter your details below.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.brightness == Brightness.light
                                  ? lightBody
                                  : darkBody,
                            ),
                          ),
                          const SizedBox(height: 22),
                          if (!_login) ...[
                            TextFormField(
                              controller: _name,
                              style: TextStyle(color: textColor),
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Full name (optional)',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          TextFormField(
                            controller: _email,
                            style: TextStyle(color: textColor),
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            decoration: const InputDecoration(
                              labelText: 'Email address',
                              hintText: 'you@example.com',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: (value) {
                              final v = value?.trim() ?? '';
                              if (v.isEmpty) return 'Email is required.';
                              if (!v.contains('@') || !v.contains('.')) {
                                return 'Enter a valid email.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _password,
                            style: TextStyle(color: textColor),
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
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Password is required.';
                              }
                              if (!_login && value.length < 6) {
                                return 'Use at least 6 characters.';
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
                            const SizedBox(height: 18),
                          if (_error != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.error.withValues(
                                  alpha: 0.10,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _error!,
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                          SizedBox(
                            height: 52,
                            child: FilledButton(
                              onPressed: _busy ? null : _submit,
                              child: _busy
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(_login ? 'Log in' : 'Create account'),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  _login
                                      ? "Don't have an account?"
                                      : 'Already have an account?',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.brightness == Brightness.light
                                        ? lightBody
                                        : darkBody,
                                  ),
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
                  const SizedBox(height: 22),
                  Text(
                    'Learn something. Build something. Grow.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.brightness == Brightness.light
                          ? lightMuted
                          : darkMuted,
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

class SkilloraHome extends StatefulWidget {
  const SkilloraHome({super.key});

  @override
  State<SkilloraHome> createState() => _SkilloraHomeState();
}

class _SkilloraHomeState extends State<SkilloraHome> {
  int _index = 0;

  final List<Widget> _pages = const [
    HomeTab(),
    ExploreTab(),
    WalletTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const SkilloraMark(size: 34),
            const SizedBox(width: 10),
            Text(
              'Skillora',
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Light mode' : 'Dark mode',
            onPressed: toggleTheme,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Wallet',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = FirebaseAuth.instance.currentUser;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF355DE8), Color(0xFF176E9D)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YOUR JOURNEY STARTS HERE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Hey, ${user?.displayName?.trim().isNotEmpty == true ? user!.displayName! : 'Learner'} 👋',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontSize: 27,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Small steps today. Big skills tomorrow.',
                style: TextStyle(color: Color(0xFFEAF1FF)),
              ),
              const SizedBox(height: 22),
              const Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.white),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Keep your learning streak going!',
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
        const SizedBox(height: 26),
        Text('Your dashboard', style: theme.textTheme.titleLarge),
        const SizedBox(height: 14),
        const Row(
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.menu_book_rounded,
                title: 'Courses',
                value: '0',
                subtitle: 'In progress',
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: StatCard(
                icon: Icons.local_fire_department_rounded,
                title: 'Streak',
                value: '0 days',
                subtitle: 'Keep going',
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        Text('Quick actions', style: theme.textTheme.titleLarge),
        const SizedBox(height: 14),
        ActionTile(
          icon: Icons.explore_rounded,
          title: 'Explore skills',
          subtitle: 'Find something new to learn',
          onTap: () =>
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const ExploreTab())),
        ),
        const SizedBox(height: 12),
        const ActionTile(
          icon: Icons.account_balance_wallet_rounded,
          title: 'Your wallet',
          subtitle: 'Check your points and rewards',
        ),
      ],
    );
  }
}

class ExploreTab extends StatelessWidget {
  const ExploreTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const skills = [
      (Icons.code_rounded, 'Programming', 'Build apps and websites'),
      (Icons.palette_outlined, 'Design', 'Create beautiful experiences'),
      (Icons.campaign_outlined, 'Communication', 'Share ideas confidently'),
      (
        Icons.psychology_outlined,
        'Critical thinking',
        'Solve problems creatively',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Explore skills', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Choose an area you want to grow in.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),
        for (final skill in skills) ...[
          ActionTile(
            icon: skill.$1,
            title: skill.$2,
            subtitle: skill.$3,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${skill.$2} content is coming soon.')),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class WalletTab extends StatelessWidget {
  const WalletTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('My wallet', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Your learning rewards will appear here.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.account_balance_wallet_rounded,
                size: 42,
                color: blue,
              ),
              const SizedBox(height: 14),
              Text('0 points', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                'Complete learning activities to earn rewards.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('My profile', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            children: [
              const SkilloraMark(size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.displayName?.trim().isNotEmpty == true
                          ? user!.displayName!
                          : 'Skillora Learner',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      user?.email ?? 'No email available',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ActionTile(
          icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          title: isDark ? 'Switch to light mode' : 'Switch to dark mode',
          subtitle: 'Change the app appearance',
          onTap: toggleTheme,
        ),
        const SizedBox(height: 12),
        ActionTile(
          icon: Icons.logout_rounded,
          title: 'Log out',
          subtitle: 'Sign out of your Skillora account',
          iconColor: theme.colorScheme.error,
          onTap: () async {
            await FirebaseAuth.instance.signOut();
          },
        ),
      ],
    );
  }
}

class StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;

  const StatCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: blue, size: 26),
          const SizedBox(height: 16),
          Text(title, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 5),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 23),
          ),
          const SizedBox(height: 5),
          Text(subtitle, style: theme.textTheme.bodySmall),
        ],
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
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: blue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor ?? blue),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.brightness == Brightness.light
                            ? lightBody
                            : darkBody,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.brightness == Brightness.light
                    ? lightMuted
                    : darkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
