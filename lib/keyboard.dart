import 'package:flutter/material.dart';
import 'utils/tcp_sender.dart';

class Keyboard extends StatefulWidget {
  final void Function(String) onKeyPressed;
  final VoidCallback onBackspace;
  final String layoutType;
  final String? tcpAddress;

  const Keyboard({
    super.key,
    required this.onKeyPressed,
    required this.onBackspace,
    required this.layoutType,
    this.tcpAddress,
  });

  @override
  State<Keyboard> createState() => _KeyboardState();
}

class _KeyboardState extends State<Keyboard> {
  bool isCaps = false;
  String connectionStatus = "Not Connected";
  bool isTcpEnabled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Defensive: Ensure QWERTY layout always exists
    assert(
      layouts.containsKey("QWERTY"),
      "QWERTY layout must always be present in layouts map.",
    );
  }

  @override
  void initState() {
    super.initState();
    if (widget.tcpAddress != null && widget.tcpAddress!.isNotEmpty) {
      isTcpEnabled = true;
      _initializeTcpConnection();
    }
  }

  @override
  void dispose() {
    if (isTcpEnabled) {
      try {
        TcpSender.disconnect();
      } catch (e) {
        debugPrint('Error during TCP disconnect: $e');
      }
    }
    super.dispose();
  }

  Future<void> _initializeTcpConnection() async {
    if (!isTcpEnabled) return;

    setState(() => connectionStatus = "Connecting...");
    try {
      await TcpSender.connect(widget.tcpAddress!);
      if (mounted) {
        setState(() => connectionStatus = "🟢 Connected");
      }
    } catch (e) {
      if (mounted) {
        setState(() => connectionStatus = "🔴 Connection Failed");
      }
      debugPrint('TCP connection error: $e');
    }
  }

  Map<String, List<List<String>>> layouts = {
    "QWERTY": [
      ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"],
      ["A", "S", "D", "F", "G", "H", "J", "K", "L"],
      ["Z", "X", "C", "V", "B", "N", "M"],
    ],
    "AZERTY": [
      ["A", "Z", "E", "R", "T", "Y", "U", "I", "O", "P"],
      ["Q", "S", "D", "F", "G", "H", "J", "K", "L", "M"],
      ["W", "X", "C", "V", "B", "N"],
    ],
    "DVORAK": [
      ["'", ",", ".", "P", "Y", "F", "G", "C", "R", "L"],
      ["A", "O", "E", "U", "I", "D", "H", "T", "N", "S"],
      [";", "Q", "J", "K", "X", "B", "M", "W", "V", "Z"],
    ],
  };

  void toggleCaps() {
    setState(() => isCaps = !isCaps);
  }

  void _handleKeyPress(String key) {
    widget.onKeyPressed(key);
    if (isTcpEnabled && TcpSender.isConnected()) {
      TcpSender.sendKeypress(key);
    }
  }

  @override
  Widget build(BuildContext context) {
    final upperLayoutType = widget.layoutType.toUpperCase();
    List<List<String>> layout;
    if (layouts.containsKey(upperLayoutType)) {
      layout = layouts[upperLayoutType]!;
    } else {
      debugPrint(
        'Warning: Unknown layoutType "${widget.layoutType}". Falling back to QWERTY.',
      );
      layout = layouts["QWERTY"]!;
    }

    return Container(
      color: Colors.grey[200],
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (isTcpEnabled)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    connectionStatus,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  if (connectionStatus.contains("🔴"))
                    IconButton(
                      icon: const Icon(Icons.refresh, size: 20),
                      onPressed: _initializeTcpConnection,
                      tooltip: 'Reconnect',
                    ),
                ],
              ),
            ),

          for (var row in layout)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: row
                  .map((key) => _buildKey(isCaps ? key : key.toLowerCase()))
                  .toList(),
            ),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildFunctionKey("Caps", toggleCaps),
              _buildFunctionKey(".", () => _handleKeyPress(".")),
              _buildFunctionKey("Back", () {
                widget.onBackspace();
                if (isTcpEnabled && TcpSender.isConnected()) {
                  TcpSender.sendKeypress("Backspace");
                }
              }),
            ],
          ),

          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => _handleKeyPress(" "),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 50),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text("Space", style: TextStyle(fontSize: 18)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKey(String label) {
    return GestureDetector(
      onTap: () => _handleKeyPress(label),
      child: Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 2,
              offset: Offset(1, 1),
            ),
          ],
        ),
        child: Text(label, style: const TextStyle(fontSize: 16)),
      ),
    );
  }

  Widget _buildFunctionKey(String label, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(label, style: const TextStyle(fontSize: 14)),
      ),
    );
  }
}
