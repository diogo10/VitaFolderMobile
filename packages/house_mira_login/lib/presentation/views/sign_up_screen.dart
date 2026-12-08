import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:house_mira_core/auth/apple_sign_in_handler.dart';
import 'package:house_mira_core/router/app_routes.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/widgets/sand/google_g_icon.dart';
import 'package:house_mira_core/widgets/sand/sand_brand_mark.dart';
import 'package:house_mira_core/widgets/sand/sand_primary_button.dart';
import 'package:house_mira_core/widgets/sand/sand_social_button.dart';
import 'package:house_mira_core/widgets/sand/sand_text_field.dart';
import 'package:house_mira_login/presentation/cubit/sign_up_cubit.dart';
import 'package:house_mira_login/presentation/cubit/sign_up_state.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/sand_palette.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key, this.showAppleLogin = false});

  /// Whether the "Sign up with Apple" button may be rendered.
  ///
  /// Comes from the Remote Config flag `show_apple_login` (defaults to
  /// `false`, so the button stays hidden until the flag is enabled). The
  /// button is only rendered on platforms where native Sign in with Apple
  /// works.
  final bool showAppleLogin;

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    for (final controller in _controllers) {
      controller.addListener(_onFieldChanged);
    }
  }

  List<TextEditingController> get _controllers => [
    _nameController,
    _emailController,
    _passwordController,
    _confirmPasswordController,
  ];

  /// Whether every field would pass its validator.
  ///
  /// The submit button stays disabled until the whole form is valid, so an
  /// empty, malformed or mismatched submission can never reach Supabase.
  bool get _isFormValid {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    return name.isNotEmpty &&
        _emailPattern.hasMatch(email) &&
        password.length >= 8 &&
        _confirmPasswordController.text == password;
  }

  void _onFieldChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller
        ..removeListener(_onFieldChanged)
        ..dispose();
    }
    super.dispose();
  }

  Future<void> _onSignUp() async {
    if (!_isFormValid) return;
    if (_formKey.currentState?.validate() ?? false) {
      await context.read<SignUpCubit>().signUp(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: SandPalette.sand50,
      appBar: AppBar(
        backgroundColor: SandPalette.sand50,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: SandPalette.sand600),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: BlocConsumer<SignUpCubit, SignUpState>(
            listener: (context, state) {
              if (state is SignUpSuccess) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l.signUpSuccessMessage)));
                context.go(AppRoutes.home);
              }
            },
            builder: (context, state) {
              final isLoading = state is SignUpLoading;
              final errorMessage = switch (state) {
                SignUpError(:final code) => switch (code) {
                  SignUpErrorCode.unexpected => l.signUpUnexpectedError,
                  SignUpErrorCode.googleSignInFailed =>
                    l.signUpGoogleSignInFailed,
                  SignUpErrorCode.appleSignInFailed =>
                    l.signUpAppleSignInFailed,
                },
                _ => null,
              };

              return Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 32),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: SandBrandMark(),
                    ),
                    const SizedBox(height: 32),
                    Text.rich(
                      TextSpan(
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              height: 1.2,
                              fontWeight: FontWeight.w700,
                            ),
                        children: [
                          TextSpan(
                            text: l.signUpTitleTop,
                            style: const TextStyle(color: SandPalette.sand700),
                          ),
                          const TextSpan(text: '\n'),
                          TextSpan(
                            text: l.signUpTitleBottom,
                            style: const TextStyle(color: SandPalette.sand500),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l.signUpSubtitle,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: SandPalette.sand400, height: 1.625),
                    ),
                    const SizedBox(height: 24),
                    SandSocialButton(
                      icon: const GoogleGIcon(),
                      label: l.signUpContinueGoogle,
                      onTap: isLoading
                          ? null
                          : () async {
                              await context
                                  .read<SignUpCubit>()
                                  .signInWithGoogle();
                            },
                    ),
                    // The Apple button is opt-in via the Remote Config
                    // flag `show_apple_login` (default off) and only
                    // exists on Apple platforms: elsewhere it is hidden
                    // instead of leading to a dead end.
                    if (isAppleLoginButtonVisible(
                      featureEnabled: widget.showAppleLogin,
                    )) ...[
                      const SizedBox(height: 12),
                      SandSocialButton(
                        icon: const Icon(
                          Icons.apple,
                          size: 18,
                          color: SandPalette.sand700,
                        ),
                        label: l.signUpContinueApple,
                        onTap: isLoading
                            ? null
                            : () async {
                                await context
                                    .read<SignUpCubit>()
                                    .signInWithApple();
                              },
                      ),
                    ],
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Expanded(
                          child: Divider(color: SandPalette.sand200),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            l.signUpOrEmail.toUpperCase(),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: SandPalette.sand400,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 1.5,
                                ),
                          ),
                        ),
                        const Expanded(
                          child: Divider(color: SandPalette.sand200),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SandLabeledField(
                      controller: _nameController,
                      label: l.signUpNameLabel,
                      hint: l.signUpNamePlaceholder,
                      prefixIcon: Icons.person_outline_rounded,
                      textCapitalization: TextCapitalization.words,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l.signUpNameRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    SandLabeledField(
                      controller: _emailController,
                      label: l.signUpEmailLabel,
                      hint: l.signUpEmailPlaceholder,
                      prefixIcon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      identifier: 'sign-up-email',
                      validator: (value) {
                        final email = (value ?? '').trim();
                        if (email.isEmpty) {
                          return l.signUpEmailRequired;
                        }
                        if (!_emailPattern.hasMatch(email)) {
                          return l.signUpEmailInvalid;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    SandLabeledField(
                      controller: _passwordController,
                      label: l.signUpPasswordLabel,
                      hint: l.signUpPasswordPlaceholder,
                      prefixIcon: Icons.lock_outline_rounded,
                      obscureText: true,
                      helperText: l.signUpPasswordHint,
                      identifier: 'sign-up-password',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l.signUpPasswordRequired;
                        }
                        if (value.length < 8) {
                          return l.signUpPasswordTooShort;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    SandLabeledField(
                      controller: _confirmPasswordController,
                      label: l.signUpConfirmPasswordLabel,
                      hint: l.signUpConfirmPasswordPlaceholder,
                      prefixIcon: Icons.lock_outline_rounded,
                      obscureText: true,
                      identifier: 'sign-up-confirm-password',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l.signUpConfirmPasswordRequired;
                        }
                        if (value != _passwordController.text) {
                          return l.signUpPasswordMismatch;
                        }
                        return null;
                      },
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        identifier: 'sign-up-error',
                        container: true,
                        liveRegion: true,
                        child: Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: StatusColors.error,
                              ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                    SandPrimaryButton(
                      label: l.signUpCreateAccount,
                      icon: Icons.arrow_circle_right_rounded,
                      isLoading: isLoading,
                      identifier: 'sign-up-submit',
                      onPressed: isLoading || !_isFormValid ? null : _onSignUp,
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: TextButton(
                        onPressed: () => context.go(AppRoutes.account),
                        child: Text.rich(
                          TextSpan(
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: SandPalette.sand400),
                            children: [
                              TextSpan(text: l.signUpAlreadyHaveAccount),
                              const TextSpan(text: ' '),
                              TextSpan(
                                text: l.signUpSignInLink,
                                style: const TextStyle(
                                  color: SandPalette.sand600,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.underline,
                                  decorationColor: SandPalette.sand600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    Center(
                      child: Text.rich(
                        TextSpan(
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: SandPalette.sand400,
                                fontSize: AppConstants.fontSizeNavLabel,
                                height: 1.5,
                              ),
                          children: [
                            TextSpan(text: l.signUpAgreePrefix),
                            TextSpan(
                              text: l.signUpTermsOfService,
                              style: const TextStyle(
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            TextSpan(text: l.signUpAgreeAnd),
                            TextSpan(
                              text: l.signUpPrivacyPolicy,
                              style: const TextStyle(
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            TextSpan(text: l.signUpAgreeSuffix),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
