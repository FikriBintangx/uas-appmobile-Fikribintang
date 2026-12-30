import 'package:flutter/material.dart';

/// The composer is a real foreground layer. Message viewport can scroll behind
/// glass; measured bottom padding keeps the newest message fully reachable.
/// Only changes in keyboard/safe-area/composer height update the list inset.
class ChatGlassOverlay extends StatefulWidget {
  const ChatGlassOverlay({
    super.key,
    required this.messages,
    required this.composer,
  });
  final Widget Function(double bottomInset) messages;
  final Widget composer;

  @override
  State<ChatGlassOverlay> createState() => _ChatGlassOverlayState();
}

class _ChatGlassOverlayState extends State<ChatGlassOverlay> {
  final _composerKey = GlobalKey();
  double _height = 0;
  bool _measurementScheduled = false;

  void _measure() {
    if (_measurementScheduled) return;
    _measurementScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measurementScheduled = false;
      if (!mounted) return;
      final height = _composerKey.currentContext?.size?.height ?? 0;
      if ((height - _height).abs() > 0.5) setState(() => _height = height);
    });
  }

  @override
  Widget build(BuildContext context) {
    _measure();
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        RepaintBoundary(child: widget.messages(_height)),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: NotificationListener<SizeChangedLayoutNotification>(
            onNotification: (_) {
              _measure();
              return false;
            },
            child: SizeChangedLayoutNotifier(
              key: _composerKey,
              child: widget.composer,
            ),
          ),
        ),
      ],
    );
  }
}
