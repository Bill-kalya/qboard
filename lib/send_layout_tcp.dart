import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:uuid/uuid.dart';

class SendLayoutTCP extends StatefulWidget {
  final String address; // "auto" = scan, otherwise use IP:PORT

  const SendLayoutTCP({super.key, required this.address});

  @override
  State<SendLayoutTCP> createState() => _SendLayoutTCPState();
}

class _SendLayoutTCPState extends State<SendLayoutTCP> {
  String statusMessage = "Preparing to send layout...";

  @override
  void initState() {
    super.initState();
    sendLayout();
  }

  // Scan for available TCP server in local network
  Future<String?> findServerOnLocalNetwork(int port) async {
    for (int i = 1; i <= 254; i++) {
      final ip = '192.168.1.$i';
      try {
        final socket = await Socket.connect(ip, port, timeout: const Duration(milliseconds: 300));
        socket.destroy();
        debugPrint('✅ Server found at $ip');
        return ip;
      } catch (_) {
        // skip
      }
    }
    return null;
  }

  Future<void> sendLayout() async {
    setState(() => statusMessage = "🔍 Connecting...");

    String? ip;
    int port = 7878;

    if (widget.address.toLowerCase() == 'auto') {
      setState(() => statusMessage = "🔍 Scanning for backend...");
      ip = await findServerOnLocalNetwork(port);

      if (ip == null) {
        setState(() => statusMessage = "❌ No backend found on 192.168.1.x");
        return;
      }
    } else {
      final parts = widget.address.split(":");
      if (parts.length != 2) {
        setState(() => statusMessage = "❌ Invalid address format");
        return;
      }
      ip = parts[0];
      port = int.tryParse(parts[1]) ?? 7878;
    }

    final layoutData = {
      "type": "layout",
      "id": const Uuid().v4(),
      "profile_name": "Mobile Layout",
      "keys": {"A": "Flutter", "B": "TCP"},
      "theme": "light",
      "user_id": "user-qboard"
    };

    try {
      final socket = await Socket.connect(ip, port, timeout: const Duration(seconds: 2));
      final jsonData = jsonEncode(layoutData);

      socket.write(jsonData);
      await socket.flush();
      await socket.close();

      debugPrint('✅ Layout sent to $ip:$port');
      setState(() => statusMessage = "✅ Layout sent to $ip:$port");
    } catch (e) {
      debugPrint('❌ TCP send error: $e');
      setState(() => statusMessage = "❌ Send failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Send Layout via TCP"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Text(
          statusMessage,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
