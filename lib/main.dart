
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
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.people_alt_rounded,
                  size: 85,
                  color: blue,
                ),
                const SizedBox(height: 18),
                const Text(
                  'MY SOCIETY',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: darkBlue,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Welcome! Sign in to continue.',
                  style: TextStyle(color: Colors.blueGrey),
                ),
                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed: loading ? null : googleLogin,
                    icon: const Icon(Icons.g_mobiledata, size: 30),
                    label: const Text('Continue with Google'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: darkBlue,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('OR'),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),

                const SizedBox(height: 24),

                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Phone number',
                    hintText: '+60123456789',
                    prefixIcon: const Icon(Icons.phone),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),

                if (otpSent) ...[
                  const SizedBox(height: 14),
                  TextField(
                    controller: otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: InputDecoration(
                      labelText: 'Enter OTP',
                      prefixIcon: const Icon(Icons.lock),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: loading
                        ? null
                        : otpSent
                            ? verifyOtp
                            : sendOtp,
                    child: Text(
                      otpSent ? 'Verify OTP' : 'Send OTP',
                    ),
                  ),
                ),

                if (loading) ...[
                  const SizedBox(height: 20),
                  const CircularProgressIndicator(),
                ],

                if (errorMessage.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    errorMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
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

  Widget _bottomItem({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required int index,
  }) {
    final selected = selectedIndex == index;
    return GestureDetector(
      onTap: () => openTab(index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 7),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF073F70) : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              boxShadow: selected
                  ? const [BoxShadow(color: Color(0x6600AFFF), blurRadius: 14)]
                  : const [],
            ),
            child: Icon(selected ? selectedIcon : icon,
              color: selected ? const Color(0xFF20B5FF) : Colors.white,
              size: 27),
          ),
          const SizedBox(height: 3),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            )),
        ],
      ),
    );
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
              const CircleAvatar(
                radius: 22,
                backgroundColor: Color(0xFF087FD1),
                child: Text('MS', style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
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
          height: 92,
          decoration: const BoxDecoration(
            color: Color(0xFF061426),
            border: Border(top: BorderSide(color: Color(0xFF14558A), width: 1.2)),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(color: Color(0x33109FFF), blurRadius: 18, spreadRadius: 1),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: _bottomItem(
                    icon: Icons.chat_bubble_outline,
                    selectedIcon: Icons.chat_bubble,
                    label: 'Chat',
                    index: 0,
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => openTab(1),
                    behavior: HitTestBehavior.opaque,
                    child: Transform.translate(
                      offset: const Offset(0, -15),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFF087BFF), Color(0xFF00C6FF)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              border: Border.all(color: const Color(0xFF38D5FF), width: 3),
                              boxShadow: const [
                                BoxShadow(color: Color(0x9900AFFF), blurRadius: 20, spreadRadius: 3),
                              ],
                            ),
                            child: Icon(
                              selectedIndex == 1 ? Icons.mic : Icons.mic_none,
                              color: Colors.white,
                              size: 42,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text('Voice Room',
                            maxLines: 1,
                            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _bottomItem(
                    icon: Icons.public_outlined,
                    selectedIcon: Icons.public,
                    label: 'MY SOCIETY',
                    index: 2,
                  ),
                ),
                Expanded(
                  child: _bottomItem(
                    icon: Icons.person_outline,
                    selectedIcon: Icons.person,
                    label: 'Profile',
                    index: 3,
                  ),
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
