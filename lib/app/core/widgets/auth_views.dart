import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/game_radar_palette.dart';
import '../../modules/login/controllers/login_controller.dart';
import '../../modules/register/controllers/register_controller.dart';
import '../../modules/theme/controllers/theme_controller.dart';
import '../../modules/theme/views/theme_mode_button.dart';
import '../../routes/app_pages.dart';

GameRadarPalette get _palette =>
    Get.find<ThemeController>().themeMode.value == ThemeMode.dark
    ? GameRadarPalette.dark
    : GameRadarPalette.light;
Color get _background => _palette.background;
Color get _surface => _palette.surface;
Color get _border => _palette.border;
Color get _lime => _palette.accent;
Color get _accentForeground => _palette.accentForeground;
Color get _primaryText => _palette.primaryText;
Color get _secondaryText => _palette.secondaryText;

class AuthPage extends StatelessWidget {
  const AuthPage({super.key, required this.isRegister, required this.form});

  final bool isRegister;
  final Widget form;

  @override
  Widget build(BuildContext context) {
    return ThemeModeBuilder(
      builder: (context) => Scaffold(
        backgroundColor: _background,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isRegister)
                          _RegisterHeader(onBack: Get.back)
                        else
                          const _LoginBrand(),
                        const SizedBox(height: 26),
                        _PageHeading(isRegister: isRegister),
                        const Spacer(),
                        form,
                        const Spacer(),
                        _AuthFooter(isRegister: isRegister),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginBrand extends StatelessWidget {
  const _LoginBrand();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _palette.accentSurface,
            border: Border.all(color: _palette.accentBorder),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(Icons.radar_rounded, color: _lime, size: 25),
        ),
        const SizedBox(width: 13),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'GameRadar',
              style: TextStyle(
                color: _primaryText,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'PLAYER DISCOVERY',
              style: TextStyle(
                color: _lime,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.45,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RegisterHeader extends StatelessWidget {
  const _RegisterHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _RoundIconButton(
          icon: Icons.arrow_back_rounded,
          label: 'Kembali',
          onPressed: onBack,
        ),
        Row(
          children: [
            Icon(Icons.radar_rounded, color: _lime, size: 19),
            SizedBox(width: 8),
            Text(
              'GameRadar',
              style: TextStyle(
                color: _primaryText,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({required this.isRegister});

  final bool isRegister;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isRegister ? 'Create your account' : 'Welcome back, player',
          style: TextStyle(
            color: _primaryText,
            fontSize: 27,
            fontWeight: FontWeight.w700,
            height: 1.2,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isRegister
              ? 'Build your personal watchlist and save notes on upcoming releases to your cloud profile.'
              : 'Sign in to access your curated game discovery feed and synced Firestore radar notes.',
          style: TextStyle(color: _secondaryText, fontSize: 14, height: 1.55),
        ),
      ],
    );
  }
}

class LoginForm extends StatelessWidget {
  const LoginForm({super.key, required this.controller});

  final LoginController controller;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: controller.formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _FieldLabel('Email Address'),
          const SizedBox(height: 8),
          _AuthTextField(
            key: const Key('login-email'),
            hint: 'alex.rodriguez@gameradar.io',
            icon: Icons.mail_outline_rounded,
            textEditingController: controller.emailController,
            keyboardType: TextInputType.emailAddress,
            validator: controller.validateEmail,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _FieldLabel('Password'),
              TextButton(
                onPressed: controller.showPasswordRecoveryMessage,
                style: TextButton.styleFrom(
                  foregroundColor: _lime,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(44, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Forgot?',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Obx(
            () => _AuthTextField(
              key: const Key('login-password'),
              hint: '••••••••••',
              icon: Icons.lock_outline_rounded,
              textEditingController: controller.passwordController,
              obscureText: !controller.isPasswordVisible.value,
              validator: controller.validatePassword,
              suffix: _PasswordToggle(
                visible: controller.isPasswordVisible.value,
                onPressed: controller.togglePasswordVisibility,
              ),
            ),
          ),
          const SizedBox(height: 28),
          Obx(
            () => _PrimaryButton(
              label: 'Sign In',
              isLoading: controller.isLoading.value,
              onPressed: controller.login,
            ),
          ),
        ],
      ),
    );
  }
}

class RegisterForm extends StatelessWidget {
  const RegisterForm({super.key, required this.controller});

  final RegisterController controller;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: controller.formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _FieldLabel('Player Name'),
          const SizedBox(height: 8),
          _AuthTextField(
            key: const Key('register-name'),
            hint: 'Alex Rodriguez',
            icon: Icons.person_outline_rounded,
            textEditingController: controller.nameController,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 16),
          const _FieldLabel('Email Address'),
          const SizedBox(height: 8),
          _AuthTextField(
            key: const Key('register-email'),
            hint: 'player@gameradar.io',
            icon: Icons.mail_outline_rounded,
            textEditingController: controller.emailController,
            keyboardType: TextInputType.emailAddress,
            validator: controller.validateEmail,
          ),
          const SizedBox(height: 16),
          const _FieldLabel('Password'),
          const SizedBox(height: 8),
          Obx(
            () => _AuthTextField(
              key: const Key('register-password'),
              hint: 'Minimum 6 characters',
              icon: Icons.lock_outline_rounded,
              textEditingController: controller.passwordController,
              obscureText: !controller.isPasswordVisible.value,
              validator: controller.validatePassword,
              suffix: _PasswordToggle(
                visible: controller.isPasswordVisible.value,
                onPressed: controller.togglePasswordVisibility,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Use at least 6 characters',
              style: TextStyle(color: _secondaryText, fontSize: 12),
            ),
          ),
          const SizedBox(height: 16),
          const _FieldLabel('Confirm Password'),
          const SizedBox(height: 8),
          Obx(
            () => _AuthTextField(
              key: const Key('register-confirm-password'),
              hint: 'Re-enter your password',
              icon: Icons.lock_outline_rounded,
              textEditingController: controller.confirmPasswordController,
              obscureText: !controller.isConfirmPasswordVisible.value,
              validator: controller.validateConfirmPassword,
              suffix: _PasswordToggle(
                visible: controller.isConfirmPasswordVisible.value,
                onPressed: controller.toggleConfirmPasswordVisibility,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Obx(
            () => _PrimaryButton(
              label: 'Create Account',
              isLoading: controller.isLoading.value,
              onPressed: controller.register,
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: TextStyle(
      color: _primaryText,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    ),
  );
}

class _AuthTextField extends StatelessWidget {
  const _AuthTextField({
    super.key,
    required this.hint,
    required this.icon,
    required this.textEditingController,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.suffix,
    this.validator,
  });

  final String hint;
  final IconData icon;
  final TextEditingController textEditingController;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final Widget? suffix;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: textEditingController,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      obscureText: obscureText,
      validator: validator,
      style: TextStyle(color: _primaryText, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: _secondaryText, fontSize: 14),
        prefixIcon: Icon(icon, color: _secondaryText, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: _surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 17),
        errorStyle: TextStyle(color: _palette.error, fontSize: 11),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: _lime, width: 1.2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: _palette.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: _palette.error),
        ),
      ),
    );
  }
}

class _PasswordToggle extends StatelessWidget {
  const _PasswordToggle({required this.visible, required this.onPressed});

  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: visible ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi',
    onPressed: onPressed,
    icon: Icon(
      visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      color: _secondaryText,
      size: 20,
    ),
  );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: _lime,
        disabledBackgroundColor: _lime,
        foregroundColor: _accentForeground,
        disabledForegroundColor: _accentForeground,
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLoading) ...[
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: _accentForeground,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Memproses...'),
          ] else ...[
            Text(label),
            const SizedBox(width: 10),
            const Icon(Icons.arrow_forward_rounded, size: 20),
          ],
        ],
      ),
    ),
  );
}

class _AuthFooter extends StatelessWidget {
  const _AuthFooter({required this.isRegister});

  final bool isRegister;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Divider(color: _border, height: 1),
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              isRegister ? 'Already have an account? ' : 'New to GameRadar? ',
              style: TextStyle(color: _secondaryText, fontSize: 14),
            ),
            TextButton(
              onPressed: () =>
                  Get.offNamed(isRegister ? Routes.LOGIN : Routes.REGISTER),
              style: TextButton.styleFrom(
                foregroundColor: _lime,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(44, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                isRegister ? 'Sign In' : 'Create Account',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      backgroundColor: _surface,
      foregroundColor: _primaryText,
      fixedSize: const Size(44, 44),
    ),
    icon: Icon(icon, size: 20),
  );
}
