// lib/saved_layouts_screen.dart

import 'package:flutter/material.dart';
import 'dart:convert'; // for jsonEncode
import 'dart:io';      // for Socket
import 'package:uuid/uuid.dart'; // for generating UUIDs

class SavedLayoutsScreen extends StatelessWidget {
  final Function(String layout) onSelect;

  const SavedLayoutsScreen({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final defaultLayouts = ["QWERTY", "AZERTY", "DVORAK"];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Saved Layouts"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.black,
      body: ListView.builder(
        itemCount: defaultLayouts.length,
        itemBuilder: (context, index) {
          final layout = defaultLayouts[index];
          return Card(
            color: Colors.grey[850],
            child: ListTile(
              title: Text(
                layout,
                style: const TextStyle(color: Colors.white),
              ),
              trailing: const Icon(Icons.keyboard, color: Colors.white),
              onTap: () {
                onSelect(layout);
                Navigator.pop(context);
              },
            ),
          );
        },
      ),
    );
  }
}
