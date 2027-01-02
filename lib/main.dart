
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

  @override
  Widget build(BuildContext context) {
    const cyan = Color(0xFF08C9FF);
    const navy = Color(0xFF020D1D);

    return Scaffold(
      backgroundColor: navy,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF061B38),
              Color(0xFF020916),
              Color(0xFF00152D),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const SizedBox(height: 20),

                Container(
                  width: 155,
                  height: 155,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: cyan,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: cyan.withOpacity(0.4),
                        blurRadius: 25,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'ms_logo.jpg.jpg',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'MY SOCIETY',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Chat • Voice Room • Community',
                  style: TextStyle(
                    color: Color(0xFFB9D7F5),
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 25),

                Row(
                  children: [
                    _loginFeature(
                      Icons.chat_bubble,
                      'Chat',
                    ),
                    const SizedBox(width: 8),
                    _loginFeature(
                      Icons.mic,
                      'Voice Room',
                    ),
                    const SizedBox(width: 8),
                    _loginFeature(
                      Icons.groups,
                      'Community',
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF071B35),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: cyan),
                    boxShadow: [
                      BoxShadow(
                        color: cyan.withOpacity(0.18),
                        blurRadius: 22,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Welcome Back',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Sign in to continue to MY SOCIETY',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                        ),
                      ),

                      const SizedBox(height: 25),

                      // GOOGLE LOGIN - ACTIVE

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          onPressed:
                              loading ? null : googleLogin,
                          icon: const Text(
                            'G',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF4285F4),
                            ),
                          ),
                          label: const Text(
                            'Continue with Google',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // FACEBOOK - DESIGN ONLY

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: OutlinedButton.icon(
                          onPressed: null,
                          icon: const Icon(
                            Icons.facebook,
                            color: Color(0xFF1877F2),
                            size: 27,
                          ),
                          label: const Text(
                            'Continue with Facebook',
                          ),
                          style: OutlinedButton.styleFrom(
                            disabledForegroundColor:
                                Colors.white70,
                            side: const BorderSide(color: cyan),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // PHONE - DESIGN ONLY

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: OutlinedButton.icon(
                          onPressed: null,
                          icon: const Icon(
                            Icons.phone_android,
                            color: cyan,
                          ),
                          label: const Text(
                            'Continue with Phone Number',
                          ),
                          style: OutlinedButton.styleFrom(
                            disabledForegroundColor:
                                Colors.white70,
                            side: const BorderSide(color: cyan),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),

                      if (loading) ...[
                        const SizedBox(height: 20),
                        const CircularProgressIndicator(
                          color: cyan,
                        ),
                      ],

                      if (errorMessage.isNotEmpty) ...[
                        const SizedBox(height: 15),
                        Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.redAccent,
                          ),
                        ),
                      ],

                      const SizedBox(height: 22),

                      const Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            color: cyan,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Secure Login',
                            style: TextStyle(
                              color: Colors.white70,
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
        ),
      ),
    );
  }
}

// LOGIN FEATURE CARD

Widget _loginFeature(IconData icon, String label) {
  return Expanded(
    child: Container(
      height: 95,
      decoration: BoxDecoration(
        color: const Color(0xFF071B35),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF087EFF),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 30,
            color: const Color(0xFF08C9FF),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
            ),
          ),
        ],
      ),
    ),
  );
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
