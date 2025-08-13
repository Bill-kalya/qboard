// lib/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool isDarkTheme = true;
  Color selectedColor = Colors.blue;

  final List<Color> colors = [
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.orange,
    Colors.purple,
  ];

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isDarkTheme = prefs.getBool('darkTheme') ?? true;
      final index = prefs.getInt('keyboardColor') ?? 0;
      selectedColor = colors[index];
    });
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkTheme', isDarkTheme);
    await prefs.setInt('keyboardColor', colors.indexOf(selectedColor));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isDarkTheme ? Colors.black : Colors.white,
      appBar: AppBar(
        backgroundColor: isDarkTheme ? Colors.grey[900] : Colors.grey[200],
        title: Text(
          "Settings",
          style: TextStyle(color: isDarkTheme ? Colors.white : Colors.black),
        ),
        iconTheme:
        IconThemeData(color: isDarkTheme ? Colors.white : Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Theme",
                style: TextStyle(
                    fontSize: 20,
                    color: isDarkTheme ? Colors.white : Colors.black)),
            SwitchListTile(
              title: Text(
                "Dark Theme",
                style:
                TextStyle(color: isDarkTheme ? Colors.white : Colors.black),
              ),
              value: isDarkTheme,
              onChanged: (val) {
                setState(() {
                  isDarkTheme = val;
                });
                _savePreferences();
              },
            ),
            const SizedBox(height: 24),
            Text("Keyboard Color",
                style: TextStyle(
                    fontSize: 20,
                    color: isDarkTheme ? Colors.white : Colors.black)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              children: colors.map((color) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedColor = color;
                    });
                    _savePreferences();
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: selectedColor == color
                          ? Border.all(
                          color: isDarkTheme
                              ? Colors.white
                              : Colors.black,
                          width: 3)
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
