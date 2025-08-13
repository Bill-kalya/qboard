import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:http/http.dart' as http;
import 'dart:io';      // for Socket
import 'package:uuid/uuid.dart'; // for generating UUIDs

class CreateLayoutScreen extends StatefulWidget {
  const CreateLayoutScreen({super.key});

  @override
  State<CreateLayoutScreen> createState() => _CreateLayoutScreenState();
}

class _CreateLayoutScreenState extends State<CreateLayoutScreen> {
  final TextEditingController profileController = TextEditingController();
  final List<MapEntry<String, String>> keyMappings = [];
  String selectedTheme = 'light';

  void addKey() {
    setState(() {
      keyMappings.add(const MapEntry('', ''));
    });
  }

  void saveLayout() async {
    final Map<String, String> keys = {
      for (var entry in keyMappings)
        if (entry.key.isNotEmpty) entry.key: entry.value
    };

    final layout = {
      "id": const Uuid().v4(),
      "profile_name": profileController.text,
      "keys": keys,
      "theme": selectedTheme,
      "user_id": "user-qboard",
    };

    final response = await http.post(
      Uri.parse("http://127.0.0.1:8080/layouts"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(layout),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response.statusCode == 201 ? "✅ Saved!" : "❌ Failed")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Layout")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: profileController,
              decoration: const InputDecoration(labelText: "Profile Name"),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: keyMappings.length,
                itemBuilder: (context, index) {
                  return Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(hintText: "Key"),
                          onChanged: (val) {
                            keyMappings[index] = MapEntry(val, keyMappings[index].value);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(hintText: "Value"),
                          onChanged: (val) {
                            keyMappings[index] = MapEntry(keyMappings[index].key, val);
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => setState(() => keyMappings.removeAt(index)),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text("Theme: "),
                DropdownButton<String>(
                  value: selectedTheme,
                  items: ['light', 'dark']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) => setState(() => selectedTheme = val!),
                ),
                const Spacer(),
                ElevatedButton(onPressed: addKey, child: const Text("Add Key")),
                const SizedBox(width: 10),
                ElevatedButton(onPressed: saveLayout, child: const Text("Save Layout")),
              ],
            )
          ],
        ),
      ),
    );
  }
}
