import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:login_firebase/theme/app_theme.dart';

/// A floating, three-action glass capsule. The tracker is centered independently
/// of the length of its neighbour's labels and remains a standard tap target.
class DashboardGlassDock extends StatelessWidget {
  const DashboardGlassDock({
    super.key,
    required this.onChat,
    required this.onTracker,
    required this.onInbox,
    this.unreadChats = 0,
    this.unreadInbox = 0,
    this.quality,
  });

  final VoidCallback onChat;
  final VoidCallback onTracker;
  final VoidCallback onInbox;
  final int unreadChats;
  final int unreadInbox;
  final GlassQuality? quality;

  static const scrollClearance = 120.0;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final dark = context.isDark;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 410),
      child: GlassContainer(
        key: const ValueKey('dashboard-glass-capsule'),
        useOwnLayer: true,
        quality: quality ?? GlassQuality.standard,
        shape: const LiquidRoundedSuperellipse(borderRadius: 38),
        settings:
            (dark
                    ? LiquidGlassSettings.ios27Dark
                    : LiquidGlassSettings.ios27Light)
                .copyWith(
                  blur: 18,
                  frost: 12,
                  frostOpacity: .88,
                  backerColor: c.bg.withValues(alpha: .26),
                ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: _DockAction(
                label: 'Chat',
                icon: Icons.chat_rounded,
                unread: unreadChats,
                onTap: onChat,
              ),
            ),
            Expanded(
              child: _DockAction(
                label: 'Tracker',
                semanticLabel: 'Tracker perjalanan',
                icon: Icons.directions_run_rounded,
                primary: true,
                onTap: onTracker,
              ),
            ),
            Expanded(
              child: _DockAction(
                label: 'Kotak Masuk',
                icon: Icons.inbox_rounded,
                unread: unreadInbox,
                onTap: onInbox,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DockAction extends StatefulWidget {
  const _DockAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.semanticLabel,
    this.primary = false,
    this.unread = 0,
  });

  final String label;
  final String? semanticLabel;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;
  final int unread;

  @override
  State<_DockAction> createState() => _DockActionState();
}

class _DockActionState extends State<_DockAction> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.dc;
    final primary = widget.primary;
    final noMotion = MediaQuery.disableAnimationsOf(context);
    final count = widget.unread > 99 ? '99+' : '${widget.unread}';
    final semantic = widget.semanticLabel ?? widget.label;
    return Semantics(
      button: true,
      label: widget.unread > 0 ? '$semantic, $count belum dibaca' : semantic,
      onTap: widget.onTap,
      child: ExcludeSemantics(
        child: Tooltip(
          message: semantic,
          child: GestureDetector(
            key: ValueKey('dock-${widget.label}'),
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            onTap: () {
              HapticFeedback.selectionClick();
              widget.onTap();
            },
            child: AnimatedScale(
              scale: _pressed && !noMotion ? .93 : 1,
              duration: noMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 150),
              curve: Curves.easeOutCubic,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 48,
                    child: Center(
                      child: Badge(
                        isLabelVisible: widget.unread > 0,
                        backgroundColor: c.danger,
                        label: Text(count),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: primary ? 48 : 44,
                          height: primary ? 48 : 44,
                          decoration: BoxDecoration(
                            color: primary
                                ? c.accent.withValues(alpha: .16)
                                : _pressed
                                ? c.ink.withValues(alpha: .08)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(26),
                          ),
                          child: Icon(
                            widget.icon,
                            size: primary ? 29 : 24,
                            color: primary ? c.accent : c.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.3,
                      fontWeight: primary ? FontWeight.w700 : FontWeight.w500,
                      color: primary ? c.accent : c.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
