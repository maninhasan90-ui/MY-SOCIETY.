
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'firebase_options.dart';
import 'voice_room_tab.dart';
import 'society_tab.dart';

const String webClientId =
    '274089778083-e6picodsvkik1qhjmjaaiedokmp9g8pr.apps.googleusercontent.com';

const Color blue = Color(0xFF3978D5);
const Color background = Color(0xFFF4F7FC);
const Color darkBlue = Color(0xFF20334F);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await GoogleSignIn.instance.initialize(
    serverClientId: webClientId,
  );

  runApp(const MySocietyApp());
}

class MySocietyApp extends StatelessWidget {
  const MySocietyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MY SOCIETY',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        scaffoldBackgroundColor: background,
      ),
      home: const AuthGate(),
    );
  }
}

// AUTH GATE

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const HomePage();
        }

        return const LoginPage();
      },
    );
  }
}

// LOGIN PAGE

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool loading = false;
  String errorMessage = '';

  Future<void> googleLogin() async {
    setState(() {
      loading = true;
      errorMessage = '';
    });

    try {
      final googleUser =
          await GoogleSignIn.instance.authenticate();

      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception(
          'Google did not return an ID token. Check OAuth configuration.',
        );
      }

      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e.message ?? 'Google login failed.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Google login failed: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const cyan = Color(0xFF08D5FF);
    const navy = Color(0xFF020B1B);

    return Scaffold(
      backgroundColor: navy,
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(
              painter: _NeonLoginBackdropPainter(),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 760;
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    18,
                    compact ? 5 : 12,
                    18,
                    22,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 39,
                    ),
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF071A32),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: const Color(0xFF83BFFF),
                                width: 1.2,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.language,
                                    color: Colors.white, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'English',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 5),
                                Icon(Icons.keyboard_arrow_down,
                                    color: Colors.white, size: 18),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: compact ? 3 : 8),
                        _ThreeDMSLogo(size: compact ? 148 : 178),
                        SizedBox(height: compact ? 4 : 9),
                        const Text(
                          'MY SOCIETY',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            height: 1.05,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            letterSpacing: 1.1,
                            shadows: [
                              Shadow(
                                color: Color(0xFF168DFF),
                                blurRadius: 18,
                              ),
                              Shadow(
                                color: Colors.black87,
                                offset: Offset(2, 4),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Chat • Voice Room • Community',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFD0E5FF),
                            fontSize: 15,
                            letterSpacing: .3,
                          ),
                        ),
                        SizedBox(height: compact ? 17 : 25),
                        Row(
                          children: const [
                            _LoginFeatureCard(
                              icon: Icons.chat_bubble,
                              label: 'Chat',
                            ),
                            SizedBox(width: 9),
                            _LoginFeatureCard(
                              icon: Icons.mic,
                              label: 'Voice Room',
                            ),
                            SizedBox(width: 9),
                            _LoginFeatureCard(
                              icon: Icons.groups,
                              label: 'Community',
                            ),
                          ],
                        ),
                        SizedBox(height: compact ? 19 : 27),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.fromLTRB(
                            compact ? 16 : 20,
                            compact ? 19 : 24,
                            compact ? 16 : 20,
                            compact ? 17 : 21,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xE9081B35),
                            borderRadius: BorderRadius.circular(31),
                            border: Border.all(
                              color: const Color(0xFF159DFF),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: cyan.withOpacity(.23),
                                blurRadius: 26,
                                spreadRadius: 1,
                              ),
                              const BoxShadow(
                                color: Color(0x66000000),
                                blurRadius: 18,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'Welcome Back',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 29,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 7),
                              const Text(
                                'Sign in to continue to MY SOCIETY',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFFC6D8EE),
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(height: compact ? 19 : 25),

                              // Google sign-in is the only active login method.
                              SizedBox(
                                width: double.infinity,
                                height: 58,
                                child: ElevatedButton(
                                  onPressed: loading ? null : googleLogin,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF101827),
                                    elevation: 3,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(32),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'G',
                                        style: TextStyle(
                                          fontSize: 30,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF4285F4),
                                        ),
                                      ),
                                      SizedBox(width: 13),
                                      Flexible(
                                        child: Text(
                                          'Continue with Google',
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: Color(0xFF91A9C7),
                                      thickness: 1,
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 14),
                                    child: Text(
                                      'OR',
                                      style: TextStyle(
                                        color: Color(0xFFD4E4F7),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      color: Color(0xFF91A9C7),
                                      thickness: 1,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),

                              // Facebook is shown for the planned future integration.
                              _LoginOutlineButton(
                                icon: Icons.facebook,
                                iconColor: const Color(0xFF1877F2),
                                label: 'Continue with Facebook',
                              ),
                              const SizedBox(height: 12),

                              // Phone UI is visible but not connected yet.
                              Container(
                                height: 56,
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 13),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF07172D),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: const Color(0xFF51CFFF),
                                    width: 1.5,
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    Text('🇲🇾',
                                        style: TextStyle(fontSize: 23)),
                                    SizedBox(width: 8),
                                    Text(
                                      '+60',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Icon(Icons.keyboard_arrow_down,
                                        color: Color(0xFFBFD7F0)),
                                    SizedBox(width: 12),
                                    SizedBox(
                                      height: 28,
                                      child: VerticalDivider(
                                        color: Color(0xFF8AAAC9),
                                        width: 1,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Icon(Icons.call,
                                        color: Color(0xFFD4E8FF), size: 22),
                                    SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Phone number',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Color(0xFFC5D8EE),
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                height: 56,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF06C8F5),
                                      Color(0xFF087BFF),
                                      Color(0xFF123DEB),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: cyan.withOpacity(.30),
                                      blurRadius: 15,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Text(
                                    'Continue with Phone',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                              if (loading) ...[
                                const SizedBox(height: 16),
                                const CircularProgressIndicator(
                                  color: cyan,
                                ),
                              ],
                              if (errorMessage.isNotEmpty) ...[
                                const SizedBox(height: 13),
                                Text(
                                  errorMessage,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 17),
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.verified_user_outlined,
                                    color: cyan,
                                    size: 25,
                                  ),
                                  SizedBox(width: 9),
                                  Flexible(
                                    child: Text(
                                      'Secure Login • OTP Verification',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Color(0xFFD0E1F5),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 25),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginFeatureCard extends StatelessWidget {
  final IconData icon;
  final String label;

  const _LoginFeatureCard({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 91,
        decoration: BoxDecoration(
          color: const Color(0xD9071B34),
          borderRadius: BorderRadius.circular(21),
          border: Border.all(
            color: const Color(0xFF1765A8),
            width: 1.2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x3311AFFF),
              blurRadius: 12,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF08D5FF), size: 31),
            const SizedBox(height: 7),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginOutlineButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;

  const _LoginOutlineButton({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: null,
        style: OutlinedButton.styleFrom(
          disabledForegroundColor: const Color(0xFFD2E1F2),
          side: const BorderSide(
            color: Color(0xFF43C9FF),
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThreeDMSLogo extends StatelessWidget {
  final double size;

  const _ThreeDMSLogo({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + 35,
      height: size + 22,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF07172D),
                  Color(0xFF020A19),
                  Color(0xFF0A2A56),
                ],
              ),
              border: Border.all(
                color: const Color(0xFF05D9FF),
                width: 5,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xFF008DFF),
                  blurRadius: 27,
                  spreadRadius: 4,
                ),
                BoxShadow(
                  color: Color(0xFF00D9FF),
                  blurRadius: 9,
                  spreadRadius: 1,
                ),
                BoxShadow(
                  color: Colors.black,
                  blurRadius: 12,
                  offset: Offset(0, 8),
                ),
              ],
            ),
          ),
          Container(
            width: size * .78,
            height: size * .78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF087BFF),
                width: 8,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xFF006DFF),
                  blurRadius: 13,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          Text(
            'MS',
            style: TextStyle(
              fontSize: size * .43,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: -2,
              foreground: Paint()
                ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFFFFFF),
                    Color(0xFFD8E8FF),
                    Color(0xFF7E9DBF),
                    Color(0xFFFFFFFF),
                  ],
                ).createShader(
                  const Rect.fromLTWH(0, 0, 180, 100),
                ),
              shadows: const [
                Shadow(
                  color: Color(0xFF0B5B9F),
                  offset: Offset(2, 4),
                  blurRadius: 2,
                ),
                Shadow(
                  color: Colors.black,
                  offset: Offset(3, 6),
                  blurRadius: 5,
                ),
              ],
            ),
          ),
          Positioned(
            top: size * .02,
            child: CustomPaint(
              size: Size(size * .42, size * .24),
              painter: _GoldCrownPainter(),
            ),
          ),
          Positioned(
            bottom: -2,
            child: Container(
              width: size * .88,
              height: 13,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                border: Border.all(
                  color: const Color(0xFF08D5FF),
                  width: 2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFF00BFFF),
                    blurRadius: 13,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldCrownPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .08, size.height * .32)
      ..lineTo(size.width * .25, size.height * .55)
      ..lineTo(size.width * .36, size.height * .12)
      ..lineTo(size.width * .51, size.height * .52)
      ..lineTo(size.width * .68, size.height * .08)
      ..lineTo(size.width * .78, size.height * .55)
      ..lineTo(size.width * .94, size.height * .30)
      ..lineTo(size.width * .86, size.height * .88)
      ..lineTo(size.width * .15, size.height * .88)
      ..close();

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFF2A0),
          Color(0xFFFFC52E),
          Color(0xFFB86A00),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.fill;

    canvas.drawShadow(path, Colors.black, 5, true);
    canvas.drawPath(path, paint);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFE8A0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    final base = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * .14,
        size.height * .78,
        size.width * .72,
        size.height * .17,
      ),
      const Radius.circular(3),
    );
    canvas.drawRRect(
      base,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFE68A), Color(0xFFB86B00)],
        ).createShader(base.outerRect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NeonLoginBackdropPainter extends CustomPainter {
  const _NeonLoginBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF03152E),
            Color(0xFF010816),
            Color(0xFF00142B),
          ],
        ).createShader(rect),
    );

    final glow = Paint()
      ..color = const Color(0xFF087EFF).withOpacity(.20)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 45);
    canvas.drawCircle(
      Offset(size.width * .5, size.height * .35),
      size.width * .55,
      glow,
    );

    // Neon city silhouettes behind the login panel.
    final buildingPaint = Paint()..color = const Color(0xFF05264A);
    final lightPaint = Paint()
      ..color = const Color(0xFF16BFFF).withOpacity(.75)
      ..strokeWidth = 1.2;
    for (int i = 0; i < 25; i++) {
      final x = size.width * i / 24;
      final h = 35.0 + ((i * 37) % 85);
      final w = size.width / 28;
      final y = size.height * .49 - h;
      canvas.drawRect(
        Rect.fromLTWH(x, y, w, h),
        buildingPaint,
      );
      for (int row = 0; row < 4; row++) {
        for (int col = 0; col < 2; col++) {
          final wx = x + 4 + col * (w * .42);
          final wy = y + 8 + row * 13;
          if (wx < x + w && wy < size.height * .49) {
            canvas.drawRect(
              Rect.fromLTWH(wx, wy, 2.2, 3.5),
              lightPaint,
            );
          }
        }
      }
    }

    final skyline = Paint()
      ..color = const Color(0xFF00AFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    final wave = Path()
      ..moveTo(0, size.height * .49)
      ..quadraticBezierTo(
        size.width * .20,
        size.height * .43,
        size.width * .38,
        size.height * .49,
      )
      ..quadraticBezierTo(
        size.width * .55,
        size.height * .54,
        size.width * .72,
        size.height * .49,
      )
      ..quadraticBezierTo(
        size.width * .88,
        size.height * .43,
        size.width,
        size.height * .48,
      );
    canvas.drawPath(wave, skyline);

    // Glowing digital globe at the bottom.
    final globeCenter = Offset(size.width * .5, size.height * 1.04);
    final globeRadius = size.width * .72;
    final globePaint = Paint()
      ..color = const Color(0xFF008EFF).withOpacity(.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawCircle(globeCenter, globeRadius, globePaint);
    for (int i = 1; i <= 5; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: globeCenter,
          width: globeRadius * 2,
          height: globeRadius * (i * .29),
        ),
        globePaint,
      );
    }
    for (int i = -4; i <= 4; i++) {
      final x = globeCenter.dx + i * size.width * .14;
      final path = Path()
        ..moveTo(x, size.height)
        ..quadraticBezierTo(
          globeCenter.dx,
          size.height * .82,
          globeCenter.dx + (x - globeCenter.dx) * .25,
          size.height * .72,
        );
      canvas.drawPath(path, globePaint);
    }
    final nodePaint = Paint()
      ..color = const Color(0xFF16DFFF)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    for (int i = 0; i < 7; i++) {
      final x = size.width * (i + 1) / 8;
      final y = size.height * (.94 + (i.isEven ? .025 : -.01));
      canvas.drawCircle(Offset(x, y), 3, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
// MAIN APP SHELL

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  void openTab(int index) {
    setState(() => selectedIndex = index);
  }

  Future<void> logout() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const ChatTab(),
      const VoiceRoomTab(),
      const SocietyTab(),
      const ProfileTab(),
    ];

    return Theme(
      data: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF08A9FF),
          surface: Color(0xFF0A1A2D),
        ),
        scaffoldBackgroundColor:
            Color(0xFF030D1A),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF030D1A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF061222),
          foregroundColor: Colors.white,
          titleSpacing: 16,
          title: Row(
            children: [
              Image.asset(
                'ms_logo.jpg.jpg',
                width: 48,
                height: 48,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MY SOCIETY 👑',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 19,
                      ),
                    ),
                    Text(
                      'Chat • Voice • Community',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Search',
              onPressed: () => openTab(0),
              icon: const Icon(Icons.search),
            ),
            IconButton(
              tooltip: 'Notifications',
              onPressed: () {},
              icon: const Icon(
                Icons.notifications_none,
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Account',
              onSelected: (value) {
                if (value == 'profile') openTab(3);
                if (value == 'logout') logout();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'profile',
                  child: Text('Profile'),
                ),
                PopupMenuItem(
                  value: 'logout',
                  child: Text('Log out'),
                ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                ),
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor:
                      const Color(0xFF08A9FF),
                  backgroundImage:
                      FirebaseAuth.instance.currentUser
                                  ?.photoURL !=
                              null
                          ? NetworkImage(
                              FirebaseAuth.instance
                                  .currentUser!.photoURL!,
                            )
                          : null,
                  child: FirebaseAuth.instance.currentUser
                              ?.photoURL ==
                          null
                      ? const Icon(
                          Icons.person,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
            ),
          ],
        ),
        body: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF061426),
            border: Border(
              top: BorderSide(
                color: Color(0xFF14558A),
                width: 1.2,
              ),
            ),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: SafeArea(
            top: false,
            child: NavigationBar(
              height: 72,
              backgroundColor: Colors.transparent,
              indicatorColor: const Color(0xFF073F70),
              selectedIndex: selectedIndex,
              onDestinationSelected: openTab,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.chat_bubble_outline),
                  selectedIcon: Icon(
                    Icons.chat_bubble,
                    color: Color(0xFF20B5FF),
                  ),
                  label: 'Chat',
                ),
                NavigationDestination(
                  icon: Icon(Icons.mic_none),
                  selectedIcon: Icon(
                    Icons.mic,
                    color: Color(0xFF20B5FF),
                  ),
                  label: 'Voice Room',
                ),
                NavigationDestination(
                  icon: Icon(Icons.public),
                  selectedIcon: Icon(
                    Icons.public,
                    color: Color(0xFF20B5FF),
                  ),
                  label: 'MY SOCIETY',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(
                    Icons.person,
                    color: Color(0xFF20B5FF),
                  ),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// HOME TAB

class HomeTab extends StatelessWidget {
  final VoidCallback onChat;
  final VoidCallback onVoice;
  final VoidCallback onProfile;

  const HomeTab({
    super.key,
    required this.onChat,
    required this.onVoice,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Welcome!',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Connect with your society.',
          style: TextStyle(color: Colors.blueGrey),
        ),
        const SizedBox(height: 24),
        _homeCard(
          Icons.chat,
          'Private Chat',
          'Chat privately with your friends',
          onChat,
        ),
        _homeCard(
          Icons.mic,
          'Voice Room',
          'Join a voice room',
          onVoice,
        ),
        _homeCard(
          Icons.person,
          'My Profile',
          'View your profile',
          onProfile,
        ),
      ],
    );
  }

  Widget _homeCard(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback action,
  ) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        onTap: action,
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE5EEFC),
          child: Icon(icon, color: blue),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
      ),
    );
  }
}

class _StoryBubble extends StatelessWidget {
  final String label;
  final bool add;

  const _StoryBubble({
    required this.label,
    this.add = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF08A9FF),
                width: 2.5,
              ),
            ),
            child: CircleAvatar(
              radius: 27,
              backgroundColor:
                  const Color(0xFF123B5D),
              child: Icon(
                add ? Icons.add : Icons.person,
                color: const Color(0xFF20B5FF),
                size: add ? 30 : 27,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// PRIVATE CHAT TAB

class ChatTab extends StatefulWidget {
  const ChatTab({super.key});

  @override
  State<ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<ChatTab> {
  final TextEditingController searchController =
      TextEditingController();

  final List<Map<String, String>> contacts = [
    {'name': 'Demo Friend 1', 'id': 'MS100001'},
    {'name': 'Demo Friend 2', 'id': 'MS100002'},
    {'name': 'Demo Friend 3', 'id': 'MS100003'},
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query =
        searchController.text.toLowerCase().trim();

    final filtered = contacts.where((contact) {
      return contact['name']!
              .toLowerCase()
              .contains(query) ||
          contact['id']!
              .toLowerCase()
              .contains(query);
    }).toList();

    return Column(
      children: [
        SizedBox(
          height: 112,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            children: const [
              _StoryBubble(
                label: 'My Story',
                add: true,
              ),
              _StoryBubble(label: 'Friends'),
              _StoryBubble(label: 'Nusrat'),
              _StoryBubble(label: 'Rafiq'),
              _StoryBubble(label: 'Mim'),
              _StoryBubble(label: 'Rahul'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search name or Society ID',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: const Color(0xFF0B1B30),
              hintStyle: const TextStyle(
                color: Colors.white60,
              ),
              prefixIconColor:
                  const Color(0xFF20B5FF),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Messages',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Text('No users found'),
                )
              : ListView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior
                          .onDrag,
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final contact = filtered[index];

                    return Card(
                      color: const Color(0xFF0B1B30),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      child: ListTile(
                        contentPadding:
                            const EdgeInsets.all(14),
                        leading: const CircleAvatar(
                          backgroundColor:
                              Color(0xFF123B5D),
                          child: Icon(
                            Icons.person,
                            color: Color(0xFF20B5FF),
                          ),
                        ),
                        title: Text(
                          contact['name']!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'ID: ${contact['id']}',
                          style: const TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: blue,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ConversationPage(
                                name: contact['name']!,
                                societyId: contact['id']!,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
        const Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            'Demo contacts only. Online messaging will be added with Firebase.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white54,
            ),
          ),
        ),
      ],
    );
  }
}

// PRIVATE CONVERSATION SCREEN

class ConversationPage extends StatefulWidget {
  final String name;
  final String societyId;

  const ConversationPage({
    super.key,
    required this.name,
    required this.societyId,
  });

  @override
  State<ConversationPage> createState() =>
      _ConversationPageState();
}

class _ConversationPageState
    extends State<ConversationPage> {
  final TextEditingController messageController =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  final List<Map<String, dynamic>> messages = [
    {'text': 'Welcome to MY SOCIETY!', 'mine': false},
    {'text': 'Hello!', 'mine': true},
  ];

  void sendMessage() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add({
        'text': text,
        'mine': true,
      });
      messageController.clear();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFF030D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF061222),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.name,
              style: const TextStyle(fontSize: 17),
            ),
            Text(
              widget.societyId,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.blueGrey,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                final mine = message['mine'] as bool;

                return Align(
                  alignment: mine
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints:
                        const BoxConstraints(maxWidth: 280),
                    margin: const EdgeInsets.only(
                      bottom: 12,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: mine
                          ? const Color(0xFF087FD1)
                          : const Color(0xFF0B1B30),
                      borderRadius:
                          BorderRadius.circular(18),
                    ),
                    child: Text(
                      message['text'] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              color: const Color(0xFF061426),
              padding: const EdgeInsets.fromLTRB(
                12,
                8,
                12,
                8,
              ),
              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => sendMessage(),
                      decoration: InputDecoration(
                        hintText:
                            'Write a private message...',
                        filled: true,
                        fillColor:
                            const Color(0xFF0B1B30),
                        hintStyle: const TextStyle(
                          color: Colors.white54,
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: sendMessage,
                    icon: const Icon(
                      Icons.send_rounded,
                      color: blue,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// PROFILE TAB

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 42,
              backgroundColor: Color(0xFF123B5D),
              child: Icon(
                Icons.person,
                size: 45,
                color: Color(0xFF20B5FF),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              user?.displayName ?? 'MY SOCIETY User',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              user?.email ?? user?.phoneNumber ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
