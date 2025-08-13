import 'package:flutter/material.dart';
import 'send_layout_bluetooth.dart';
import 'send_layout_tcp.dart';
import 'utils/tcp_scanner.dart'; // NEW FILE YOU MUST CREATE
import 'dart:io'; // for TCP
import 'package:uuid/uuid.dart'; // optional, if used later

class ConnectionScreen extends StatefulWidget {
  const ConnectionScreen({super.key});

  @override
  State<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends State<ConnectionScreen> {
  String selectedMethod = 'Bluetooth';
  bool isScanning = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Connection", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Choose connection type:",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 12),
            DropdownButton<String>(
              dropdownColor: Colors.grey[900],
              value: selectedMethod,
              items: const [
                DropdownMenuItem(
                  value: 'Bluetooth',
                  child: Text('Bluetooth', style: TextStyle(color: Colors.white)),
                ),
                DropdownMenuItem(
                  value: 'TCP',
                  child: Text('TCP (Auto Scan)', style: TextStyle(color: Colors.white)),
                ),
              ],
              onChanged: (value) => setState(() => selectedMethod = value!),
            ),
            const SizedBox(height: 30),
            if (selectedMethod == 'Bluetooth') ...[
              const Text(
                "Bluetooth will scan and connect to a nearby paired device.",
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.bluetooth),
                label: const Text("Continue with Bluetooth"),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SendLayoutBluetoothScreen()),
                  );
                },
              ),
            ] else ...[
              const Text(
                "Searching for local server on your WiFi...",
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              isScanning
                  ? const Center(
                child: CircularProgressIndicator(color: Colors.tealAccent),
              )
                  : ElevatedButton.icon(
                icon: const Icon(Icons.network_wifi),
                label: const Text("Scan & Connect via TCP"),
                onPressed: () async {
                  setState(() => isScanning = true);

                  final ip = await TcpScanner.findServerOnLocalNetwork(port: 7878);

                  setState(() => isScanning = false);

                  if (ip != null) {
                    final address = '$ip:7878';
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SendLayoutTCP(address: address),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("❌ No server found on local network")),
                    );
                  }
                },
              ),
            ]
          ],
        ),
      ),
    );
  }
}
