import 'package:flutter/material.dart';
import 'package:qboardfrontend/settings_screen.dart';
import 'keyboard.dart';
import 'create_layout_screen.dart';
import 'connection_screen.dart';
import 'saved_layouts_screen.dart';
import 'dart:convert'; // for jsonEncode
import 'dart:io';      // for Socket
import 'package:uuid/uuid.dart'; // for generating UUIDs

class QboardHomeScreen extends StatefulWidget {
  const QboardHomeScreen({super.key});

  @override
  State<QboardHomeScreen> createState() => _QboardHomeScreenState();
}

class _QboardHomeScreenState extends State<QboardHomeScreen> {
  String typedText = "";
  String selectedLayout = "QWERTY";


  void addCharacter(String char) {
    setState(() {
      typedText += char;
    });
  }
  void openSavedLayouts() {
    Navigator.pop(context); // Close drawer first
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SavedLayoutsScreen(
          onSelect: (layoutName) {
            setState(() {
              selectedLayout = layoutName;
              // Optionally load different keysets based on layout
            });
          },
        ),
      ),
    );
  }


  void backspace() {
    setState(() {
      if (typedText.isNotEmpty) {
        typedText = typedText.substring(0, typedText.length - 1);
      }
    });
  }

  void navigateToCreateLayout() {
    Navigator.pop(context); // Close the drawer
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateLayoutScreen()),
    );
  }

  void navigateToConnection() {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ConnectionScreen()),
    );
  }
  void navigateToSettingsScreen() {
    Navigator.pop(context); // close drawer
    Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );// assumes you have a /settings route
  }


  void navigateToSavedLayouts() {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SavedLayoutsScreen(
          onSelect: (layout) {
            setState(() {
              selectedLayout = layout;
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        backgroundColor: Colors.grey[900],
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              child: Text('Qboard Menu', style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            _drawerItem("Profile", onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/profile");
            }),
            _drawerItem("Create Layout", onTap: navigateToCreateLayout),
            _drawerItem("Connection", onTap: navigateToConnection),
            _drawerItem("View Saved Layout", onTap: openSavedLayouts),
            _drawerItem("Settings", onTap: navigateToSettingsScreen),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("Qboard - $selectedLayout", style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: Colors.black,
      body: Column(
        children: [
          // Typing Preview
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[850],
              border: Border.all(color: Colors.grey[700]!),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              typedText.isEmpty ? "Your text will appear here..." : typedText,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),

          // Suggestions
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: ["Hello", "World", "Flutter"].map((word) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(word, style: const TextStyle(color: Colors.white)),
              );
            }).toList(),
          ),

          const SizedBox(height: 10),

          // Keyboard
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              "Current Layout: $selectedLayout",
              style: const TextStyle(color: Colors.white70),
            ),
          ),

          Expanded(
            child: Keyboard(
              onKeyPressed: addCharacter,
              onBackspace: backspace,
              layoutType: selectedLayout,
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(String label, {VoidCallback? onTap}) => ListTile(
    title: Text(label, style: const TextStyle(color: Colors.white)),
    onTap: onTap ?? () => Navigator.pop(context),
  );
}
