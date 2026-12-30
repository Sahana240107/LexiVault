import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/theme/theme.dart';
import '../core/widgets/components.dart';
import '../data/library_store.dart';
import '../data/profile_store.dart';
import '../features/auth/auth_screens.dart';
import '../features/onboarding/onboarding_screen.dart';
import 'shell.dart';

class LexiVaultApp extends StatefulWidget {
  const LexiVaultApp({super.key});

  @override
  State<LexiVaultApp> createState() => _LexiVaultAppState();
}

class _LexiVaultAppState extends State<LexiVaultApp> {
  final _navigator = GlobalKey<NavigatorState>();
  late final StreamSubscription<AuthState> _auth;
  String? _userId;
  Future<void>? _profile;

  @override
  void initState() {
    super.initState();
    _userId = Supabase.instance.client.auth.currentUser?.id;
    if (_userId != null) {
      _profile = profileStore.load();
      library.load(_userId!);
    }
    _auth = Supabase.instance.client.auth.onAuthStateChange.listen((state) {
      final id = state.session?.user.id;
      if (id != _userId) {
        _navigator.currentState?.popUntil((r) => r.isFirst);
        profileStore.clear();
        library.forget();
        if (id != null) library.load(id);
        setState(() {
          _userId = id;
          _profile = id == null ? null : profileStore.load();
        });
      }
      if (state.event == AuthChangeEvent.passwordRecovery) {
        _navigator.currentState?.push(MaterialPageRoute<void>(builder: (_) => const NewPasswordScreen()));
      }
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    _auth.cancel();
    super.dispose();
  }

  Widget _signedIn() => FutureBuilder<void>(
        future: _profile,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasError) {
            return AuthPage(title: 'Couldn’t load your profile', eyebrow: 'Something went wrong', subtitle: 'Check your connection and try again.', children: [
              LvButton('Try again', onPressed: () => setState(() {
                    _profile = profileStore.load();
                  })),
              LvButton('Sign out', kind: LvButtonKind.outline, onPressed: () => Supabase.instance.client.auth.signOut()),
            ]);
          }
          return ListenableBuilder(
            listenable: profileStore,
            builder: (_, __) => profileStore.onboarded ? const AppShell() : const OnboardingScreen(),
          );
        },
      );

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'LexiVault',
        debugShowCheckedModeBanner: false,
        theme: lexiTheme(),
        navigatorKey: _navigator,
        home: _userId == null ? const WelcomeScreen() : _signedIn(),
      );
}
