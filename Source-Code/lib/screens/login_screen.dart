import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../utils/validators.dart';
import '../widgets/widgets.dart';

/// Bilingual login screen with email/password inputs, password visibility
/// toggle, client-side validation, and optional guest entry.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onLoginSuccess,
    this.onContinueAsGuest,
    this.onToggleTheme,
  });

  final ValueChanged<String> onLoginSuccess;
  final VoidCallback? onContinueAsGuest;
  final VoidCallback? onToggleTheme;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  bool _hasAttemptedSubmit = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() => _obscurePassword = !_obscurePassword);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _hasAttemptedSubmit = true);

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    setState(() => _isSubmitting = false);
    widget.onLoginSuccess(_emailController.text.trim());
  }

  void _showDemoMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.transliaColors;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (widget.onToggleTheme != null)
            IconButton(
              tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
              onPressed: widget.onToggleTheme,
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
            ),
          AppSpacing.hGapXs,
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: TransliaLogo(size: 76, onGradient: false),
                  ),
                  AppSpacing.gapLg,
                  Text(
                    'Welcome back',
                    style: theme.textTheme.displaySmall,
                    textAlign: TextAlign.center,
                  ),
                  AppSpacing.gapXxs,
                  Text(
                    'மீண்டும் வருக · உள்நுழையவும்',
                    style: AppTypography.tamil(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                      color: colors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  AppSpacing.gapXs,
                  Text(
                    'Sign in to continue to your Tamil–English dictionary workspace.',
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  AppSpacing.gapXl,
                  TransliaCard(
                    variant: TransliaCardVariant.elevated,
                    padding: AppSpacing.cardPadding,
                    child: Form(
                      key: _formKey,
                      autovalidateMode: _hasAttemptedSubmit
                          ? AutovalidateMode.onUserInteraction
                          : AutovalidateMode.disabled,
                      child: AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Email address',
                              style: theme.textTheme.labelLarge,
                            ),
                            AppSpacing.gapXs,
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              autocorrect: false,
                              validator: Validators.email,
                              decoration: const InputDecoration(
                                hintText: 'you@example.com',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                            ),
                            AppSpacing.gapMd,
                            Text(
                              'Password',
                              style: theme.textTheme.labelLarge,
                            ),
                            AppSpacing.gapXs,
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              onFieldSubmitted: (_) => _submit(),
                              validator: Validators.password,
                              decoration: InputDecoration(
                                hintText: 'Enter your password',
                                prefixIcon:
                                    const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  onPressed: _togglePasswordVisibility,
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => _showDemoMessage(
                                  'Password reset is not connected yet (local demo).',
                                ),
                                child: const Text('Forgot password?'),
                              ),
                            ),
                            AppSpacing.gapXs,
                            TransliaButton(
                              label: 'Sign In · உள்நுழை',
                              icon: Icons.login_rounded,
                              size: TransliaButtonSize.large,
                              isLoading: _isSubmitting,
                              fullWidth: true,
                              onPressed: _submit,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (widget.onContinueAsGuest != null) ...[
                    AppSpacing.gapMd,
                    TransliaButton(
                      label: 'Continue as Guest',
                      variant: TransliaButtonVariant.ghost,
                      fullWidth: true,
                      onPressed: widget.onContinueAsGuest,
                    ),
                  ],
                  AppSpacing.gapSm,
                  Text(
                    'Local demo mode — authentication is validated on device without a remote server.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: custom.mutedText,
                    ),
                    textAlign: TextAlign.center,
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
