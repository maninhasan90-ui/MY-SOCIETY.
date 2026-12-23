
import 'package:flutter/material.dart';

void main() {
  runApp(const MySocietyApp());
}

const blue = Color(0xFF3978D5);
const background = Color(0xFFF4F7FC);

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
      ),
      home: const WelcomePage(),
    );
  }
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.people_alt_rounded,
                  size: 90, color: blue),
              const SizedBox(height: 24),
              const Text('MY SOCIETY',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF20334F),
                  )),
              const SizedBox(height: 12),
              const Text('Welcome to a new beginning.',
                  style: TextStyle(color: Colors.blueGrey)),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const HomePage()),
                    );
                  },
                  child: const Text('Enter MY SOCIETY'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeTab(
        onChat: () => openTab(1),
        onVoice: () => openTab(2),
        onProfile: () => openTab(3),
      ),
      const ChatTab(),
      const SimpleTab(title: 'Voice Room', icon: Icons.mic_rounded),
      const SimpleTab(title: 'Profile', icon: Icons.person_rounded),
    ];

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('MY SOCIETY',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: openTab,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.chat_outlined), label: 'Chat'),
          NavigationDestination(
              icon: Icon(Icons.mic_none), label: 'Voice Room'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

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
        const Text('Welcome!',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Connect with your society.',
            style: TextStyle(color: Colors.blueGrey)),
        const SizedBox(height: 24),
        homeCard(Icons.chat, 'Private Chat',
            'Chat privately with your friends', onChat),
        homeCard(Icons.mic, 'Voice Room',
            'Join a voice room', onVoice),
        homeCard(Icons.person, 'My Profile',
            'View your profile', onProfile),
      ],
    );
  }

  Widget homeCard(
      IconData icon, String title, String subtitle, VoidCallback action) {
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
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}

class ChatTab extends StatefulWidget {
  const ChatTab({super.key});

  @override
  State<ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<ChatTab> {
  final searchController = TextEditingController();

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
    final query = searchController.text.toLowerCase();
    final filtered = contacts.where((contact) {
      return contact['name']!.toLowerCase().contains(query) ||
          contact['id']!.toLowerCase().contains(query);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search name or Society ID',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Private Conversations',
                style: TextStyle(
                    fontSize: 19, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('No users found'))
              : ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final contact = filtered[index];
                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 5),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFE5EEFC),
                          child: Icon(Icons.person, color: blue),
                        ),
                        title: Text(contact['name']!),
                        subtitle: Text('ID: ${contact['id']}'),
                        trailing:
                            const Icon(Icons.chevron_right, color: blue),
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
            style: TextStyle(fontSize: 11, color: Colors.blueGrey),
          ),
        ),
      ],
    );
  }
}

class ConversationPage extends StatefulWidget {
  final String name;
  final String societyId;

  const ConversationPage({
    super.key,
    required this.name,
    required this.societyId,
  });

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final messageController = TextEditingController();

  final List<Map<String, dynamic>> messages = [
    {'text': 'Welcome to MY SOCIETY!', 'mine': false},
    {'text': 'Hello!', 'mine': true},
  ];

  void sendMessage() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add({'text': text, 'mine': true});
      messageController.clear();
    });
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.name, style: const TextStyle(fontSize: 17)),
            Text(widget.societyId,
                style: const TextStyle(
                    fontSize: 11, color: Colors.blueGrey)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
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
                        horizontal: 15, vertical: 11),
                    decoration: BoxDecoration(
                      color: mine ? blue : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      message['text'] as String,
                      style: TextStyle(
                          color: mine ? Colors.white : Colors.black87),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    onSubmitted: (_) => sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Write a private message...',
                      filled: true,
                      fillColor: background,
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
                  icon: const Icon(Icons.send_rounded, color: blue),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SimpleTab extends StatelessWidget {
  final String title;
  final IconData icon;

  const SimpleTab({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 75, color: blue),
          const SizedBox(height: 16),
          Text(title,
              style: const TextStyle(
                  fontSize: 25, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Coming soon',
              style: TextStyle(color: Colors.blueGrey)),
        ],
      ),
    );
  }
}
