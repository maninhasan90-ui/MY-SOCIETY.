import 'dart:math' as math;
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

  // Initialize Google Sign-In only once at startup.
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
  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  bool loading = false;
  bool otpSent = false;
  String verificationId = '';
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

      await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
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

  Future<void> sendOtp() async {
    final phone = phoneController.text.trim();

    if (phone.isEmpty || !phone.startsWith('+')) {
      setState(() {
        errorMessage =
            'Enter phone number with country code. Example: +60123456789';
      });
      return;
    }

    setState(() {
      loading = true;
      errorMessage = '';
    });

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone,
        timeout: const Duration(seconds: 60),

        verificationCompleted: (PhoneAuthCredential credential) async {
          await FirebaseAuth.instance.signInWithCredential(
            credential,
          );
        },

        verificationFailed: (FirebaseAuthException e) {
          if (!mounted) return;
          setState(() {
            loading = false;
            errorMessage = e.message ?? 'Phone verification failed.';
          });
        },

        codeSent: (String id, int? resendToken) {
          if (!mounted) return;
          setState(() {
            verificationId = id;
            otpSent = true;
            loading = false;
          });
        },

        codeAutoRetrievalTimeout: (String id) {
          verificationId = id;
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Could not send OTP: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> verifyOtp() async {
    final code = otpController.text.trim();

    if (code.isEmpty || verificationId.isEmpty) {
      setState(() {
        errorMessage = 'Enter the OTP code.';
      });
      return;
    }

    setState(() {
      loading = true;
      errorMessage = '';
    });

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: code,
      );

      await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e.message ?? 'Invalid OTP.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'OTP verification failed: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const cyan = Color(0xFF18C8FF);
    const navy = Color(0xFF020B19);
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: navy,
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _NeonCityPainter()),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 26,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xCC071A31),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: cyan.withOpacity(.55)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.language, color: cyan, size: 16),
                                SizedBox(width: 6),
                                Text('English', style: TextStyle(color: Colors.white, fontSize: 12)),
                                Icon(Icons.keyboard_arrow_down, color: Colors.white70, size: 17),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: screenWidth < 360 ? 112 : 132,
                          height: screenWidth < 360 ? 112 : 132,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: cyan.withOpacity(.35), blurRadius: 30, spreadRadius: 3),
                              BoxShadow(color: const Color(0xFF176BFF).withOpacity(.25), blurRadius: 48),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/ms_society_3d_logo.png',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(colors: [Color(0xFF173C69), Color(0xFF061426)]),
                                ),
                                child: Center(
                                  child: Text('MS', style: TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w900)),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'MY SOCIETY',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 29,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.0,
                            shadows: [Shadow(color: cyan, blurRadius: 15)],
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Chat  •  Voice Room  •  Community',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFFB8DDF8), fontSize: 12, letterSpacing: .4),
                        ),
                        const SizedBox(height: 13),
                        Row(
                          children: const [
                            _LoginFeature(icon: Icons.chat_bubble_rounded, label: 'Chat'),
                            SizedBox(width: 8),
                            _LoginFeature(icon: Icons.mic_rounded, label: 'Voice Room'),
                            SizedBox(width: 8),
                            _LoginFeature(icon: Icons.groups_rounded, label: 'Community'),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(maxWidth: 460),
                          padding: const EdgeInsets.fromLTRB(17, 17, 17, 15),
                          decoration: BoxDecoration(
                            color: const Color(0xE8071A30),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(color: cyan.withOpacity(.85), width: 1.2),
                            boxShadow: [
                              BoxShadow(color: cyan.withOpacity(.17), blurRadius: 25, spreadRadius: 1),
                            ],
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'Welcome Back',
                                style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Sign in to continue to MY SOCIETY',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Color(0xFFB8CDE0), fontSize: 12),
                              ),
                              const SizedBox(height: 15),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton.icon(
                                  onPressed: loading ? null : googleLogin,
                                  icon: const Text('G', style: TextStyle(color: Color(0xFF4285F4), fontSize: 23, fontWeight: FontWeight.w900)),
                                  label: const Text('Continue with Google', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF17283A),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 9),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: OutlinedButton.icon(
                                  onPressed: null,
                                  icon: const Icon(Icons.facebook, color: Color(0xFF58A1FF), size: 23),
                                  label: const Text('Continue with Facebook', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                                  style: OutlinedButton.styleFrom(
                                    disabledForegroundColor: Colors.white,
                                    side: BorderSide(color: cyan.withOpacity(.8)),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 9),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: OutlinedButton.icon(
                                  onPressed: null,
                                  icon: const Icon(Icons.phone_iphone_rounded, color: cyan, size: 21),
                                  label: const Text('Continue with Phone Number', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                                  style: OutlinedButton.styleFrom(
                                    disabledForegroundColor: Colors.white,
                                    side: BorderSide(color: cyan.withOpacity(.8)),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                                  ),
                                ),
                              ),
                              if (loading) ...[
                                const SizedBox(height: 12),
                                const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: cyan)),
                              ],
                              if (errorMessage.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Text(errorMessage, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
                              ],
                              const SizedBox(height: 12),
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.verified_user_rounded, color: cyan, size: 17),
                                  SizedBox(width: 7),
                                  Text('Secure Login  •  OTP Verification', style: TextStyle(color: Color(0xFFB8DDF8), fontSize: 11)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'CONNECT • SHARE • BELONG',
                          style: TextStyle(color: Color(0xFF4E9DCB), fontSize: 9, letterSpacing: 2, fontWeight: FontWeight.w600),
                        ),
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

class _LoginFeature extends StatelessWidget {
  final IconData icon;
  final String label;
  const _LoginFeature({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 66,
        decoration: BoxDecoration(
          color: const Color(0xD908203A),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFF168BD2).withOpacity(.8)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF39C9FF), size: 23),
            const SizedBox(height: 4),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _NeonCityPainter extends CustomPainter {
  const _NeonCityPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF061B3A),
          Color(0xFF031329),
          Color(0xFF010916),
          Color(0xFF010713),
        ],
        stops: [0.0, 0.38, 0.72, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, bg);

    // Soft blue atmospheric glow behind the logo and city.
    final glowPaint = Paint()
      ..color = const Color(0xFF087CC4).withOpacity(.16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 46);
    canvas.drawCircle(
      Offset(size.width * .5, size.height * .36),
      size.width * .48,
      glowPaint,
    );

    // Large curved neon accents in the upper-left and upper-right corners.
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..shader = const LinearGradient(
        colors: [Color(0x0025BFFF), Color(0xFF168BFF), Color(0xFF27D8FF)],
      ).createShader(rect)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    final leftArc = Path()
      ..moveTo(-size.width * .18, size.height * .25)
      ..cubicTo(
        size.width * .12, size.height * .22,
        size.width * .27, size.height * .08,
        size.width * .48, -size.height * .10,
      );
    final rightArc = Path()
      ..moveTo(size.width * .58, -size.height * .10)
      ..cubicTo(
        size.width * .78, size.height * .12,
        size.width * .86, size.height * .29,
        size.width * 1.18, size.height * .20,
      );
    canvas.drawPath(leftArc, arcPaint);
    canvas.drawPath(rightArc, arcPaint);

    // Futuristic city skyline on both sides, leaving the centre readable.
    final buildingPaint = Paint()..color = const Color(0xFF061B34);
    final edgePaint = Paint()
      ..color = const Color(0xFF087FC0).withOpacity(.52)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8;
    final windowPaint = Paint()..color = const Color(0xFF20C7FF).withOpacity(.58);
    final horizonY = size.height * .405;
    final buildings = <Rect>[
      Rect.fromLTWH(0, horizonY - 74, size.width * .045, 112),
      Rect.fromLTWH(size.width * .035, horizonY - 105, size.width * .055, 143),
      Rect.fromLTWH(size.width * .085, horizonY - 58, size.width * .045, 96),
      Rect.fromLTWH(size.width * .125, horizonY - 88, size.width * .052, 126),
      Rect.fromLTWH(size.width * .175, horizonY - 48, size.width * .045, 86),
      Rect.fromLTWH(size.width * .215, horizonY - 70, size.width * .035, 108),
      Rect.fromLTWH(size.width * .755, horizonY - 56, size.width * .045, 94),
      Rect.fromLTWH(size.width * .795, horizonY - 92, size.width * .052, 130),
      Rect.fromLTWH(size.width * .845, horizonY - 48, size.width * .045, 86),
      Rect.fromLTWH(size.width * .885, horizonY - 112, size.width * .058, 150),
      Rect.fromLTWH(size.width * .94, horizonY - 72, size.width * .06, 110),
    ];
    for (int index = 0; index < buildings.length; index++) {
      final building = buildings[index];
      canvas.drawRect(building, buildingPaint);
      canvas.drawRect(building, edgePaint);
      final stepX = building.width < 20 ? 6.0 : 8.0;
      for (double x = building.left + 4; x < building.right - 3; x += stepX) {
        for (double y = building.top + 9; y < building.bottom - 5; y += 13) {
          if (((x + y + index * 7).round() % 3) != 0) {
            canvas.drawRect(
              Rect.fromLTWH(x, y, 2.2, 4.0),
              windowPaint,
            );
          }
        }
      }
    }

    // Bright curved city horizon and layered light trails.
    final horizonGlow = Paint()
      ..color = const Color(0xFF00BFFF).withOpacity(.30)
      ..strokeWidth = 13
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    final horizon = Path()
      ..moveTo(-size.width * .08, horizonY + 8)
      ..quadraticBezierTo(
        size.width * .5, horizonY + size.height * .10,
        size.width * 1.08, horizonY + 8,
      );
    canvas.drawPath(horizon, horizonGlow);
    final horizonLine = Paint()
      ..color = const Color(0xFF22CFFF).withOpacity(.85)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(horizon, horizonLine);
    for (int i = 0; i < 3; i++) {
      final trail = Path()
        ..moveTo(-size.width * .05, horizonY + 18 + i * 8)
        ..quadraticBezierTo(
          size.width * .5, horizonY + size.height * (.13 + i * .018),
          size.width * 1.05, horizonY + 18 + i * 8,
        );
      canvas.drawPath(
        trail,
        Paint()
          ..color = const Color(0xFF087FC0).withOpacity(.32 - i * .06)
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke,
      );
    }

    // Digital Earth at the bottom: latitude/longitude curves and network nodes.
    final globeCenter = Offset(size.width * .5, size.height * 1.015);
    final globeWidth = size.width * 1.18;
    final globeHeight = size.width * .53;
    final globeRect = Rect.fromCenter(
      center: globeCenter,
      width: globeWidth,
      height: globeHeight,
    );
    final globeGlow = Paint()
      ..color = const Color(0xFF078DFF).withOpacity(.25)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13);
    canvas.drawArc(globeRect, math.pi, math.pi, false, globeGlow);

    final globeLine = Paint()
      ..color = const Color(0xFF20BFFF).withOpacity(.52)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawArc(globeRect, math.pi, math.pi, false, globeLine);

    for (int i = -4; i <= 4; i++) {
      final x = size.width * .5 + i * size.width * .105;
      final curve = Path()
        ..moveTo(x, globeRect.top + globeRect.height * .08)
        ..cubicTo(
          size.width * .5 + i * size.width * .19,
          size.height * .83,
          size.width * .5 + i * size.width * .19,
          size.height * 1.04,
          x,
          globeRect.bottom,
        );
      canvas.drawPath(curve, globeLine);
    }
    for (int i = 1; i <= 4; i++) {
      final y = globeRect.top + i * globeRect.height * .19;
      final latitude = Rect.fromCenter(
        center: Offset(size.width * .5, y),
        width: globeWidth * (1 - i * .105),
        height: 12 + i * 3.0,
      );
      canvas.drawOval(latitude, globeLine);
    }

    final nodes = <Offset>[
      Offset(size.width * .13, size.height * .925),
      Offset(size.width * .25, size.height * .955),
      Offset(size.width * .39, size.height * .91),
      Offset(size.width * .51, size.height * .965),
      Offset(size.width * .66, size.height * .915),
      Offset(size.width * .80, size.height * .95),
      Offset(size.width * .91, size.height * .91),
    ];
    final networkPaint = Paint()
      ..color = const Color(0xFF21D8FF).withOpacity(.72)
      ..strokeWidth = 1;
    for (int i = 0; i < nodes.length - 1; i++) {
      canvas.drawLine(nodes[i], nodes[i + 1], networkPaint);
    }
    final nodeGlow = Paint()
      ..color = const Color(0xFF00BFFF).withOpacity(.8)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    final nodePaint = Paint()..color = const Color(0xFF9AF5FF);
    for (final point in nodes) {
      canvas.drawCircle(point, 5, nodeGlow);
      canvas.drawCircle(point, 2.1, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// MAIN APP SHELL — Chat, Voice Room, MY SOCIETY and Profile only.

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  void openTab(int index) => setState(() => selectedIndex = index);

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
        scaffoldBackgroundColor: const Color(0xFF030D1A),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('MY SOCIETY 👑',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19)),
                    Text('Chat • Voice • Community',
                      style: TextStyle(fontSize: 11, color: Colors.white70)),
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
              icon: const Icon(Icons.notifications_none),
            ),
            PopupMenuButton<String>(
              tooltip: 'Account',
              onSelected: (value) {
                if (value == 'profile') openTab(3);
                if (value == 'logout') logout();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'profile', child: Text('Profile')),
                PopupMenuItem(value: 'logout', child: Text('Log out')),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: const Color(0xFF08A9FF),
                  backgroundImage: FirebaseAuth.instance.currentUser?.photoURL != null
                    ? NetworkImage(FirebaseAuth.instance.currentUser!.photoURL!)
                    : null,
                  child: FirebaseAuth.instance.currentUser?.photoURL == null
                    ? const Icon(Icons.person, color: Colors.white)
                    : null,
                ),
              ),
            ),
          ],
        ),
        body: IndexedStack(index: selectedIndex, children: pages),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF061426),
            border: Border(top: BorderSide(color: Color(0xFF14558A), width: 1.2)),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
                  selectedIcon: Icon(Icons.chat_bubble, color: Color(0xFF20B5FF)),
                  label: 'Chat',
                ),
                NavigationDestination(
                  icon: Icon(Icons.mic_none),
                  selectedIcon: Icon(Icons.mic, color: Color(0xFF20B5FF)),
                  label: 'Voice Room',
                ),
                NavigationDestination(
                  icon: Icon(Icons.public),
                  selectedIcon: Icon(Icons.public, color: Color(0xFF20B5FF)),
                  label: 'MY SOCIETY',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person, color: Color(0xFF20B5FF)),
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
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}

class _StoryBubble extends StatelessWidget {
  final String label;
  final bool add;

  const _StoryBubble({required this.label, this.add = false});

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
              border: Border.all(color: const Color(0xFF08A9FF), width: 2.5),
            ),
            child: CircleAvatar(
              radius: 27,
              backgroundColor: const Color(0xFF123B5D),
              child: Icon(
                add ? Icons.add : Icons.person,
                color: const Color(0xFF20B5FF),
                size: add ? 30 : 27,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Colors.white)),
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
    final query = searchController.text.toLowerCase().trim();

    final filtered = contacts.where((contact) {
      return contact['name']!.toLowerCase().contains(query) ||
          contact['id']!.toLowerCase().contains(query);
    }).toList();

    return Column(
      children: [
        SizedBox(
          height: 112,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            children: const [
              _StoryBubble(label: 'My Story', add: true),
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
              hintStyle: const TextStyle(color: Colors.white60),
              prefixIconColor: const Color(0xFF20B5FF),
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
              ? const Center(child: Text('No users found'))
              : ListView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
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
                        contentPadding: const EdgeInsets.all(14),
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFF123B5D),
                          child: Icon(Icons.person, color: Color(0xFF20B5FF)),
                        ),
                        title: Text(contact['name']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        subtitle: Text('ID: ${contact['id']}', style: const TextStyle(color: Colors.white70)),
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: blue,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ConversationPage(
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

class _ConversationPageState extends State<ConversationPage> {
  final TextEditingController messageController =
      TextEditingController();

  final ScrollController scrollController = ScrollController();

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
            Text(widget.name, style: const TextStyle(fontSize: 17)),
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
                    constraints: const BoxConstraints(maxWidth: 280),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: mine ? const Color(0xFF087FD1) : const Color(0xFF0B1B30),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      message['text'] as String,
                      style: TextStyle(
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
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Write a private message...',
                        filled: true,
                        fillColor: const Color(0xFF0B1B30),
                        hintStyle: const TextStyle(color: Colors.white54),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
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
              child: Icon(Icons.person, size: 45, color: Color(0xFF20B5FF)),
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
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
