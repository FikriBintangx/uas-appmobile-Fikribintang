import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// Native jelly indicator; keep drag preview inside the widget, commit the
/// selection only on release (so rapid dragging never starts repeated reloads).
class AppGlassSegmented extends StatefulWidget {
  const AppGlassSegmented({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<AppGlassSegmented> createState() => _AppGlassSegmentedState();
}

class _AppGlassSegmentedState extends State<AppGlassSegmented> {
  late int _preview = widget.selectedIndex;
  int? _pointer;
  int? _pending;

  @override
  void didUpdateWidget(covariant AppGlassSegmented oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_pointer == null && oldWidget.selectedIndex != widget.selectedIndex) {
      _preview = widget.selectedIndex;
    }
  }

  void _select(int index) {
    if (_preview != index) {
      setState(() => _preview = index);
      HapticFeedback.selectionClick();
    }
    if (_pointer != null) {
      _pending = index;
    } else if (index != widget.selectedIndex) {
      widget.onSelected(index);
    }
  }

  void _finish(int pointer, {required bool cancelled}) {
    if (_pointer != pointer) return;
    scheduleMicrotask(() {
      if (!mounted || _pointer != pointer) return;
      final next = _pending;
      _pointer = null;
      _pending = null;
      if (cancelled) {
        if (_preview != widget.selectedIndex) {
          setState(() => _preview = widget.selectedIndex);
        }
      } else if (next != null && next != widget.selectedIndex) {
        widget.onSelected(next);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Listener(
      onPointerDown: (e) {
        if (_pointer == null) {
          _pointer = e.pointer;
          _pending = null;
        }
      },
      onPointerUp: (e) => _finish(e.pointer, cancelled: false),
      onPointerCancel: (e) => _finish(e.pointer, cancelled: true),
      child: GlassSegmentedControl(
        segments: [
          for (final label in widget.labels) GlassSegment(label: label),
        ],
        selectedIndex: _preview,
        onSegmentSelected: _select,
        useOwnLayer: true,
        quality: GlassQuality.standard,
        height: 44,
        borderRadius: 9999,
        indicatorBorderRadius: 9999,
        backgroundColor: Colors.transparent,
        settings: LiquidGlassSettings.ios27Clear,
        indicatorSettings: LiquidGlassSettings.ios27Indicator,
        selectedTextStyle: TextStyle(
          color: colors.onSurface,
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
        unselectedTextStyle: TextStyle(
          color: colors.onSurfaceVariant,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
