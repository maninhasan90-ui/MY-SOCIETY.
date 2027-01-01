
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

const String voiceApi =
    'https://my-society-token.ibrahimjanury2000.workers.dev';

class VoiceRoomTab extends StatefulWidget {
  const VoiceRoomTab({super.key});

  @override
  State<VoiceRoomTab> createState() => _VoiceRoomTabState();
}

class _VoiceRoomTabState extends State<VoiceRoomTab> {
  final TextEditingController _roomController =
      TextEditingController();
  final TextEditingController _nameController =
      TextEditingController();

  RtcEngine? _engine;
  Timer? _heartbeatTimer;
  Timer? _refreshTimer;

  String? _roomId;
  String _role = '';
  String _myName = 'Member';

  bool _loading = false;
  bool _connected = false;
  bool _muted = false;
  bool _engineReady = false;

  Map<String, dynamic> _roomState = {};

  String get _uid =>
      FirebaseAuth.instance.currentUser?.uid ?? '';

  bool get _canSpeak =>
      _role == 'owner' || _role == 'speaker';

  List<dynamic> get _speakers =>
      _roomState['speakers'] as List<dynamic>? ?? [];

  int get _listeners =>
      (_roomState['listeners'] as num?)?.toInt() ?? 0;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;

    _myName = user?.displayName ??
        user?.phoneNumber ??
        'Member';

    _nameController.text = _myName;
  }

  @override
  void dispose() {
    _heartbeatTimer?.cancel();
    _refreshTimer?.cancel();

    _roomController.dispose();
    _nameController.dispose();

    _disposeAgora();

    super.dispose();
  }

  Future<Map<String, dynamic>> _request(
    String path,
    Map<String, dynamic> body,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final idToken = await user.getIdToken();

    if (idToken == null) {
      throw Exception('Unable to get login token.');
    }

    final client = HttpClient();

    try {
      final request = await client.postUrl(
        Uri.parse('$voiceApi$path'),
      );

      request.headers.set(
        HttpHeaders.authorizationHeader,
        'Bearer $idToken',
      );

      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));

      final response = await request.close();

      final responseText = await response
          .transform(utf8.decoder)
          .join();

      Map<String, dynamic> data = {};

      if (responseText.isNotEmpty) {
        final decoded = jsonDecode(responseText);

        if (decoded is Map<String, dynamic>) {
          data = decoded;
        }
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          data['error']?.toString() ??
              'Server error: ${response.statusCode}',
        );
      }

      return data;
    } finally {
      client.close(force: true);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _createRoom() async {
    if (_loading) return;

    setState(() {
      _loading = true;
    });

    try {
      final roomId =
          'MS${DateTime.now().millisecondsSinceEpoch}';

      final data = await _request(
        '/room/$roomId/create',
        {'name': _myName},
      );

      _roomController.text = roomId;

      await _enterRoom(
        roomId,
        initialState: data,
      );
    } catch (e) {
      _showMessage(e.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _joinRoom() async {
    if (_loading) return;

    final roomId = _roomController.text.trim();

    if (!RegExp(r'^[A-Za-z0-9_-]{3,48}$')
        .hasMatch(roomId)) {
      _showMessage('Enter a valid Room ID.');
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      await _enterRoom(roomId);
    } catch (e) {
      _showMessage(e.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _enterRoom(
    String roomId, {
    Map<String, dynamic>? initialState,
  }) async {
    final data = initialState ??
        await _request(
          '/room/$roomId',
          {
            'action': 'join',
            'name': _myName,
          },
        );

    if (!mounted) return;

    setState(() {
      _roomId = roomId;
      _roomState = data;
      _role = _findMyRole(data);
      _connected = true;
      _muted = false;
    });

    await _startHeartbeat();
    await _startPolling();

    if (_canSpeak) {
      await _connectAgora();
    }
  }

  String _findMyRole(Map<String, dynamic> data) {
    final members =
        data['members'] as List<dynamic>? ?? [];

    for (final member in members) {
      if (member is Map && member['uid'] == _uid) {
        return member['role']?.toString() ?? 'listener';
      }
    }

    return 'listener';
  }

  Future<void> _refreshState() async {
    final roomId = _roomId;

    if (roomId == null || !_connected) return;

    try {
      final data = await _request(
        '/room/$roomId',
        {'action': 'state'},
      );

      if (!mounted) return;

      final oldRole = _role;
      final newRole = _findMyRole(data);

      setState(() {
        _roomState = data;
        _role = newRole;
      });

      if (oldRole != newRole) {
        if (newRole == 'owner' ||
            newRole == 'speaker') {
          await _connectAgora();
        } else {
          await _leaveAgora();
        }
      }
    } catch (_) {
      // Temporary network errors are retried.
    }
  }

  Future<void> _startHeartbeat() async {
    _heartbeatTimer?.cancel();

    _heartbeatTimer = Timer.periodic(
      const Duration(seconds: 20),
      (_) async {
        final roomId = _roomId;

        if (roomId == null || !_connected) return;

        try {
          await _request(
            '/room/$roomId',
            {'action': 'heartbeat'},
          );
        } catch (_) {}
      },
    );
  }

  Future<void> _startPolling() async {
    _refreshTimer?.cancel();

    _refreshTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _refreshState(),
    );
  }

  Future<void> _claimSeat() async {
    final roomId = _roomId;

    if (roomId == null || _loading) return;

    setState(() => _loading = true);

    try {
      await Permission.microphone.request();

      if (!await Permission.microphone.isGranted) {
        throw Exception(
          'Microphone permission is required.',
        );
      }

      await _request(
        '/room/$roomId',
        {'action': 'claim'},
      );

      await _refreshState();

      _showMessage('Speaker seat requested.');
    } catch (e) {
      _showMessage(e.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _releaseSeat() async {
    final roomId = _roomId;

    if (roomId == null || _loading) return;

    setState(() => _loading = true);

    try {
      await _request(
        '/room/$roomId',
        {'action': 'release'},
      );

      await _refreshState();
    } catch (e) {
      _showMessage(e.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _connectAgora() async {
    final roomId = _roomId;

    if (roomId == null || !_canSpeak) return;

    try {
      final permission =
          await Permission.microphone.request();

      if (!permission.isGranted) {
        throw Exception(
          'Microphone permission denied.',
        );
      }

      final tokenData = await _request(
        '/room/$roomId/token',
        {},
      );

      final appId =
          tokenData['appId']?.toString() ?? '';

      final token =
          tokenData['token']?.toString() ?? '';

      final channelName =
          tokenData['channelName']?.toString() ??
              roomId;

      if (appId.isEmpty || token.isEmpty) {
        throw Exception('Agora token is missing.');
      }

      await _disposeAgora();

      final engine = createAgoraRtcEngine();
      _engine = engine;

      await engine.initialize(
        RtcEngineContext(appId: appId),
      );

      await engine.enableAudio();

      await engine.setChannelProfile(
        ChannelProfileType.channelProfileCommunication,
      );

      await engine.setClientRole(
        role: ClientRoleType.clientRoleBroadcaster,
      );

      await engine.joinChannelWithUserAccount(
        token: token,
        channelId: channelName,
        userAccount: _uid,
        options: ChannelMediaOptions(
          clientRoleType:
              ClientRoleType.clientRoleBroadcaster,
          publishMicrophoneTrack: true,
          publishCameraTrack: false,
          autoSubscribeAudio: true,
          autoSubscribeVideo: false,
        ),
      );

      if (!mounted) return;

      setState(() {
        _engineReady = true;
        _muted = false;
      });
    } catch (e) {
      _showMessage('Audio connection failed: $e');
    }
  }

  Future<void> _toggleMute() async {
    if (!_engineReady || _engine == null) return;

    try {
      final nextMuted = !_muted;

      await _engine!.muteLocalAudioStream(nextMuted);

      if (mounted) {
        setState(() => _muted = nextMuted);
      }
    } catch (e) {
      _showMessage('Microphone error: $e');
    }
  }

  Future<void> _leaveAgora() async {
    final engine = _engine;

    if (engine == null) return;

    try {
      await engine.leaveChannel();
    } catch (_) {}

    try {
      await engine.release();
    } catch (_) {}

    _engine = null;

    if (mounted) {
      setState(() {
        _engineReady = false;
        _muted = false;
      });
    }
  }

  Future<void> _disposeAgora() async {
    await _leaveAgora();
  }

  Future<void> _leaveRoom() async {
    final roomId = _roomId;

    if (roomId == null) return;

    _heartbeatTimer?.cancel();
    _refreshTimer?.cancel();

    await _leaveAgora();

    try {
      await _request(
        '/room/$roomId',
        {'action': 'leave'},
      );
    } catch (_) {}

    if (!mounted) return;

    setState(() {
      _roomId = null;
      _role = '';
      _roomState = {};
      _connected = false;
      _engineReady = false;
      _muted = false;
    });
  }

  Widget _seat({
    required String name,
    required String subtitle,
    required IconData icon,
    bool owner = false,
    bool occupied = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: owner ? 31 : 25,
          backgroundColor: occupied
              ? const Color(0xFF3978D5)
              : const Color(0xFFE7EEF9),
          child: Icon(
            icon,
            color: occupied
                ? Colors.white
                : const Color(0xFF3978D5),
            size: owner ? 30 : 25,
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          width: 90,
          child: Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _speakerGrid() {
    final seats = List<dynamic>.from(_speakers);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 10,
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 18,
        crossAxisSpacing: 8,
        childAspectRatio: 1.15,
      ),
      itemBuilder: (context, index) {
        if (index < seats.length) {
          final speaker = seats[index] as Map;
          final isMe = speaker['uid'] == _uid;

          return _seat(
            name: isMe
                ? '${speaker['name'] ?? 'Member'} (You)'
                : speaker['name']?.toString() ?? 'Member',
            subtitle: 'Speaker ${index + 1}',
            icon: Icons.mic,
            occupied: true,
          );
        }

        return _seat(
          name: 'Seat ${index + 1}',
          subtitle: 'Available',
          icon: Icons.mic_none,
        );
      },
    );
  }

  Widget _roomScreen() {
    final owner = _roomState['owner'] as Map?;
    final ownerName =
        owner?['name']?.toString() ?? 'Room Owner';

    return Column(
      children: [
        const SizedBox(height: 18),
        Text(
          'Room ID: $_roomId',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () {
            _roomController.text = _roomId ?? '';
            _showMessage('Room ID is shown above.');
          },
          icon: const Icon(Icons.share),
          label: const Text('Room ID'),
        ),
        const SizedBox(height: 16),
        _seat(
          name: ownerName,
          subtitle: 'OWNER',
          icon: Icons.workspace_premium,
          owner: true,
          occupied: true,
        ),
        const SizedBox(height: 24),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Speaker Seats (10)',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _speakerGrid(),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.headphones,
              color: Color(0xFF3978D5),
            ),
            const SizedBox(width: 8),
            Text('Listeners: $_listeners'),
          ],
        ),
        const SizedBox(height: 20),
        if (_canSpeak) ...[
          ElevatedButton.icon(
            onPressed: _engineReady ? _toggleMute : null,
            icon: Icon(
              _muted ? Icons.mic_off : Icons.mic,
            ),
            label: Text(
              _muted
                  ? 'Unmute Microphone'
                  : 'Mute Microphone',
            ),
          ),
          if (_role == 'speaker')
            TextButton(
              onPressed: _releaseSeat,
              child: const Text('Leave Speaker Seat'),
            ),
        ] else
          ElevatedButton.icon(
            onPressed: _loading ? null : _claimSeat,
            icon: const Icon(Icons.mic),
            label: const Text('Take a Speaker Seat'),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _leaveRoom,
          icon: const Icon(Icons.exit_to_app),
          label: const Text('Leave Room'),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _homeScreen() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 25),
        const Icon(
          Icons.graphic_eq,
          size: 75,
          color: Color(0xFF3978D5),
        ),
        const SizedBox(height: 12),
        const Text(
          'MY SOCIETY Voice Room',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 25),
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Your name',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person),
          ),
          onChanged: (value) {
            _myName = value.trim().isEmpty
                ? 'Member'
                : value.trim();
          },
        ),
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: _loading ? null : _createRoom,
          icon: const Icon(Icons.add_circle),
          label: const Text('Create New Room'),
        ),
        const SizedBox(height: 25),
        const Center(
          child: Text(
            'OR JOIN A ROOM',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
        ),
        const SizedBox(height: 15),
        TextField(
          controller: _roomController,
          decoration: const InputDecoration(
            labelText: 'Enter Room ID',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.meeting_room),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _loading ? null : _joinRoom,
          icon: const Icon(Icons.login),
          label: const Text('Join Room'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF030D1A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF20B5FF),
          surface: Color(0xFF0B1B30),
        ),
        textTheme: Theme.of(context).textTheme.apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
      ),
      child: Scaffold(
      backgroundColor: const Color(0xFF030D1A),
      appBar: AppBar(
        title: const Text('Voice Room'),
        backgroundColor: const Color(0xFF061222),
        foregroundColor: Colors.white,
        actions: [
          if (_connected)
            IconButton(
              onPressed: _refreshState,
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh room',
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: _loading && !_connected
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(),
                  ),
                )
              : _connected
                  ? _roomScreen()
                  : _homeScreen(),
        ),
      ),
      ),
    );
  }
}
