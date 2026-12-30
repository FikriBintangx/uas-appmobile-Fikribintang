import 'package:flutter/material.dart';

/// Keeps visited pages mounted (including an ongoing GPS trip), but paints
/// only the active and outgoing pages during a pure horizontal translation.
class PersistentSlidePages extends StatefulWidget {
  const PersistentSlidePages({
    super.key,
    required this.index,
    required this.pages,
  });

  final int index;
  final List<Widget> pages;

  @override
  State<PersistentSlidePages> createState() => _PersistentSlidePagesState();
}

class _PersistentSlidePagesState extends State<PersistentSlidePages>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;
  late final Set<int> _visited;
  int? _outgoing;
  double _direction = 1;

  @override
  void initState() {
    super.initState();
    _visited = {widget.index};
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: 1,
    );
    _motion.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _outgoing = null);
      }
    });
  }

  @override
  void didUpdateWidget(covariant PersistentSlidePages oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    _visited.add(widget.index);
    _direction = widget.index > oldWidget.index ? 1 : -1;
    _outgoing = oldWidget.index;
    if (MediaQuery.disableAnimationsOf(context)) {
      _outgoing = null;
      _motion.value = 1;
    } else {
      _motion.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, bounds) => ClipRect(
        child: AnimatedBuilder(
          animation: _motion,
          builder: (context, _) {
            final progress = Curves.easeInOutCubic.transform(_motion.value);
            return Stack(
              fit: StackFit.expand,
              children: [
                for (final i in _visited)
                  _buildPage(i, bounds.maxWidth, progress),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPage(int index, double width, double progress) {
    final active = index == widget.index;
    final leaving = index == _outgoing;
    final visible = active || leaving;
    final dx = active
        ? (_outgoing == null ? 0.0 : (1 - progress) * _direction * width)
        : (leaving ? -progress * _direction * width : 0.0);
    return Offstage(
      key: ValueKey('slide-page-$index'),
      offstage: !visible,
      child: Transform.translate(
        offset: Offset(dx, 0),
        child: IgnorePointer(
          ignoring: !active,
          child: ExcludeSemantics(
            excluding: !active,
            child: TickerMode(
              enabled: visible,
              child: HeroMode(enabled: active, child: widget.pages[index]),
            ),
          ),
        ),
      ),
    );
  }
}
