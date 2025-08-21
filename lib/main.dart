import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

const methodChannel = MethodChannel('volume_channel');

void main() {
  runApp(const VolumeApp());
}

class VolumeApp extends StatelessWidget {
  const VolumeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _startBubble() async {
    final perm = await FlutterOverlayWindow.isPermissionGranted();
    if (perm != true) {
      await FlutterOverlayWindow.requestPermission();
    }
    await FlutterOverlayWindow.showOverlay(
      height: 80,
      width: 80,
      enableDrag: true,
      overlayTitle: "Volume Bubble",
      overlayContent: "Tap to expand",
    );
  }

  Future<void> _stopBubble() async {
    await FlutterOverlayWindow.closeOverlay();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Volume Bubble")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
                onPressed: _startBubble, child: const Text("Start Bubble")),
            const SizedBox(height: 20),
            ElevatedButton(
                onPressed: _stopBubble, child: const Text("Stop Bubble")),
          ],
        ),
      ),
    );
  }
}

@pragma('vm:entry-point')
void overlayMain() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: BubbleWidget(),
  ));
}

class BubbleWidget extends StatefulWidget {
  const BubbleWidget({super.key});

  @override
  State<BubbleWidget> createState() => _BubbleWidgetState();
}

class _BubbleWidgetState extends State<BubbleWidget> {
  bool expanded = false;

  Future<void> _volumeUp() async =>
      await methodChannel.invokeMethod("volumeUp");
  Future<void> _volumeDown() async =>
      await methodChannel.invokeMethod("volumeDown");

  @override
  Widget build(BuildContext context) {
    return Center(
      child: expanded
          ? Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.75),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
                onPressed: _volumeDown,
                icon: const Icon(Icons.remove, color: Colors.white)),
            IconButton(
                onPressed: _volumeUp,
                icon: const Icon(Icons.add, color: Colors.white)),
            IconButton(
                onPressed: () => setState(() => expanded = false),
                icon: const Icon(Icons.close, color: Colors.white)),
          ],
        ),
      )
          : GestureDetector(
        onTap: () => setState(() => expanded = true),
        child: Opacity(
          opacity: 0.5,
          child: Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
                color: Colors.black, shape: BoxShape.circle),
            child: const Icon(Icons.volume_up, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
