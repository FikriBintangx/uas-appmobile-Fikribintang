import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:login_firebase/theme/app_theme.dart';

/// Same native-style GlassTabBar.bottom used by AlergiQ's DotNavBar.
/// Its lens tracks the finger and stretches while held/dragged. A dashboard
/// shortcut must only open a route after the finger is released; otherwise
/// the package's touch-down callback would interrupt the drag.
class DashboardGlassDock extends StatefulWidget {
  const DashboardGlassDock({
    super.key,
    required this.onChat,
    required this.onTracker,
    required this.onInbox,
    this.selectedIndex = 1,
    this.unreadChats = 0,
    this.unreadInbox = 0,
    this.quality,
  });

  final Future<void> Function() onChat;
  final Future<void> Function() onTracker;
  final Future<void> Function() onInbox;
  final int selectedIndex;
  final int unreadChats;
  final int unreadInbox;
  final GlassQuality? quality;

  static const barHeight = 54.0;
  static const scrollClearance = barHeight + 42;

  @override
  State<DashboardGlassDock> createState() => _DashboardGlassDockState();
}

class _DashboardGlassDockState extends State<DashboardGlassDock> {
  late int _selected = widget.selectedIndex;

  @override
  void didUpdateWidget(covariant DashboardGlassDock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex && _pointer == null) {
      _selected = widget.selectedIndex;
    }
  }

  int? _pointer;
  int? _pending;
  bool _navigating = false;

  void _onSelected(int index) {
    if (!mounted || _navigating) return;
    if (_selected != index) {
      setState(() => _selected = index);
      HapticFeedback.selectionClick();
    }
    if (_pointer != null) {
      _pending = index;
    } else {
      unawaited(_open(index));
    }
  }

  void _onPointerDown(PointerDownEvent event) {
    if (_navigating || _pointer != null) return;
    _pointer = event.pointer;
    _pending = null;
  }

  void _onPointerUp(PointerUpEvent event) {
    if (_pointer != event.pointer) return;
    // Gesture recognizers may deliver their last tab selection after raw
    // PointerUp. Defer to the end of this event before actually pushing.
    scheduleMicrotask(() {
      if (!mounted || _pointer != event.pointer) return;
      final target = _pending;
      _pointer = null;
      _pending = null;
      if (target != null) unawaited(_open(target));
    });
  }

  void _onPointerCancel(PointerCancelEvent event) {
    if (_pointer != event.pointer) return;
    // Ignore any drag-cancel selection emitted by the recognizer on this event.
    scheduleMicrotask(() {
      if (!mounted || _pointer != event.pointer) return;
      _pointer = null;
      _pending = null;
      setState(() => _selected = widget.selectedIndex);
    });
  }

  Future<void> _open(int index) async {
    if (_navigating || !mounted) return;
    _navigating = true;
    HapticFeedback.selectionClick();
    try {
      await [widget.onChat, widget.onTracker, widget.onInbox][index]();
    } finally {
      _navigating = false;
      if (mounted) setState(() => _selected = widget.selectedIndex);
    }
  }

  GlassTab _tab({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required String semanticLabel,
    int unread = 0,
    required Color danger,
  }) {
    Widget makeIcon(IconData glyph) {
      final child = Icon(glyph);
      if (unread <= 0) return child;
      return Badge(
        backgroundColor: danger,
        label: Text(unread > 99 ? '99+' : '$unread'),
        child: child,
      );
    }

    return GlassTab(
      icon: makeIcon(icon),
      activeIcon: makeIcon(activeIcon),
      label: label,
      semanticLabel: unread > 0
          ? '$semanticLabel, $unread belum dibaca'
          : semanticLabel,
      semanticsIdentifier: 'dashboard-dock-$label',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final narrow = MediaQuery.sizeOf(context).width < 360;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Listener(
        key: const ValueKey('dashboard-glass-dock-gestures'),
        onPointerDown: _onPointerDown,
        onPointerUp: _onPointerUp,
        onPointerCancel: _onPointerCancel,
        child: GlassTabBar.bottom(
          key: const ValueKey('dashboard-glass-tab-bar'),
          tabs: [
            _tab(
              icon: Icons.chat_bubble_outline_rounded,
              activeIcon: Icons.chat_bubble_rounded,
              label: 'Chat',
              semanticLabel: 'Chat',
              unread: widget.unreadChats,
              danger: c.danger,
            ),
            _tab(
              icon: Icons.directions_run_rounded,
              activeIcon: Icons.directions_run_rounded,
              label: 'Tracker',
              semanticLabel: 'Tracker perjalanan',
              danger: c.danger,
            ),
            _tab(
              icon: Icons.inbox_outlined,
              activeIcon: Icons.inbox_rounded,
              label: 'Kotak Masuk',
              semanticLabel: 'Kotak Masuk',
              unread: widget.unreadInbox,
              danger: c.danger,
            ),
          ],
          selectedIndex: _selected,
          onTabSelected: _onSelected,
          barHeight: DashboardGlassDock.barHeight,
          verticalPadding: 0,
          horizontalPadding: narrow ? 12 : 22,
          iconSize: 20,
          labelFontSize: 10,
          iconLabelSpacing: 1,
          selectedIconColor: c.accent,
          selectedLabelColor: c.accent,
          unselectedIconColor: c.ink,
          unselectedLabelColor: c.ink,
          quality: widget.quality,
        ),
      ),
    );
  }
}
