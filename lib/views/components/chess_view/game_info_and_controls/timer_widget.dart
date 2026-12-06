import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../model/app_themes.dart';

class TimerWidget extends StatelessWidget {
  final ValueListenable<Duration> timeLeft;
  final ValueListenable<int>? delayLeft;
  final bool isActive;
  final bool isWhite;
  final String label;
  final AppTheme theme;
  final int incrementSeconds;
  final String timerMode;

  const TimerWidget({
    super.key,
    required this.timeLeft,
    this.delayLeft,
    required this.isActive,
    this.isWhite = true,
    required this.label,
    required this.theme,
    this.incrementSeconds = 0,
    this.timerMode = 'increment',
  });

  @override
  Widget build(BuildContext context) {
    final isAndroid = defaultTargetPlatform == TargetPlatform.android;

    final inner = ValueListenableBuilder<Duration>(
      valueListenable: timeLeft,
      builder: (context, duration, child) {
        final isExpired = duration == Duration.zero;
        final isLowTime = !isExpired && duration.inSeconds <= 20;
        final isUrgent = isExpired || isLowTime;

        // Resolve active theme colors or warning red
        final activeColor = isUrgent
            ? const Color(0xFFFC5C5C)
            : theme.lightTile;
        final inactiveColor = theme.lightTile.withValues(alpha: 0.12);
        final borderColor = (isActive || isExpired)
            ? activeColor
            : inactiveColor;

        final Color resolvedBgColor;
        if (isExpired || (isActive && isLowTime)) {
          resolvedBgColor = isAndroid
              ? const Color(0x50FC5C5C)
              : const Color(0x28FC5C5C);
        } else if (isActive) {
          resolvedBgColor = isAndroid
              ? const Color(0x70201F1F)
              : const Color(0x36201F1F);
        } else {
          resolvedBgColor = isAndroid
              ? const Color(0x30201F1F)
              : const Color(0x10201F1F);
        }

        final Color accentBarColor;
        if (isExpired || (isActive && isLowTime)) {
          accentBarColor = const Color(0xFFFC5C5C);
        } else if (isActive) {
          accentBarColor = theme.lightTile;
        } else {
          accentBarColor = Colors.transparent;
        }

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 44,
          decoration: BoxDecoration(
            color: resolvedBgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor,
              width: (isActive || isExpired) ? 1.5 : 1.0,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: activeColor.withValues(
                        alpha: isLowTime ? 0.25 : 0.14,
                      ),
                      blurRadius: isLowTime ? 10 : 6,
                      spreadRadius: 0.5,
                    ),
                  ]
                : [],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Left cluster: color dot + label + optional inline mode badge
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _PieceColorDot(
                                isWhite: isWhite,
                                isActive: isActive,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                label.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.9,
                                  height: 1.1,
                                  color: (isActive || isExpired)
                                      ? (isUrgent
                                            ? const Color(0xFFFC5C5C)
                                            : theme.uiPrimaryColor)
                                      : theme.uiPrimaryColor.withValues(
                                          alpha: 0.68,
                                        ),
                                ),
                                maxLines: 1,
                              ),
                              _buildModeInlineBadge(isUrgent: isUrgent),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Right cluster: tabular clock
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _durationToString(duration),
                          style: TextStyle(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: isExpired
                                ? const Color(0xFFFC5C5C)
                                : isActive
                                ? (isLowTime
                                      ? const Color(0xFFFC5C5C)
                                      : const Color(0xFFE5E2E1))
                                : const Color(0x8C8D928C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Bottom Accent Bar
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 2,
                  color: accentBarColor,
                ),
              ),
            ],
          ),
        );
      },
    );

    if (isAndroid) {
      return Expanded(
        child: RepaintBoundary(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: inner,
          ),
        ),
      );
    }

    return Expanded(
      child: RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
            child: inner,
          ),
        ),
      ),
    );
  }

  Widget _buildModeInlineBadge({required bool isUrgent}) {
    if (timerMode == 'delay' && delayLeft != null) {
      return ValueListenableBuilder<int>(
        valueListenable: delayLeft!,
        builder: (context, delayVal, _) {
          if (!isActive || delayVal <= 0) {
            return const SizedBox.shrink();
          }
          final color = isUrgent
              ? const Color(0xFFFC5C5C)
              : theme.uiPrimaryColor;
          return Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Text(
              'DELAY ${(delayVal / 1000).toStringAsFixed(1)}s',
              style: TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
                height: 1.1,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: color.withValues(alpha: 0.9),
              ),
              maxLines: 1,
            ),
          );
        },
      );
    }

    if (timerMode == 'increment' && incrementSeconds > 0) {
      return Padding(
        padding: const EdgeInsets.only(left: 5),
        child: Text(
          '+${incrementSeconds}s',
          style: TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.w700,
            height: 1.1,
            fontFeatures: const [FontFeature.tabularFigures()],
            color: theme.uiPrimaryColor.withValues(
              alpha: isActive ? 0.78 : 0.55,
            ),
          ),
          maxLines: 1,
        ),
      );
    }

    return const SizedBox.shrink();
  }

  String _durationToString(Duration duration) {
    if (duration <= Duration.zero) {
      return '00:00';
    }
    if (duration.inHours > 0) {
      final hours = duration.inHours.toString();
      final minutes = duration.inMinutes
          .remainder(60)
          .toString()
          .padLeft(2, '0');
      final seconds = duration.inSeconds
          .remainder(60)
          .toString()
          .padLeft(2, '0');
      return '$hours:$minutes:$seconds';
    }
    if (duration.inSeconds < 20) {
      final seconds = duration.inSeconds.toString().padLeft(2, '0');
      final tenths = (duration.inMilliseconds % 1000) ~/ 100;
      return '0:$seconds.$tenths';
    }
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _PieceColorDot extends StatelessWidget {
  final bool isWhite;
  final bool isActive;

  const _PieceColorDot({required this.isWhite, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isWhite ? const Color(0xFFF5F5F0) : const Color(0xFF1E1E1E),
        border: Border.all(
          color: isWhite
              ? const Color(0x66000000)
              : Color(isActive ? 0xCCF5F5F0 : 0x77F5F5F0),
          width: 1.0,
        ),
      ),
    );
  }
}
