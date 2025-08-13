import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:uuid/uuid.dart';

class SendLayoutBluetoothScreen extends StatefulWidget {
  const SendLayoutBluetoothScreen({super.key});

  @override
  State<SendLayoutBluetoothScreen> createState() => _SendLayoutBluetoothScreenState();
}

class _SendLayoutBluetoothScreenState extends State<SendLayoutBluetoothScreen> {
  final List<BluetoothDevice> foundDevices = [];
  BluetoothDevice? connectedDevice;
  BluetoothCharacteristic? targetCharacteristic;
  bool isScanning = false;
  StreamSubscription<List<ScanResult>>? scanSubscription;

  // Shared layout payload generator
  Map<String, dynamic> generateLayoutData() {
    return {
      "type": "layout",
      "id": const Uuid().v4(),
      "profile_name": "Mobile Layout",
      "keys": {"A": "Flutter", "B": "Mobile"},
      "theme": "light",
      "user_id": "user-qboard"
    };
  }

  @override
  void initState() {
    super.initState();
    startScan();
  }

  Future<void> startScan() async {
    if (!mounted) return;
    setState(() {
      isScanning = true;
      foundDevices.clear();
    });

    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));

    scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      for (ScanResult r in results) {
        if (!foundDevices.any((d) => d.remoteId == r.device.remoteId)) {
          if (!mounted) return;
          setState(() {
            foundDevices.add(r.device);
          });
        }
      }
    });

    await Future.delayed(const Duration(seconds: 5));

    await FlutterBluePlus.stopScan();
    if (!mounted) return;
    setState(() => isScanning = false);
  }

  Future<void> connectAndSend(BluetoothDevice device) async {
    final layoutData = generateLayoutData();

    try {
      await FlutterBluePlus.stopScan();
      await device.connect(autoConnect: false).catchError((_) {});

      final services = await device.discoverServices();
      for (BluetoothService service in services) {
        for (BluetoothCharacteristic c in service.characteristics) {
          if (c.properties.write) {
            if (!mounted) return;
            setState(() {
              connectedDevice = device;
              targetCharacteristic = c;
            });

            await c.write(
              utf8.encode(jsonEncode(layoutData)),
              withoutResponse: true,
            );

            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("✅ Layout sent via Bluetooth")),
            );

            await device.disconnect();
            if (!mounted) return;
            setState(() {
              connectedDevice = null;
              targetCharacteristic = null;
            });

            return;
          }
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ No writable characteristic found")),
      );

      await device.disconnect();
      if (!mounted) return;
      setState(() {
        connectedDevice = null;
        targetCharacteristic = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ Bluetooth Error: $e")),
      );
    }
  }

  Future<void> sendLayoutViaTcp() async {
    final layoutData = generateLayoutData();

    try {
      const host = '127.0.0.1';
      const port = 7878;

      final socket = await Socket.connect(host, port);
      print('📡 Connected to $host:$port');

      final jsonData = jsonEncode(layoutData);
      socket.write(jsonData);
      await socket.flush();
      await socket.close();

      print('✅ Layout sent via TCP!');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Layout sent via TCP")),
      );
    } catch (e) {
      print('❌ TCP send error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ TCP Error: $e")),
      );
    }
  }

  @override
  void dispose() {
    scanSubscription?.cancel();
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Send Layout", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.send_to_mobile),
            tooltip: "Send via TCP",
            onPressed: sendLayoutViaTcp,
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.bluetooth),
              label: Text(isScanning ? "Scanning..." : "🔍 Scan for Devices"),
              onPressed: isScanning ? null : startScan,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: foundDevices.isEmpty
                ? const Center(
              child: Text("No devices found", style: TextStyle(color: Colors.white54)),
            )
                : ListView.builder(
              itemCount: foundDevices.length,
              itemBuilder: (context, index) {
                final device = foundDevices[index];
                return ListTile(
                  title: Text(
                    device.platformName.isNotEmpty ? device.platformName : "Unknown",
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    device.remoteId.str,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  trailing: ElevatedButton(
                    onPressed: () => connectAndSend(device),
                    child: const Text("Send"),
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
