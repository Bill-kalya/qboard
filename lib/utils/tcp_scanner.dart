import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:network_info_plus/network_info_plus.dart';

class TcpScanner {
  static Future<String?> findServerOnLocalNetwork({int port = 7878}) async {
    final info = NetworkInfo();
    final wifiIP = await info.getWifiIP(); // e.g. 192.168.1.193

    if (wifiIP == null) {
      debugPrint("❌ Unable to get local IP");
      return null;
    }

    final subnet = wifiIP.split('.').sublist(0, 3).join('.'); // e.g. 192.168.1

    for (int i = 1; i < 255; i++) {
      final ip = '$subnet.$i';

      try {
        final socket = await Socket.connect(ip, port, timeout: const Duration(milliseconds: 400));
        debugPrint('✅ Server found at $ip:$port');
        socket.destroy();
        return ip; // Return the first successful IP
      } catch (_) {
        // Ignore failed attempts
      }
    }

    debugPrint('❌ No server found in $subnet.0/24');
    return null;
  }
}
