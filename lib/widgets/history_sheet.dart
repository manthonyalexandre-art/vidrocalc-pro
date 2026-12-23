import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../engine/calc_engine.dart';
import '../theme/calc_theme.dart';

class HistorySheet extends StatefulWidget {
  const HistorySheet({
    super.key,
    required this.entries,
    required this.settings,
    required this.onSelectResult,
    required this.onSelectExpression,
    required this.onToggleFavorite,
    required this.onDeleteEntry,
    required this.onClearAll,
    required this.onCopy,
  });

  final List<HistoryEntry> entries;
  final CalcSettings settings;
  final ValueChanged<HistoryEntry> onSelectResult;
  final ValueChanged<HistoryEntry> onSelectExpression;
  final ValueChanged<String> onToggleFavorite;
  final ValueChanged<String> onDeleteEntry;
  final VoidCallback onClearAll;
  final ValueChanged<String> onCopy;

  @override
  State<HistorySheet> createState() => _HistorySheetState();
}

class _HistorySheetState extends State<HistorySheet> {
  String _query = '';
  bool _onlyFavorites = false;

  String _formatDate(int ms) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    final now = DateTime.now();
    final sameDay = dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    if (sameDay) return 'Hoje · $hh:$mm';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m · $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.settings.theme;
    final accent = widget.settings.accent.color;
    final filtered = widget.entries.where((e) {
      if (_onlyFavorites && !e.favorite) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return e.expression.toLowerCase().contains(q) ||
          e.result.toLowerCase().contains(q);
    }).toList();

    final cardBg = theme.isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.045);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.78,
          decoration: BoxDecoration(
            color: theme.sheetSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            border: Border(top: BorderSide(color: theme.surfaceBorder, width: 1)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.textSecondary.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 14, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Histórico',
                              style: TextStyle(
                                color: theme.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                            ),
                            Text(
                              '${widget.entries.length} ${widget.entries.length == 1 ? 'cálculo salvo' : 'cálculos salvos'}',
                              style: TextStyle(
                                color: theme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (widget.entries.isNotEmpty)
                        TextButton.icon(
                          onPressed: () {
                            widget.onClearAll();
                            Navigator.of(context).pop();
                          },
                          icon: Icon(Icons.delete_outline_rounded, size: 18, color: theme.textSecondary),
                          label: Text(
                            'Limpar',
                            style: TextStyle(color: theme.textSecondary, fontSize: 13),
                          ),
                        ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: theme.textPrimary),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 42,
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: theme.surfaceBorder.withValues(alpha: 0.45)),
                          ),
                          child: TextField(
                            onChanged: (v) => setState(() => _query = v),
                            style: TextStyle(color: theme.textPrimary, fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Buscar cálculo ou valor...',
                              hintStyle: TextStyle(color: theme.textSecondary, fontSize: 14),
                              prefixIcon: Icon(Icons.search_rounded, size: 20, color: theme.textSecondary),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 11),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => setState(() => _onlyFavorites = !_onlyFavorites),
                        borderRadius: BorderRadius.circular(14),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          height: 42,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: _onlyFavorites ? accent.withValues(alpha: 0.22) : cardBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: _onlyFavorites ? accent : theme.surfaceBorder.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _onlyFavorites ? Icons.star_rounded : Icons.star_border_rounded,
                                size: 18,
                                color: _onlyFavorites ? accent : theme.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Fav.',
                                style: TextStyle(
                                  color: _onlyFavorites ? accent : theme.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _onlyFavorites ? Icons.star_outline_rounded : Icons.history_rounded,
                                size: 46,
                                color: theme.textSecondary.withValues(alpha: 0.45),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _onlyFavorites
                                    ? 'Nenhum cálculo favoritado'
                                    : 'Nenhum cálculo por aqui ainda',
                                style: TextStyle(
                                  color: theme.textSecondary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: theme.surfaceBorder.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        _formatDate(item.timestampMs),
                                        style: TextStyle(
                                          color: theme.textSecondary,
                                          fontSize: 11,
                                        ),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () => widget.onToggleFavorite(item.id),
                                        icon: Icon(
                                          item.favorite ? Icons.star_rounded : Icons.star_border_rounded,
                                          size: 20,
                                          color: item.favorite ? accent : theme.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () => widget.onCopy(item.result),
                                        icon: Icon(
                                          Icons.copy_rounded,
                                          size: 18,
                                          color: theme.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () => widget.onDeleteEntry(item.id),
                                        icon: Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                          color: theme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  GestureDetector(
                                    onTap: () {
                                      widget.onSelectExpression(item);
                                      Navigator.of(context).pop();
                                    },
                                    child: Text(
                                      item.expression,
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        color: theme.textSecondary,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  GestureDetector(
                                    onTap: () {
                                      widget.onSelectResult(item);
                                      Navigator.of(context).pop();
                                    },
                                    child: Text(
                                      '= ${item.result}',
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        color: theme.textPrimary,
                                        fontSize: 26,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
