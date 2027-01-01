import 'package:flutter/material.dart';

class SocietyTab extends StatelessWidget {
  const SocietyTab({super.key});

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF08A9FF);
    final items = [
      ('Stories', 'Share moments with your society', Icons.auto_stories_rounded),
      ('Community', 'Discover and connect with members', Icons.groups_rounded),
      ('Updates', 'See what is happening around you', Icons.dynamic_feed_rounded),
      ('Events', 'Join upcoming society activities', Icons.event_rounded),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
      children: [
        const Text('MY SOCIETY',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 6),
        const Text('Your space. Your people. Your community.',
          style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [Color(0xFF0879D1), Color(0xFF5838C8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.public_rounded, color: Colors.white, size: 36),
              SizedBox(height: 12),
              Text('Welcome to MY SOCIETY',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 5),
              Text('A place to share, connect and belong.',
                style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        ...items.map((item) => Card(
          color: const Color(0xFF0B1B30),
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            leading: CircleAvatar(
              backgroundColor: blue.withValues(alpha: 0.18),
              child: Icon(item.$3, color: blue),
            ),
            title: Text(item.$1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text(item.$2, style: const TextStyle(color: Colors.white70)),
            trailing: const Icon(Icons.chevron_right, color: Colors.white70),
          ),
        )),
      ],
    );
  }
}
