import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/settings/settings_controller.dart';
import '../theme/app_colors.dart';

/// A box with the signature 2px ink border and hard offset shadow.
/// When [onTap] is set it "presses down" into its shadow, like a real button.
class ChunkyCard extends ConsumerStatefulWidget {
  const ChunkyCard({
    super.key,
    required this.child,
    this.color = AppColors.white,
    this.radius = AppShape.radiusL,
    this.shadow = 4,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.semanticLabel,
    this.clip = false,
  });

  final Widget child;
  final Color color;
  final double radius;
  final double shadow;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool clip;

  @override
  ConsumerState<ChunkyCard> createState() => _ChunkyCardState();
}

class _ChunkyCardState extends ConsumerState<ChunkyCard> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap != null && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final offset = _down ? 0.0 : widget.shadow;
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 80),
      transform: Matrix4.translationValues(0, widget.shadow - offset, 0),
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(widget.radius),
        border: Border.all(color: AppColors.ink, width: AppShape.borderWidth),
        boxShadow: [if (offset > 0) BoxShadow(color: AppColors.ink, offset: Offset(0, offset), blurRadius: 0)],
      ),
      clipBehavior: widget.clip ? Clip.antiAlias : Clip.none,
      padding: widget.padding,
      // Own Material so InkWells and ListTiles inside paint on the card.
      child: Material(type: MaterialType.transparency, child: widget.child),
    );

    if (widget.onTap == null) return box;

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapCancel: () => _set(false),
        onTapUp: (_) => _set(false),
        onTap: () {
          tapHaptic(ref);
          widget.onTap!();
        },
        child: box,
      ),
    );
  }
}

/// Light haptic on taps, if the user has it switched on in Settings.
void tapHaptic(WidgetRef ref) {
  if (ref.read(settingsProvider).haptics) HapticFeedback.lightImpact();
}

/// Full-width primary action, e.g. "Save to our pool".
class ChunkyButton extends StatelessWidget {
  const ChunkyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.tomato,
    this.icon,
    this.trailing,
    this.height = 58,
    this.foreground = AppColors.ink,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final IconData? icon;
  final Widget? trailing;
  final double height;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: ChunkyCard(
        color: color,
        radius: AppShape.radiusM + 2,
        padding: EdgeInsets.zero,
        onTap: onPressed,
        semanticLabel: label,
        child: SizedBox(
          height: height - 4,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, color: foreground, size: 22), const SizedBox(width: 8)],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(color: foreground),
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 10), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

/// A square icon button, e.g. the orange "+" next to search.
class ChunkyIconButton extends StatelessWidget {
  const ChunkyIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.color = AppColors.tomato,
    this.size = 52,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: ChunkyCard(
        color: color,
        radius: AppShape.radiusM,
        shadow: 3,
        padding: EdgeInsets.zero,
        onTap: onPressed,
        semanticLabel: tooltip,
        child: SizedBox(
          width: size - 4,
          height: size - 4,
          child: Icon(icon, color: AppColors.ink, size: 26),
        ),
      ),
    );
  }
}

/// Small rounded label with an ink border.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.color = AppColors.cream, this.icon, this.fontSize = 12});

  final String text;
  final Color color;
  final IconData? icon;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppShape.pill),
        border: Border.all(color: AppColors.ink, width: AppShape.borderWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: fontSize + 3, color: AppColors.ink), const SizedBox(width: 4)],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: fontSize),
            ),
          ),
        ],
      ),
    );
  }
}

/// Selectable filter chip (ink when selected, white otherwise).
class ChunkyChip extends ConsumerWidget {
  const ChunkyChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: () {
          tapHaptic(ref);
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : AppColors.white,
            borderRadius: BorderRadius.circular(AppShape.pill),
            border: Border.all(color: AppColors.ink, width: AppShape.borderWidth),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: selected ? AppColors.cream : AppColors.ink),
          ),
        ),
      ),
    );
  }
}

/// Rounded progress bar with a lime fill, as on the menu and XP cards.
class ChunkyProgress extends StatelessWidget {
  const ChunkyProgress({
    super.key,
    required this.value,
    this.height = 14,
    this.fill = AppColors.lime,
    this.track = AppColors.cream,
  });

  final double value;
  final double height;
  final Color fill;
  final Color track;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      value: '${(v * 100).round()}%',
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: track,
          borderRadius: BorderRadius.circular(AppShape.pill),
          border: Border.all(color: AppColors.ink, width: AppShape.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: v),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (context, t, _) => FractionallySizedBox(
              widthFactor: t,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: fill,
                  border: t > 0 && t < 1
                      ? const BorderDirectional(
                          end: BorderSide(color: AppColors.ink, width: AppShape.borderWidth),
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Circle avatar with an initial, used for the two kitchen members.
class InitialAvatar extends StatelessWidget {
  const InitialAvatar(this.initial, {super.key, this.color = AppColors.sun, this.size = 32});

  final String initial;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: AppShape.borderWidth),
      ),
      child: Text(initial, style: Theme.of(context).textTheme.labelMedium?.copyWith(fontSize: size * 0.42)),
    );
  }
}

/// Overlapping pair of avatars ("S P").
class AvatarPair extends StatelessWidget {
  const AvatarPair({super.key, required this.initials, this.size = 32});

  final List<String> initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    const colors = [AppColors.sun, AppColors.pink];
    return SizedBox(
      height: size,
      width: size + (initials.length - 1) * size * 0.65,
      child: Stack(
        children: [
          for (var i = 0; i < initials.length; i++)
            PositionedDirectional(
              start: i * size * 0.65,
              child: InitialAvatar(initials[i], color: colors[i % colors.length], size: size),
            ),
        ],
      ),
    );
  }
}
