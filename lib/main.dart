import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabasePublishableKey = String.fromEnvironment('SUPABASE_ANON_KEY');

SupabaseClient get supabase => Supabase.instance.client;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: _supabaseUrl,
    publishableKey: _supabasePublishableKey,
  );
  runApp(const AkbayAtletaApp());
}

class AkbayAtletaApp extends StatelessWidget {
  const AkbayAtletaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AkbayAtleta',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF6F4FF),
      ),
      home: const AuthGate(),
    );
  }
}

/// Shows LoginScreen when signed out, and RoleRouter when signed in.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, _) {
        return supabase.auth.currentSession == null
            ? const LoginScreen()
            : const RoleRouter();
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;
  bool rememberDevice = true;
  bool _loading = false;
  String? _error;

  static const Color primaryRed = Color(0xFFC51D20);
  static const Color backgroundColor = Color(0xFFF6F4FF);
  static const Color fieldColor = Color(0xFFF0EDFF);
  static const Color textColor = Color(0xFF292929);
  static const Color secondaryText = Color(0xFF777783);

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> signIn() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Please enter a valid institutional email.');
      return;
    }

    if (password.isEmpty) {
      setState(() => _error = 'Please enter your security passcode.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      // AuthGate automatically switches to RoleRouter on success.
    } on AuthException {
      // Generic message avoids revealing whether email or password was wrong.
      setState(() => _error = 'Invalid email or passcode.');
    } catch (_) {
      setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 35,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 330,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // LOGO
                  Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: primaryRed,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: primaryRed.withValues(alpha: 0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            'A',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: const TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Akbay',
                                  style: TextStyle(
                                    color: Color(0xFF292020),
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(
                                  text: 'Atleta',
                                  style: TextStyle(
                                    color: Color(0xFF49C9C2),
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'A T H L E T E   I N T E L L I G E N C E',
                            style: TextStyle(
                              fontSize: 5.5,
                              color: Color(0xFF9A9AAA),
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // WELCOME TEXT
                  const Text(
                    'Welcome back',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                      letterSpacing: -0.7,
                    ),
                  ),

                  const SizedBox(height: 7),

                  const Text(
                    'Sign in with your assigned AkbayAtleta account.',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: secondaryText,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // SECURITY NOTICE
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBE8FC),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 25,
                          height: 25,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: const Icon(
                            Icons.shield_outlined,
                            color: primaryRed,
                            size: 15,
                          ),
                        ),
                        const SizedBox(width: 9),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Secure account access',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Your workspace and permissions are assigned automatically after authentication.',
                                style: TextStyle(
                                  fontSize: 7.5,
                                  color: secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // LOGIN CARD
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.045),
                          blurRadius: 20,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // EMAIL LABEL
                        const Text(
                          'Institutional Work Email',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),

                        const SizedBox(height: 7),

                        // EMAIL FIELD
                        TextField(
                          controller: emailController,
                          enabled: !_loading,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            hintText: 'name@institution.edu.ph',
                            hintStyle: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFFA6A5B0),
                            ),
                            prefixIcon: const Icon(
                              Icons.mail_outline,
                              size: 14,
                              color: secondaryText,
                            ),
                            filled: true,
                            fillColor: fieldColor,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(9),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          style: const TextStyle(fontSize: 11),
                        ),

                        const SizedBox(height: 11),

                        // PASSWORD LABEL + FORGOT
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text(
                                'Security Passcode',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Contact your system administrator to reset your passcode.',
                                    ),
                                  ),
                                );
                              },
                              child: const Text(
                                'Forgot Passcode?',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: primaryRed,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 7),

                        // PASSWORD FIELD
                        TextField(
                          controller: passwordController,
                          enabled: !_loading,
                          obscureText: obscurePassword,
                          onSubmitted: (_) => _loading ? null : signIn(),
                          decoration: InputDecoration(
                            hintText: 'Enter your passcode',
                            hintStyle: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFFA6A5B0),
                            ),
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              size: 14,
                              color: secondaryText,
                            ),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  obscurePassword = !obscurePassword;
                                });
                              },
                              icon: Icon(
                                obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 15,
                                color: secondaryText,
                              ),
                            ),
                            filled: true,
                            fillColor: fieldColor,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(9),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          style: const TextStyle(fontSize: 11),
                        ),

                        const SizedBox(height: 7),

                        // REMEMBER DEVICE CHECKBOX
                        Row(
                          children: [
                            SizedBox(
                              width: 17,
                              height: 22,
                              child: Checkbox(
                                value: rememberDevice,
                                activeColor: primaryRed,
                                side: const BorderSide(
                                  color: Color(0xFFAAAAAA),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                onChanged: _loading
                                    ? null
                                    : (value) {
                                        setState(() {
                                          rememberDevice = value ?? false;
                                        });
                                      },
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Expanded(
                              child: Text(
                                'Remember device token (14 days)',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: secondaryText,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // INLINE ERROR MESSAGE
                        if (_error != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            _error!,
                            style: const TextStyle(
                              fontSize: 9.5,
                              color: primaryRed,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],

                        const SizedBox(height: 11),

                        // SIGN IN BUTTON
                        SizedBox(
                          width: double.infinity,
                          height: 37,
                          child: ElevatedButton(
                            onPressed: _loading ? null : signIn,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryRed,
                              foregroundColor: Colors.white,
                              elevation: 4,
                              shadowColor: primaryRed.withValues(alpha: 0.25),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9),
                              ),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.login,
                                        size: 14,
                                      ),
                                      SizedBox(width: 7),
                                      Text(
                                        'Sign in securely',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 13),

                  // FOOTER
                  const Center(
                    child: Text(
                      'Having trouble signing in? Contact your system administrator.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 7.5,
                        color: Color(0xFFA1A1B1),
                      ),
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

/// Reads the signed-in user's role and school from public.profiles, then routes by role.
class RoleRouter extends StatefulWidget {
  const RoleRouter({super.key});

  @override
  State<RoleRouter> createState() => _RoleRouterState();
}

class _RoleRouterState extends State<RoleRouter> {
  late final Future<Map<String, dynamic>?> _profile;

  @override
  void initState() {
    super.initState();
    _profile = supabase
        .from('profiles')
        .select('full_name, role, schools(name)')
        .eq('id', supabase.auth.currentUser!.id)
        .maybeSingle()
        .then((value) =>
            value == null ? null : Map<String, dynamic>.from(value));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _profile,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final p = snap.data;
        if (snap.hasError || p == null) {
          return const AccessDenied(
            message: 'No access profile found for this account.',
          );
        }
        switch (p['role']) {
          case 'admin':
            return AdminHome(profile: p);
          case 'manager':
            return ManagerHome(profile: p);
          default:
            return const AccessDenied(
              message: 'Your role is not allowed to use this app.',
            );
        }
      },
    );
  }
}

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'Logout',
        icon: const Icon(Icons.logout),
        onPressed: () => supabase.auth.signOut(),
      );
}

class AccessDenied extends StatelessWidget {
  const AccessDenied({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Access denied'),
          actions: const [LogoutButton()],
        ),
        body: Center(child: Text(message)),
      );
}

class AdminHome extends StatelessWidget {
  const AdminHome({super.key, required this.profile});
  final Map<String, dynamic> profile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Association Admin'),
        actions: const [LogoutButton()],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, ${profile['full_name']}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const Text('Registered schools'),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>(
                future: supabase.from('schools').select('id, name').order('name'),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return ListView(
                    children: [
                      for (final s in snap.data!)
                        ListTile(title: Text(s['name'] as String)),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ManagerHome extends StatelessWidget {
  const ManagerHome({super.key, required this.profile});
  final Map<String, dynamic> profile;

  @override
  Widget build(BuildContext context) {
    final school = (profile['schools'] as Map?)?['name'] ?? 'Unassigned school';
    return Scaffold(
      appBar: AppBar(
        title: Text('Team Manager – $school'),
        actions: const [LogoutButton()],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, ${profile['full_name']}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const Text('Athlete records for your school will appear here.'),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () async {
                final rows = await supabase.from('schools').select('name');
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Schools visible to you: ${rows.length}'),
                  ),
                );
              },
              child: const Text('Test: try to load all schools'),
            ),
          ],
        ),
      ),
    );
  }
}