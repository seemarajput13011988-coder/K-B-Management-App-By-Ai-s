import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/api_client.dart';
import 'core/firebase_config.dart';
import 'features/auth/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: FirebaseConfig.currentPlatform);
  runApp(const KbManagementNexusApp());
}

class KbManagementNexusApp extends StatefulWidget {
  const KbManagementNexusApp({super.key});

  @override
  State<KbManagementNexusApp> createState() => _KbManagementNexusAppState();
}

class _KbManagementNexusAppState extends State<KbManagementNexusApp> {
  late final KbApiClient _api;
  late final KbAuthService _auth;

  @override
  void initState() {
    super.initState();
    _api = KbApiClient();
    _auth = KbAuthService(api: _api);
  }

  @override
  void dispose() {
    _api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'K&B Management Nexus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF269B55),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F8F5),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFE4ECE5)),
          ),
        ),
      ),
      home: StreamBuilder(
        stream: _authUserChanges,
        builder: (context, snapshot) {
          final firebaseUser = snapshot.data;
          if (firebaseUser == null) {
            return KbLoginScreen(auth: _auth);
          }
          return KbSessionGate(api: _api, auth: _auth);
        },
      ),
    );
  }

  Stream get _authUserChanges => _authStream;
  Stream get _authStream => _authUserStream;
  Stream get _authUserStream => _authState;
  Stream get _authState => _firebaseAuthState;
  Stream get _firebaseAuthState => _authStateChanges;
  Stream get _authStateChanges => _authChanges;
  Stream get _authChanges => _auth.authStateChanges;
}

class KbLoginScreen extends StatefulWidget {
  const KbLoginScreen({super.key, required this.auth});
  final KbAuthService auth;

  @override
  State<KbLoginScreen> createState() => _KbLoginScreenState();
}

class _KbLoginScreenState extends State<KbLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userId = TextEditingController();
  final _password = TextEditingController();
  String _role = 'staff';
  String? _error;
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
    _userId.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _busy = true; _error = null; });
    try {
      await widget.auth.signIn(
        userId: _userId.text,
        password: _password.text,
        role: _role,
      );
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 76,
                      width: 76,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2F5E8),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(Icons.wifi_rounded, size: 42, color: Color(0xFF168447)),
                    ),
                    const SizedBox(height: 22),
                    Text('K&B Management Nexus',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text('Secure workspace for K&B NET SERVICE',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54)),
                    const SizedBox(height: 30),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'staff', label: Text('Staff'), icon: Icon(Icons.badge_outlined)),
                        ButtonSegment(value: 'admin', label: Text('Admin'), icon: Icon(Icons.admin_panel_settings_outlined)),
                      ],
                      selected: {_role},
                      onSelectionChanged: (value) => setState(() => _role = value.first),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _userId,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: _role == 'admin' ? 'Admin email' : 'Staff user ID',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      validator: (value) => value == null || value.trim().isEmpty ? 'Enter your user ID.' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                        ),
                      ),
                      validator: (value) => value == null || value.isEmpty ? 'Enter your password.' : null,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: _busy
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Sign in'),
                    ),
                    const SizedBox(height: 24),
                    const Text('Flutter migration build · Core modules are being ported in phases',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black45, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class KbSessionGate extends StatefulWidget {
  const KbSessionGate({super.key, required this.api, required this.auth});
  final KbApiClient api;
  final KbAuthService auth;

  @override
  State<KbSessionGate> createState() => _KbSessionGateState();
}

class _KbSessionGateState extends State<KbSessionGate> {
  KbUserProfile? _profile;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = KbUserProfile.fromJson(await widget.api.get('/api/auth/me'));
      if (mounted) setState(() => _profile = profile);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(body: Center(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: widget.auth.signOut, child: const Text('Sign out')),
        ]),
      )));
    }
    if (_profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('K&B Management Nexus'),
        actions: [IconButton(
          tooltip: 'Sign out',
          onPressed: widget.auth.signOut,
          icon: const Icon(Icons.logout_rounded),
        )],
      ),
      body: Center(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.verified_user_outlined, size: 48, color: Color(0xFF168447)),
          const SizedBox(height: 14),
          Text('Welcome, ${_profile!.displayName}',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text('Signed in as ${_profile!.role}. The existing K&B API connection is active.',
            textAlign: TextAlign.center),
          const SizedBox(height: 16),
          const Text('Dashboard and business modules will be ported next.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54)),
        ]),
      )),
    );
  }
}
