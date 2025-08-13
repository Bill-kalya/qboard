import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

class TcpSender {
  static Socket? _socket;
  static const String _defaultHost = '192.168.1.100';
  static const int _defaultPort = 7878;

  static String? _address;
  static int? _port;

  /// Connect and keep the socket open
  static Future<void> connect(String address) async {
    try {
      final parts = address.split(":");
      if (parts.length != 2) {
        debugPrint('Invalid address format. Use host:port');
        return;
      }
      _address = parts[0];
      _port = int.tryParse(parts[1]);
      if (_port == null) {
        debugPrint('Invalid port in address.');
        return;
      }
      _socket = await Socket.connect(
        _address,
        _port!,
        timeout: const Duration(seconds: 3),
      );
      debugPrint("✅ Connected to $_address:$_port");
    } catch (e) {
      debugPrint("❌ TCP Connect Error: $e");
    }
  }

  /// Send a keypress using persistent socket if connected, otherwise one-shot
  static Future<void> sendKeypress(String key) async {
    final message = jsonEncode({"key": key});

    if (_socket != null) {
      try {
        _socket!.write(message + "\n");
        debugPrint("🔁 Sent via persistent socket: $message");
      } catch (e) {
        debugPrint("⚠️ Error sending via persistent socket: $e");
      }
    } else {
      // fallback to one-time connection
      try {
        final socket = await Socket.connect(
          _defaultHost,
          _defaultPort,
          timeout: const Duration(seconds: 1),
        );
        socket.write(message + "\n");
        await socket.flush();
        await socket.close();
        debugPrint("🔁 Sent via one-time socket: $message");
      } catch (e) {
        debugPrint("❌ TCP error: $e");
      }
    }
  }

  static void disconnect() {
    if (_socket != null) {
      _socket!.destroy();
      _socket = null;
      debugPrint("🛑 Disconnected from TCP server");
    }
  }

  static bool isConnected() => _socket != null;
}
