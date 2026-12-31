import 'package:material_ui/material_ui.dart';

import 'providers/auth_controller.dart';
import 'providers/learning_controller.dart';
import 'providers/settings_controller.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'services/preferences_service.dart';
import 'theme/theme.dart';

class TransliaApp extends StatefulWidget {
  const TransliaApp({
    super.key,
    this.initialThemeMode = ThemeMode.system,
    this.showSplash = true,
    this.showOnboarding,
    this.showLogin = true,
    this.splashDuration = const Duration(milliseconds: 2400),
    this.preferencesService = const PreferencesService(),
    this.authController,
    this.learningController,
    this.settingsController,
  });

  final ThemeMode initialThemeMode;
  final bool showSplash;

  /// Overrides persisted onboarding state when non-null (useful in tests and
  /// previews). When `null`, reads [PreferencesService.hasCompletedOnboarding].
  final bool? showOnboarding;

  /// Whether to require [LoginScreen] when no active session is restored.
  final bool showLogin;
  final Duration splashDuration;
  final PreferencesService preferencesService;

  /// Optional injected [AuthController] (useful for tests).
  final AuthController? authController;

  /// Optional injected [LearningController] (useful for tests).
  final LearningController? learningController;

  /// Optional injected [AppSettingsController] (useful for tests).
  final AppSettingsController? settingsController;

  @override
  State<TransliaApp> createState() => _TransliaAppState();
}

class _TransliaAppState extends State<TransliaApp> {
  late final AuthController _authController;
  late final bool _ownsAuthController;
  late final LearningController _learningController;
  late final bool _ownsLearningController;
  late final AppSettingsController _settingsController;
  late final bool _ownsSettingsController;
  bool? _onboardingCompleted;

  @override
  void initState() {
    super.initState();
    _ownsAuthController = widget.authController == null;
    _authController = widget.authController ?? AuthController();
    _ownsLearningController = widget.learningController == null;
    _learningController = widget.learningController ?? LearningController();
    _ownsSettingsController = widget.settingsController == null;
    _settingsController = widget.settingsController ??
        AppSettingsController(
          preferencesService: widget.preferencesService,
          initialThemeMode: widget.initialThemeMode,
        );

    if (widget.showOnboarding != null) {
      _onboardingCompleted = !widget.showOnboarding!;
    }
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final futures = <Future<void>>[
      if (!_authController.isInitialized) _authController.initialize(),
      if (!_learningController.isInitialized) _learningController.initialize(),
      if (!_settingsController.isInitialized)
        _settingsController.initialize(
          respectInitialTheme: widget.initialThemeMode != ThemeMode.system,
        ),
      if (widget.showOnboarding == null) _loadOnboardingState(),
    ];
    if (futures.isNotEmpty) {
      await Future.wait(futures);
      if (mounted) setState(() {});
    }
  }

  Future<void> _loadOnboardingState() async {
    final completed = await widget.preferencesService.hasCompletedOnboarding();
    if (!mounted) return;
    setState(() => _onboardingCompleted = completed);
  }

  @override
  void dispose() {
    if (_ownsAuthController) {
      _authController.dispose();
    }
    if (_ownsLearningController) {
      _learningController.dispose();
    }
    if (_ownsSettingsController) {
      _settingsController.dispose();
    }
    super.dispose();
  }

  void _toggleTheme() {
    final platformBrightness =
        View.of(context).platformDispatcher.platformBrightness;
    final currentMode = _settingsController.themeMode;
    final effectiveDark = currentMode == ThemeMode.dark ||
        (currentMode == ThemeMode.system &&
            platformBrightness == Brightness.dark);
    _settingsController.setThemeMode(
      effectiveDark ? ThemeMode.light : ThemeMode.dark,
    );
  }

  void _replaceAllWithFade(BuildContext context, Widget destination) {
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) => destination,
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          );
        },
      ),
      (_) => false,
    );
  }

  Widget _buildHome() {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        _authController,
        _settingsController,
      ]),
      builder: (context, _) {
        final mode = _settingsController.themeMode;
        final isDark = mode == ThemeMode.dark ||
            (mode == ThemeMode.system &&
                View.of(context).platformDispatcher.platformBrightness ==
                    Brightness.dark);
        return MainShell(
          session: _authController.session,
          learningController: _learningController,
          settingsController: _settingsController,
          isDarkMode: isDark,
          onToggleTheme: _toggleTheme,
          onReplayOnboarding: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (routeContext) => OnboardingScreen(
                preferencesService: widget.preferencesService,
                onFinished: () => Navigator.of(routeContext).pop(),
              ),
            ),
          ),
          onOpenLogin: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (routeContext) => _buildLoginModal(routeContext),
            ),
          ),
          onLogout: () async {
            await _authController.logout();
            if (!context.mounted) return;
            _replaceAllWithFade(context, _buildLogin());
          },
        );
      },
    );
  }

  Widget _buildLoginModal(BuildContext modalContext) {
    return LoginScreen(
      onToggleTheme: _toggleTheme,
      onLogin: (email, password) async {
        final error = await _authController.login(
          email: email,
          password: password,
        );
        if (error == null && modalContext.mounted) {
          Navigator.of(modalContext).pop();
        }
        return error;
      },
      onCreateAccount: () => Navigator.of(modalContext).push(
        MaterialPageRoute<void>(
          builder: (registerContext) => RegisterScreen(
            onToggleTheme: _toggleTheme,
            onBackToLogin: () => Navigator.of(registerContext).pop(),
            onRegister: (name, email, password) async {
              final error = await _authController.register(
                name: name,
                email: email,
                password: password,
              );
              if (error == null && registerContext.mounted) {
                Navigator.of(registerContext).pop();
                if (modalContext.mounted) {
                  Navigator.of(modalContext).pop();
                }
              }
              return error;
            },
          ),
        ),
      ),
      onContinueAsGuest: () async {
        await _authController.continueAsGuest();
        if (modalContext.mounted) {
          Navigator.of(modalContext).pop();
        }
      },
    );
  }

  Widget _buildLogin() {
    return Builder(
      builder: (context) => LoginScreen(
        onToggleTheme: _toggleTheme,
        onLogin: (email, password) async {
          final error = await _authController.login(
            email: email,
            password: password,
          );
          if (error == null && context.mounted) {
            _replaceAllWithFade(context, _buildHome());
          }
          return error;
        },
        onCreateAccount: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (registerContext) => RegisterScreen(
              onToggleTheme: _toggleTheme,
              onBackToLogin: () => Navigator.of(registerContext).pop(),
              onRegister: (name, email, password) async {
                final error = await _authController.register(
                  name: name,
                  email: email,
                  password: password,
                );
                if (error == null && registerContext.mounted) {
                  _replaceAllWithFade(registerContext, _buildHome());
                }
                return error;
              },
            ),
          ),
        ),
        onContinueAsGuest: () async {
          await _authController.continueAsGuest();
          if (context.mounted) {
            _replaceAllWithFade(context, _buildHome());
          }
        },
      ),
    );
  }

  Widget _buildOnboarding() {
    return Builder(
      builder: (context) => OnboardingScreen(
        preferencesService: widget.preferencesService,
        onFinished: () => _replaceAllWithFade(
          context,
          _authController.isAuthenticated || !widget.showLogin
              ? _buildHome()
              : _buildLogin(),
        ),
      ),
    );
  }

  Widget _resolveInitialDestination() {
    final shouldShowOnboarding =
        widget.showOnboarding ?? !(_onboardingCompleted ?? false);
    if (shouldShowOnboarding) return _buildOnboarding();
    if (_authController.isAuthenticated || !widget.showLogin) {
      return _buildHome();
    }
    return _buildLogin();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settingsController,
      builder: (context, _) {
        return MaterialApp(
          title: 'Translia',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _settingsController.themeMode,
          home: widget.showSplash
              ? SplashScreen(
                  duration: widget.splashDuration,
                  nextScreenBuilder: (_) => _resolveInitialDestination(),
                )
              : _resolveInitialDestination(),
        );
      },
    );
  }
}
