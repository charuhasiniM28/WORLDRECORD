import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../utils/validators.dart';
import '../widgets/widgets.dart';

/// Bilingual registration screen with name, email, password, and confirm
/// password validation, visibility toggles, and navigation back to login.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.onRegisterSuccess,
    this.onBackToLogin,
    this.onToggleTheme,
  });

  final void Function(String name, String email) onRegisterSuccess;
  final VoidCallback? onBackToLogin;
  final VoidCallback? onToggleTheme;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;
  bool _hasAttemptedSubmit = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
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
    widget.onRegisterSuccess(
      _nameController.text.trim(),
      _emailController.text.trim(),
    );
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
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: TransliaLogo(size: 68, onGradient: false),
                  ),
                  AppSpacing.gapMd,
                  Text(
                    'Create account',
                    style: theme.textTheme.displaySmall,
                    textAlign: TextAlign.center,
                  ),
                  AppSpacing.gapXxs,
                  Text(
                    'புதிய கணக்கு உருவாக்கவும்',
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
                    'Join Translia to save words and personalize your dictionary.',
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  AppSpacing.gapLg,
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
                              'Full name',
                              style: theme.textTheme.labelLarge,
                            ),
                            AppSpacing.gapXs,
                            TextFormField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.name],
                              validator: Validators.name,
                              decoration: const InputDecoration(
                                hintText: 'Your full name',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                            ),
                            AppSpacing.gapMd,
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
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.newPassword],
                              onChanged: (_) {
                                if (_hasAttemptedSubmit) {
                                  _formKey.currentState?.validate();
                                }
                              },
                              validator: Validators.password,
                              decoration: InputDecoration(
                                hintText: 'Minimum 6 characters',
                                prefixIcon:
                                    const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                            ),
                            AppSpacing.gapMd,
                            Text(
                              'Confirm password',
                              style: theme.textTheme.labelLarge,
                            ),
                            AppSpacing.gapXs,
                            TextFormField(
                              controller: _confirmPasswordController,
                              obscureText: _obscureConfirmPassword,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              validator: (value) => Validators.confirmPassword(
                                value,
                                _passwordController.text,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Re-enter your password',
                                prefixIcon:
                                    const Icon(Icons.verified_user_outlined),
                                suffixIcon: IconButton(
                                  tooltip: _obscureConfirmPassword
                                      ? 'Show confirm password'
                                      : 'Hide confirm password',
                                  onPressed: () => setState(
                                    () => _obscureConfirmPassword =
                                        !_obscureConfirmPassword,
                                  ),
                                  icon: Icon(
                                    _obscureConfirmPassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                            ),
                            AppSpacing.gapLg,
                            TransliaButton(
                              label: 'Create Account · பதிவு செய்',
                              icon: Icons.person_add_alt_1_rounded,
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
                  if (widget.onBackToLogin != null) ...[
                    AppSpacing.gapMd,
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Already have an account?',
                          style: theme.textTheme.bodyMedium,
                        ),
                        TextButton(
                          onPressed: widget.onBackToLogin,
                          child: const Text('Sign In'),
                        ),
                      ],
                    ),
                  ],
                  AppSpacing.gapXs,
                  Text(
                    'Local demo mode — account details are validated on device without a remote server.',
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
