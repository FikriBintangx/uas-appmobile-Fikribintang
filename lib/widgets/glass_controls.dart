import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// Shared neutral glass lens: the existing Material button fill remains the
/// color source, including error/disabled states and custom tracker colors.
/// The surface only adds a frosted rim and depth, not a different palette.
LiquidGlassSettings _controlSettings(
  BuildContext context, {
  bool pressed = false,
}) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return (dark ? LiquidGlassSettings.ios27Dark : LiquidGlassSettings.ios27Light)
      .copyWith(
        bodyMode: GlassBodyMode.clear,
        glassColor: Colors.transparent,
        backerColor: Colors.transparent,
        blur: 12,
        frost: 8,
        frostOpacity: pressed ? .55 : .32,
      );
}

Widget glassButtonLayer(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) => GlassContainer(
  useOwnLayer: true,
  quality: GlassQuality.minimal,
  shape: const LiquidRoundedSuperellipse(borderRadius: 18),
  settings: _controlSettings(
    context,
    pressed: states.contains(WidgetState.pressed),
  ),
  child: child,
);

Widget glassIconLayer(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) => GlassContainer(
  useOwnLayer: true,
  quality: GlassQuality.minimal,
  shape: const LiquidRoundedSuperellipse(borderRadius: 999),
  settings: _controlSettings(
    context,
    pressed: states.contains(WidgetState.pressed),
  ),
  child: child,
);

/// Wraps the real Material TextField/TextFormField. The native controller,
/// password protection, validation, focus, selection, IME and semantics stay
/// inside; glass changes only the surrounding material.
class GlassFieldSurface extends StatelessWidget {
  const GlassFieldSurface({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => GlassContainer(
    useOwnLayer: true,
    quality: GlassQuality.minimal,
    shape: const LiquidRoundedSuperellipse(borderRadius: 18),
    settings: _controlSettings(context)
        .copyWith(blur: 18, frost: 12, frostOpacity: .62),
    child: child,
  );
}
