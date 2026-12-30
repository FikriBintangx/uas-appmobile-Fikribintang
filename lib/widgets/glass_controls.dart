import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

enum GlassActionKind { filled, outlined, text, elevated, icon, iconFilled, fab }

/// All app-owned action buttons use the real interactive GlassButton renderer,
/// rather than paint a glass decoration over an opaque Material button. The
/// original ButtonStyle is retained as the source of tint/foreground and size.
class AppGlassAction extends StatelessWidget {
  const AppGlassAction.filled({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
  }) : kind = GlassActionKind.filled,
       icon = null,
       label = null,
       tooltip = null,
       visualDensity = null,
       backgroundColor = null,
       foregroundColor = null;
  const AppGlassAction.filledIcon({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.style,
  }) : kind = GlassActionKind.filled,
       child = null,
       tooltip = null,
       visualDensity = null,
       backgroundColor = null,
       foregroundColor = null;
  const AppGlassAction.outlined({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
  }) : kind = GlassActionKind.outlined,
       icon = null,
       label = null,
       tooltip = null,
       visualDensity = null,
       backgroundColor = null,
       foregroundColor = null;
  const AppGlassAction.outlinedIcon({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.style,
  }) : kind = GlassActionKind.outlined,
       child = null,
       tooltip = null,
       visualDensity = null,
       backgroundColor = null,
       foregroundColor = null;
  const AppGlassAction.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
  }) : kind = GlassActionKind.text,
       icon = null,
       label = null,
       tooltip = null,
       visualDensity = null,
       backgroundColor = null,
       foregroundColor = null;
  const AppGlassAction.textIcon({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.style,
  }) : kind = GlassActionKind.text,
       child = null,
       tooltip = null,
       visualDensity = null,
       backgroundColor = null,
       foregroundColor = null;
  const AppGlassAction.elevated({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
  }) : kind = GlassActionKind.elevated,
       icon = null,
       label = null,
       tooltip = null,
       visualDensity = null,
       backgroundColor = null,
       foregroundColor = null;
  const AppGlassAction.elevatedIcon({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.style,
  }) : kind = GlassActionKind.elevated,
       child = null,
       tooltip = null,
       visualDensity = null,
       backgroundColor = null,
       foregroundColor = null;
  const AppGlassAction.icon({
    super.key,
    required this.onPressed,
    required this.icon,
    this.style,
    this.tooltip,
    this.visualDensity,
  }) : kind = GlassActionKind.icon,
       child = null,
       label = null,
       backgroundColor = null,
       foregroundColor = null;
  const AppGlassAction.iconFilled({
    super.key,
    required this.onPressed,
    required this.icon,
    this.style,
    this.tooltip,
    this.visualDensity,
  }) : kind = GlassActionKind.iconFilled,
       child = null,
       label = null,
       backgroundColor = null,
       foregroundColor = null;
  const AppGlassAction.fab({
    super.key,
    required this.onPressed,
    required this.child,
    this.tooltip,
    this.backgroundColor,
    this.foregroundColor,
  }) : kind = GlassActionKind.fab,
       icon = null,
       label = null,
       style = null,
       visualDensity = null;

  final GlassActionKind kind;
  final VoidCallback? onPressed;
  final Widget? child, icon, label;
  final ButtonStyle? style;
  final String? tooltip;
  final VisualDensity? visualDensity;
  final Color? backgroundColor, foregroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final enabled = onPressed != null;
    final states = <WidgetState>{if (!enabled) WidgetState.disabled};
    final iconOnly =
        kind == GlassActionKind.icon ||
        kind == GlassActionKind.iconFilled ||
        kind == GlassActionKind.fab;
    final primary =
        kind == GlassActionKind.filled ||
        kind == GlassActionKind.elevated ||
        kind == GlassActionKind.iconFilled ||
        kind == GlassActionKind.fab;
    final themedStyle = switch (kind) {
      GlassActionKind.filled => theme.filledButtonTheme.style,
      GlassActionKind.outlined => theme.outlinedButtonTheme.style,
      GlassActionKind.text => theme.textButtonTheme.style,
      GlassActionKind.elevated => theme.elevatedButtonTheme.style,
      GlassActionKind.icon ||
      GlassActionKind.iconFilled => theme.iconButtonTheme.style,
      GlassActionKind.fab => null,
    };
    final explicitTint =
        backgroundColor ?? style?.backgroundColor?.resolve(states);
    // Keep the original accent on the glyph, not as an opaque glass fill.
    final accent = explicitTint ?? scheme.primary;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final fallbackForeground = primary
        ? accent
        : iconOnly
        ? (theme.iconTheme.color ?? scheme.onSurface)
        : scheme.primary;
    final requestedForeground =
        foregroundColor ??
        style?.foregroundColor?.resolve(states) ??
        themedStyle?.foregroundColor?.resolve(states) ??
        (enabled
            ? fallbackForeground
            : scheme.onSurface.withValues(alpha: .38));
    // White-on-solid CTA text needs a contrasting ink on a clear surface.
    final foreground = !enabled
        ? scheme.onSurface.withValues(alpha: .38)
        : (primary || explicitTint != null) &&
              (requestedForeground == Colors.white ||
                  requestedForeground == scheme.onPrimary)
        ? _legibleGlassInk(accent, scheme.surface, scheme.onSurface)
        : requestedForeground;
    final min =
        style?.minimumSize?.resolve(states) ??
        themedStyle?.minimumSize?.resolve(states);
    final textStyle =
        style?.textStyle?.resolve(states) ??
        themedStyle?.textStyle?.resolve(states) ??
        const TextStyle(fontSize: 15, fontWeight: FontWeight.w600);
    final padding =
        style?.padding?.resolve(states) ??
        const EdgeInsets.symmetric(horizontal: 15, vertical: 9);
    final compact = visualDensity == VisualDensity.compact;
    final iconExtent = kind == GlassActionKind.fab
        ? 56.0
        : (compact ? 36.0 : 44.0);
    final labelText =
        tooltip ??
        (child is Text ? (child as Text).data : null) ??
        (label is Text ? (label as Text).data : null) ??
        '';
    final content = iconOnly
        ? Align(alignment: Alignment.center, child: icon ?? child)
        : Padding(
            padding: padding,
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child:
                  child ??
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon != null) ...[icon!, const SizedBox(width: 8)],
                      Flexible(child: label ?? const SizedBox.shrink()),
                    ],
                  ),
            ),
          );
    final action = GlassButton.custom(
      useOwnLayer: true,
      surfaceStyle: GlassSurfaceStyle.glass,
      quality: GlassQuality.standard,
      style: GlassButtonStyle.clear,
      settings: LiquidGlassSettings.ios27Clear.copyWith(
        thickness: 44,
        refractiveIndex: 1.30,
        chromaticAberration: .015,
      ),
      shape: iconOnly
          ? const LiquidOval()
          : const LiquidRoundedRectangle(borderRadius: 9999),
      width: iconOnly ? iconExtent : null,
      height: iconOnly ? iconExtent : null,
      interactionScale: reducedMotion ? 1.0 : (iconOnly ? 1.22 : 1.13),
      stretch: reducedMotion ? 0 : (iconOnly ? .65 : .56),
      resistance: .018,
      persistPressOnDrag: true,
      anchorStretch: true,
      anchorStretchSettings: const AnchorStretchSettings(
        intensity: .68,
        squashFactor: .34,
        translationDamping: .18,
        bounciness: .25,
      ),
      label: labelText,
      enabled: enabled,
      onTap: () {
        if (!enabled) return;
        HapticFeedback.selectionClick();
        onPressed?.call();
      },
      child: ConstrainedBox(
        constraints: iconOnly
            ? BoxConstraints.tightFor(width: iconExtent, height: iconExtent)
            : BoxConstraints(
                minHeight: min?.height ?? 46,
                minWidth: min?.width ?? 0,
              ),
        child: DefaultTextStyle.merge(
          style: textStyle.copyWith(color: foreground),
          child: IconTheme.merge(
            data: IconThemeData(color: foreground, size: iconOnly ? 22 : 19),
            child: content,
          ),
        ),
      ),
    );
    return tooltip == null ? action : Tooltip(message: tooltip!, child: action);
  }
}

// Keep the accent hue whenever it meets the contrast target; gently blend
// toward the theme's readable ink otherwise, without tinting the glass.
Color _legibleGlassInk(Color accent, Color surface, Color ink) {
  final bg = surface.computeLuminance();
  for (var step = 0; step <= 10; step++) {
    final candidate = Color.lerp(accent.withValues(alpha: 1), ink, step / 10)!;
    final fg = candidate.computeLuminance();
    final ratio = fg > bg ? (fg + .05) / (bg + .05) : (bg + .05) / (fg + .05);
    if (ratio >= 4.5) return candidate;
  }
  return ink;
}

/// Actual refractive text input for ordinary editing/search/password/composer.
/// Material InputDecoration remains the caller's label and icon configuration
/// so controllers, IME actions, password mode and existing callbacks survive.
class AppGlassTextField extends StatelessWidget {
  const AppGlassTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.decoration = const InputDecoration(),
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.style,
    this.textCapitalization = TextCapitalization.none,
    this.clearSurface = false,
  });
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final InputDecoration decoration;
  final bool obscureText, autofocus, clearSurface;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int? maxLines, minLines, maxLength;
  final ValueChanged<String>? onChanged, onSubmitted;
  final TextStyle? style;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return GlassTextField(
      useOwnLayer: true,
      quality: GlassQuality.standard,
      surfaceStyle: GlassSurfaceStyle.glass,
      shape: clearSurface
          ? const LiquidRoundedRectangle(borderRadius: 9999)
          : const LiquidRoundedSuperellipse(borderRadius: 24),
      settings: clearSurface
          ? LiquidGlassSettings.ios27Clear.copyWith(blur: 8, thickness: 34)
          : _fieldSettings(dark),
      controller: controller,
      focusNode: focusNode,
      placeholder: decoration.hintText ?? decoration.labelText,
      prefixIcon: decoration.prefixIcon,
      suffixIcon: decoration.suffixIcon,
      obscureText: obscureText,
      autocorrect: !obscureText,
      enableSuggestions: !obscureText,
      autofocus: autofocus,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLines: maxLines ?? 1,
      minLines: minLines,
      maxLength: maxLength,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textCapitalization: textCapitalization,
      textStyle: (style ?? theme.textTheme.bodyLarge)?.copyWith(
        color: style?.color ?? theme.colorScheme.onSurface,
      ),
      placeholderStyle:
          decoration.hintStyle ??
          theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: .55),
          ),
      padding:
          (decoration.contentPadding as EdgeInsets?) ??
          const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      pressScale: 1.025,
    );
  }
}

LiquidGlassSettings _fieldSettings(bool dark) =>
    (dark ? LiquidGlassSettings.ios27Dark : LiquidGlassSettings.ios27Light)
        .copyWith(blur: 18, frost: 10, frostOpacity: .55);

/// Real shader behind Material FormField, kept to retain validation, errors,
/// existing initial values and focus behavior. No opaque input fill on top.
class GlassFieldSurface extends StatelessWidget {
  const GlassFieldSurface({super.key, required this.child, this.label});
  final Widget child;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final surface = GlassContainer(
      useOwnLayer: true,
      quality: GlassQuality.standard,
      shape: const LiquidRoundedSuperellipse(borderRadius: 24),
      settings: _fieldSettings(Theme.of(context).brightness == Brightness.dark),
      child: child,
    );
    if (label == null) return surface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 6),
          child: Text(
            label!,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface
                  .withValues(alpha: .75),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        surface,
      ],
    );
  }
}

/// Neutral refractive panel for the profile, account info and notification
/// details. Existing tint and rounded card geometry remain intact.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.tint,
    this.radius = 24,
    this.tintOpacity = .20,
  });
  final Widget child;
  final Color? tint;
  final double radius;
  final double tintOpacity;
  @override
  Widget build(BuildContext context) => GlassContainer(
    useOwnLayer: true,
    quality: GlassQuality.standard,
    shape: LiquidRoundedSuperellipse(borderRadius: radius),
    settings: _fieldSettings(Theme.of(context).brightness == Brightness.dark)
        .copyWith(
          glassColor:
              tint?.withValues(alpha: tintOpacity) ??
              Theme.of(context).colorScheme.surface.withValues(alpha: .14),
        ),
    child: child,
  );
}

/// Restrained existing indigo/neutral environment gives clear glass real
/// content to refract even on mostly empty pages. No extra decorative cards.
class AppGlassBackdrop extends StatelessWidget {
  const AppGlassBackdrop({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = theme.colorScheme.primary;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: dark ? const Color(0xff1e1f22) : const Color(0xfff2f3f5),
        ),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-1.1, -.95),
                radius: 1.25,
                colors: [
                  accent.withValues(alpha: dark ? .27 : .20),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(1.15, .88),
                radius: 1.1,
                colors: [
                  accent.withValues(alpha: dark ? .13 : .12),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
