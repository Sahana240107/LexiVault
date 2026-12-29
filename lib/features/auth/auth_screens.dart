import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/supabase_config.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/botanical_background.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/lv_icon.dart';
import '../../core/widgets/section.dart';

GoTrueClient get _auth => Supabase.instance.client.auth;

/// Shared frame for the screens shown without the bottom bar.
class AuthPage extends StatelessWidget {
  const AuthPage({super.key, required this.eyebrow, required this.title, required this.subtitle, required this.children});
  final String eyebrow, title, subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: BotanicalBackground(
          child: SafeArea(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 36, 20, 30), children: [
              PageHeader(eyebrow: eyebrow, title: title, subtitle: subtitle),
              const SizedBox(height: 12),
              for (final c in children) Padding(padding: const EdgeInsets.only(top: 10), child: SizedBox(width: double.infinity, child: c)),
            ]),
          ),
        ),
      );
}

Widget lvField(String label, TextEditingController controller, {bool secret = false, TextInputType? keyboard}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: sans(11, weight: 700, color: const Color(0xFF8B7180))),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          obscureText: secret,
          keyboardType: keyboard,
          autocorrect: false,
          style: sans(13),
          decoration: InputDecoration(
            filled: true,
            fillColor: LvColors.card,
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: LvColors.line)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: LvColors.rose2)),
          ),
        ),
      ],
    );

/// Runs an auth or database call and shows any error.
Future<void> guard(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
  } on AuthException catch (e) {
    if (context.mounted) soon(context, e.message);
  } on PostgrestException catch (e) {
    if (context.mounted) soon(context, e.message);
  } catch (_) {
    if (context.mounted) soon(context, 'Check your connection and try again.');
  }
}

void _open(BuildContext context, Widget page) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));

bool _valid(BuildContext context, String email, [String? password]) {
  if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) {
    soon(context, 'Enter a valid email address');
    return false;
  }
  if (password != null && password.length < 8) {
    soon(context, 'Password needs 8 characters');
    return false;
  }
  return true;
}

Widget _google(BuildContext context) => LvButton('Continue with Google',
    kind: LvButtonKind.outline,
    onPressed: () => guard(context, () async {
          await _auth.signInWithOAuth(OAuthProvider.google, redirectTo: authRedirect);
        }));

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: BotanicalBackground(
          child: SafeArea(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 120, 20, 30), children: [
              const Center(child: LvIcon(LvGlyph.flower, size: 70, color: LvColors.sage)),
              const SizedBox(height: 14),
              Text.rich(
                TextSpan(style: display(42), children: [const TextSpan(text: 'lexi'), TextSpan(text: 'vault', style: display(42, color: LvColors.accent))]),
                textAlign: TextAlign.center,
              ),
              Text('A little space for every word.', textAlign: TextAlign.center, style: sans(12, color: LvColors.muted)),
              const SizedBox(height: 60),
              LvButton('Get started', onPressed: () => _open(context, const SignUpScreen())),
              const SizedBox(height: 12),
              LvButton('Sign in', kind: LvButtonKind.outline, onPressed: () => _open(context, const SignInScreen())),
            ]),
          ),
        ),
      );
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInState();
}

class _SignInState extends State<SignInScreen> {
  final _email = TextEditingController(), _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthPage(eyebrow: 'Welcome back', title: 'Sign in', subtitle: 'Your words are waiting.', children: [
        lvField('Email', _email, keyboard: TextInputType.emailAddress),
        lvField('Password', _password, secret: true),
        TextButton(onPressed: () => _open(context, const ForgotScreen()), child: Text('Forgot password?', style: sans(11, weight: 700, color: const Color(0xFF8B7180)))),
        LvButton('Sign in', onPressed: () {
          final email = _email.text.trim();
          if (!_valid(context, email, _password.text)) return;
          guard(context, () async {
            await _auth.signInWithPassword(email: email, password: _password.text);
          });
        }),
        _google(context),
        LvButton('Create an account', kind: LvButtonKind.soft, onPressed: () => _open(context, const SignUpScreen())),
      ]);
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpState();
}

class _SignUpState extends State<SignUpScreen> {
  final _name = TextEditingController(), _email = TextEditingController(), _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthPage(eyebrow: 'Begin your garden', title: 'Create account', subtitle: 'Save your words and keep them with you.', children: [
        lvField('Display name', _name),
        lvField('Email', _email, keyboard: TextInputType.emailAddress),
        lvField('Password (at least 8 characters)', _password, secret: true),
        LvButton('Create account', onPressed: () {
          final email = _email.text.trim();
          if (!_valid(context, email, _password.text)) return;
          guard(context, () async {
            final result = await _auth.signUp(email: email, password: _password.text, emailRedirectTo: authRedirect, data: {'display_name': _name.text.trim()});
            if (result.session == null && context.mounted) _open(context, VerifyScreen(email: email, password: _password.text));
          });
        }),
        _google(context),
        LvButton('I already have an account', kind: LvButtonKind.soft, onPressed: () => _open(context, const SignInScreen())),
      ]);
}

class VerifyScreen extends StatelessWidget {
  const VerifyScreen({super.key, required this.email, required this.password});
  final String email, password;

  @override
  Widget build(BuildContext context) => AuthPage(eyebrow: 'One small step', title: 'Check your email', subtitle: 'Open the link we sent to verify your account.', children: [
        LvButton('I have verified', onPressed: () => guard(context, () async {
              await _auth.signInWithPassword(email: email, password: password);
            })),
        LvButton('Resend email', kind: LvButtonKind.outline, onPressed: () => guard(context, () async {
              await _auth.resend(type: OtpType.signup, email: email, emailRedirectTo: authRedirect);
              if (context.mounted) soon(context, 'Email sent again');
            })),
      ]);
}

class ForgotScreen extends StatefulWidget {
  const ForgotScreen({super.key});

  @override
  State<ForgotScreen> createState() => _ForgotState();
}

class _ForgotState extends State<ForgotScreen> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthPage(eyebrow: 'Account help', title: 'Reset password', subtitle: 'We will email you a reset link.', children: [
        lvField('Email', _email, keyboard: TextInputType.emailAddress),
        LvButton('Send reset link', onPressed: () {
          final email = _email.text.trim();
          if (!_valid(context, email)) return;
          guard(context, () async {
            await _auth.resetPasswordForEmail(email, redirectTo: authRedirect);
            if (context.mounted) soon(context, 'Reset link sent');
          });
        }),
        LvButton('Back', kind: LvButtonKind.outline, onPressed: () => Navigator.pop(context)),
      ]);
}

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key});

  @override
  State<NewPasswordScreen> createState() => _NewPasswordState();
}

class _NewPasswordState extends State<NewPasswordScreen> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthPage(eyebrow: 'Account help', title: 'New password', subtitle: 'Choose at least 8 characters.', children: [
        lvField('New password', _password, secret: true),
        LvButton('Save password', onPressed: () {
          if (_password.text.length < 8) {
            soon(context, 'Password needs 8 characters');
            return;
          }
          guard(context, () async {
            await _auth.updateUser(UserAttributes(password: _password.text));
            if (context.mounted) {
              soon(context, 'Password changed');
              Navigator.pop(context);
            }
          });
        }),
        LvButton('Cancel', kind: LvButtonKind.outline, onPressed: () => Navigator.pop(context)),
      ]);
}
