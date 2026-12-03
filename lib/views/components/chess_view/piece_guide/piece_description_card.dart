import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../logic/chess_piece.dart';
import '../../../../model/app_themes.dart';
import 'piece_descriptions.dart';

class PieceDescriptionCard extends StatefulWidget {
  final ChessPieceType piece;
  final AppTheme theme;
  final Color highlightColor;

  const PieceDescriptionCard({
    super.key,
    required this.piece,
    required this.theme,
    required this.highlightColor,
  });

  @override
  State<PieceDescriptionCard> createState() => _PieceDescriptionCardState();
}

class _PieceDescriptionCardState extends State<PieceDescriptionCard> {
  final ScrollController _scrollController = ScrollController();
  bool _canScrollDown = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkScroll());
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    final canScroll = maxScroll > 8 && currentScroll < maxScroll - 16;
    if (canScroll != _canScrollDown) {
      setState(() => _canScrollDown = canScroll);
    }
  }

  void _checkScroll() {
    if (!mounted || !_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    final canScroll = maxScroll > 8 && currentScroll < maxScroll - 16;
    if (canScroll != _canScrollDown) {
      setState(() => _canScrollDown = canScroll);
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = pieceDescriptions[widget.piece]!;
    final theme = widget.theme;
    final highlightColor = widget.highlightColor;
    final isKing = widget.piece == ChessPieceType.king;

    return Align(
      alignment: Alignment.topCenter,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          _checkScroll();
          return false;
        },
        child: Stack(
          children: [
            RawScrollbar(
              thumbVisibility: true,
              trackVisibility: false,
              thickness: 3.0,
              radius: const Radius.circular(8),
              padding: const EdgeInsets.only(top: 4, bottom: 12, right: 0),
              thumbColor: theme.lightTile.withValues(alpha: 0.35),
              controller: _scrollController,
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(2, 0, 12, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Header: Role Tag & Material Value Pill ──
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          // Tactical Role Tag
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.14),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              info.role.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: theme.lightTile.withValues(alpha: 0.9),
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),

                          // Material Value Pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isKing
                                  ? Colors.amber.withValues(alpha: 0.16)
                                  : highlightColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isKing
                                    ? Colors.amber.withValues(alpha: 0.45)
                                    : highlightColor.withValues(alpha: 0.4),
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isKing
                                      ? Icons.workspace_premium_rounded
                                      : Icons.diamond_outlined,
                                  size: 14,
                                  color: isKing ? Colors.amber : highlightColor,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    info.valueText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: isKing
                                          ? Colors.amber
                                          : highlightColor,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ── Summary Description ──
                    Text(
                      info.summary,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFE5E2E1),
                        height: 1.45,
                      ),
                    ),

                    // ── Quick Spec Chips ──
                    if (info.quickStats.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: info.quickStats.map((stat) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.09),
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 4.5,
                                  height: 4.5,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: highlightColor.withValues(
                                      alpha: 0.8,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    stat,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: theme.lightTile.withValues(
                                        alpha: 0.82,
                                      ),
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    const SizedBox(height: 16),
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                    const SizedBox(height: 16),

                    // ── Movement & Mechanics ──
                    Row(
                      children: [
                        Icon(
                          Icons.navigation_rounded,
                          size: 15,
                          color: highlightColor,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'MOVEMENT & MECHANICS',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                              color: highlightColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      info.movePattern,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF1F0EF),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      info.details,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        color: Color(0xFFC3C8C2),
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 16),
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                    const SizedBox(height: 16),

                    // ── Grandmaster Strategy ──
                    Row(
                      children: [
                        const Icon(
                          Icons.lightbulb_rounded,
                          size: 15,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 8),
                        const Flexible(
                          child: Text(
                            'GRANDMASTER STRATEGY',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                              color: Colors.amber,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      info.combatTip,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),

                    // ── Special Rules & Key Powers ──
                    if (info.specialRules.isNotEmpty ||
                        info.specialRule != null) ...[
                      const SizedBox(height: 16),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(
                            Icons.stars_rounded,
                            size: 15,
                            color: Color(0xFF818CF8),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              (info.specialRuleTitle ??
                                      'SPECIAL RULES & POWERS')
                                  .toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                                color: Color(0xFF818CF8),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (info.specialRules.isNotEmpty)
                        ...info.specialRules.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final rule = entry.value;
                          return Padding(
                            padding: EdgeInsets.only(top: idx > 0 ? 10.0 : 0.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Icon(
                                    rule.icon,
                                    size: 15,
                                    color: const Color(0xFFA5B4FC),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        rule.title,
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFFE5E2E1),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        rule.description,
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12,
                                          color: Color(0xFFC3C8C2),
                                          height: 1.45,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        })
                      else
                        Text(
                          info.specialRule!,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: Color(0xFFC3C8C2),
                            height: 1.45,
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),

            // Subtle bottom fade gradient to indicate content continues below
            if (_canScrollDown)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 38,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0x80201F1F).withValues(alpha: 0.0),
                          const Color(0x80201F1F).withValues(alpha: 0.95),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // "MORE INFO" scroll affordance badge
            if (_canScrollDown)
              Positioned(
                bottom: 4,
                left: 0,
                right: 0,
                child: Center(
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    onPressed: () {
                      _scrollController.animateTo(
                        (_scrollController.offset + 120).clamp(
                          0.0,
                          _scrollController.position.maxScrollExtent,
                        ),
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              'MORE INFO',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: theme.uiPrimaryColor,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(width: 3),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 14,
                            color: theme.uiPrimaryColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
