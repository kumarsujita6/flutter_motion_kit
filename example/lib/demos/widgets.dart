import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_motion_kit/flutter_motion_kit.dart';

import '../theme.dart';

/// Shared showcase card with a `Preview | Code` switcher and copy-to-clipboard button.
class ShowcaseCard extends StatefulWidget {
  const ShowcaseCard({
    super.key,
    required this.title,
    required this.description,
    required this.preview,
    required this.code,
    this.padding = const EdgeInsets.all(20),
    this.headerTrailing,
  });

  final String title;
  final String description;
  final Widget preview;
  final String code;
  final EdgeInsetsGeometry padding;
  final Widget? headerTrailing;

  @override
  State<ShowcaseCard> createState() => _ShowcaseCardState();
}

class _ShowcaseCardState extends State<ShowcaseCard> {
  int _mode = 0; // 0 = Preview, 1 = Code

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 480;

    final switcher = SizedBox(
      width: 146,
      child: SlidingPillTrack(
        labels: const ['Preview', 'Code'],
        selectedIndex: _mode,
        height: 34,
        trackColor: p.elevated,
        pillColor: p.surface,
        activeTextColor: p.textPrimary,
        inactiveTextColor: p.textSecondary,
        onChanged: (next) => setState(() => _mode = next),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.border),
        boxShadow: p.isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF0F1117).withValues(alpha: 0.04),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: isCompact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.25,
                          color: p.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.description,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: p.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (widget.headerTrailing != null)
                            widget.headerTrailing!,
                          switcher,
                        ],
                      ),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.25,
                                color: p.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              widget.description,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (widget.headerTrailing != null) ...[
                        widget.headerTrailing!,
                        const SizedBox(width: 8),
                      ],
                      switcher,
                    ],
                  ),
          ),
          Divider(height: 1, thickness: 1, color: p.border),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: MotionCurves.easeOutQuint,
            switchOutCurve: MotionCurves.fastExit,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                alignment: Alignment.topCenter,
                children: [
                  ...previousChildren,
                  if (currentChild != null) currentChild,
                ],
              );
            },
            child: _mode == 0
                ? Padding(
                    key: const ValueKey<String>('preview'),
                    padding: widget.padding,
                    child: widget.preview,
                  )
                : Padding(
                    key: const ValueKey<String>('code'),
                    padding: const EdgeInsets.all(16),
                    child: CodePanel(code: widget.code),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Monospace code container with a working clipboard copy button.
class CodePanel extends StatefulWidget {
  const CodePanel({
    super.key,
    required this.code,
  });

  final String code;

  @override
  State<CodePanel> createState() => _CodePanelState();
}

class _CodePanelState extends State<CodePanel> {
  bool _copied = false;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    setState(() => _copied = true);
    _resetTimer?.cancel();
    _resetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: p.codeBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 8),
            child: Row(
              children: [
                Text(
                  'Dart',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: p.textMuted,
                  ),
                ),
                const Spacer(),
                SpringPress(
                  onTap: _copy,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _copied ? p.emeraldFill : p.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: _copied
                            ? p.emerald.withValues(alpha: 0.35)
                            : p.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        MorphIcon(
                          icon: _copied
                              ? Icons.check_rounded
                              : Icons.copy_rounded,
                          stateKey: _copied,
                          size: 13,
                          color: _copied ? p.emerald : p.textSecondary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _copied ? 'Copied' : 'Copy',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _copied ? p.emerald : p.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: p.border),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(14),
            child: SelectableText(
              widget.code,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12.5,
                height: 1.55,
                color: p.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One-tap copyable `pubspec.yaml` dependency bar in the hero section.
class CopyInstallBar extends StatefulWidget {
  const CopyInstallBar({super.key});

  static const String _snippet = '''dependencies:
  flutter_motion_kit:
    git:
      url: https://github.com/kumarsujita6/flutter_motion_kit.git
      ref: v0.3.0''';

  @override
  State<CopyInstallBar> createState() => _CopyInstallBarState();
}

class _CopyInstallBarState extends State<CopyInstallBar> {
  bool _copied = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(
      const ClipboardData(text: CopyInstallBar._snippet),
    );
    if (!mounted) return;
    setState(() => _copied = true);
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    return SpringPress(
      onTap: _copy,
      pressedScale: 0.985,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 470),
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _copied ? p.emerald.withValues(alpha: 0.45) : p.borderStrong,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.terminal_rounded, size: 16, color: p.amber),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'git: kumarsujita6/flutter_motion_kit @ v0.3.0',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: p.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _copied ? p.emeraldFill : p.elevated,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MorphIcon(
                    icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
                    stateKey: _copied,
                    size: 13,
                    color: _copied ? p.emerald : p.textSecondary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    _copied ? 'Copied' : 'Copy',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: _copied ? p.emerald : p.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// High-contrast pill button built on [SpringPress] and optional [MorphIcon].
class ActionPill extends StatelessWidget {
  const ActionPill({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.iconKey,
    this.foreground,
    this.background,
    this.borderColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Object? iconKey;
  final Color? foreground;
  final Color? background;
  final Color? borderColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    final fg = foreground ?? p.textPrimary;
    final bg = background ?? p.elevated;
    final bd = borderColor ?? p.borderStrong;

    return SpringPress(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: padding,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: bd),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              MorphIcon(
                icon: icon!,
                stateKey: iconKey ?? label,
                size: 15,
                color: fg,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
