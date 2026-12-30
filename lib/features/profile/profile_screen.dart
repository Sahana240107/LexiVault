import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/section.dart';
import '../../data/device.dart';
import '../auth/auth_screens.dart';
import '../onboarding/onboarding_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Widget _group(String title, List<(String, VoidCallback)> rows) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 18),
        eyebrow(title),
        const SizedBox(height: 8),
        LvCard(
          padding: EdgeInsets.zero,
          child: Material(
            type: MaterialType.transparency,
            child: Column(children: [
              for (final (label, tap) in rows)
                ListTile(dense: true, title: Text(label, style: sans(12)), trailing: Text('→', style: sans(14, color: LvColors.accent)), onTap: tap),
            ]),
          ),
        ),
      ]);

  @override
  Widget build(BuildContext context) {
    void open(Widget page) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
    return ListView(padding: pagePadding, children: [
      const PageHeader(eyebrow: 'Your space', title: 'Profile & settings', subtitle: 'Make LexiVault yours.'),
      _group('Learning', [
        ('Name and level', () => open(const OnboardingScreen(editStep: 0))),
        ('Goals, reminders and entry types', () => open(const OnboardingScreen(editStep: 1))),
        ('Weekly recap notifications', () => soon(context, 'Notifications arrive in Phase 9')),
        ('Pronunciation voice', () => speak('ephemeral')),
      ]),
      _group('Account and data', [
        ('Change password', () => open(const NewPasswordScreen())),
        ('Export my vocabulary', () => soon(context, 'Export arrives in Phase 6')),
        ('Privacy and data', () => soon(context, 'Privacy details arrive in Phase 6')),
        ('Delete account', () => soon(context, 'Account deletion arrives in Phase 6')),
        ('Sign out', () => guard(context, () => Supabase.instance.client.auth.signOut())),
      ]),
    ]);
  }
}
