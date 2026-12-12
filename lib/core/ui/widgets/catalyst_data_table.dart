import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../catalyst_theme.dart';
import '../catalyst_tokens.dart';
import 'catalyst_button.dart';
import 'catalyst_card.dart';
import 'catalyst_states.dart';

class CatalystColumn<T> {
  const CatalystColumn({
    required this.label,
    required this.cellBuilder,
    this.sortValue,
    this.numeric = false,
    this.width,
  });

  final String label;
  final Widget Function(BuildContext context, T item) cellBuilder;
  final Comparable<Object?> Function(T item)? sortValue;
  final bool numeric;
  final double? width;
}

/// Responsive data table with sorting, pagination, and phone card fallback.
class CatalystDataTable<T> extends StatefulWidget {
  const CatalystDataTable({
    required this.items,
    required this.columns,
    required this.mobileCardBuilder,
    this.onRowTap,
    this.pageSize = 15,
    this.emptyTitle = 'No records found',
    this.emptyMessage = 'Adjust your filters or add a new record.',
    super.key,
  });

  final List<T> items;
  final List<CatalystColumn<T>> columns;
  final Widget Function(BuildContext context, T item) mobileCardBuilder;
  final ValueChanged<T>? onRowTap;
  final int pageSize;
  final String emptyTitle;
  final String emptyMessage;

  @override
  State<CatalystDataTable<T>> createState() => _CatalystDataTableState<T>();
}

class _CatalystDataTableState<T> extends State<CatalystDataTable<T>> {
  int _page = 0;
  int? _sortColumnIndex;
  bool _sortAscending = true;

  List<T> get _sortedItems {
    final items = List<T>.of(widget.items);
    final idx = _sortColumnIndex;
    if (idx != null && idx < widget.columns.length) {
      final getter = widget.columns[idx].sortValue;
      if (getter != null) {
        items.sort((a, b) {
          final cmp = getter(a).compareTo(getter(b));
          return _sortAscending ? cmp : -cmp;
        });
      }
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return CatalystEmptyState(
        title: widget.emptyTitle,
        message: widget.emptyMessage,
      );
    }

    final sorted = _sortedItems;
    final totalPages = (sorted.length / widget.pageSize).ceil().clamp(1, 9999);
    final safePage = _page.clamp(0, totalPages - 1);
    final start = safePage * widget.pageSize;
    final end = (start + widget.pageSize).clamp(0, sorted.length);
    final pageItems = sorted.sublist(start, end);

    final isPhone = MediaQuery.sizeOf(context).width < CatalystBreakpoints.phone;
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isPhone)
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: pageItems.length,
            separatorBuilder: (_, _) => const SizedBox(height: CatalystSpacing.s8),
            itemBuilder: (ctx, i) {
              final item = pageItems[i];
              return CatalystCard(
                padding: const EdgeInsets.all(CatalystSpacing.s16),
                onTap: widget.onRowTap != null ? () => widget.onRowTap!(item) : null,
                child: widget.mobileCardBuilder(ctx, item),
              );
            },
          )
        else
          CatalystCard(
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(CatalystRadius.card),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: MediaQuery.sizeOf(context).width > 1200 ? 900 : 620,
                  ),
                  child: DataTable(
                    showCheckboxColumn: false,
                    headingRowHeight: 40,
                    dataRowMinHeight: 44,
                    dataRowMaxHeight: 56,
                    sortColumnIndex: _sortColumnIndex,
                    sortAscending: _sortAscending,
                    headingRowColor: WidgetStatePropertyAll(c.surfaceRaised),
                    dividerThickness: 1,
                    columns: [
                      for (var i = 0; i < widget.columns.length; i++)
                        DataColumn(
                          numeric: widget.columns[i].numeric,
                          onSort: widget.columns[i].sortValue == null
                              ? null
                              : (colIdx, asc) => setState(() {
                                    _sortColumnIndex = colIdx;
                                    _sortAscending = asc;
                                  }),
                          label: Text(
                            widget.columns[i].label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                    ],
                    rows: [
                      for (final item in pageItems)
                        DataRow(
                          onSelectChanged: widget.onRowTap != null
                              ? (_) => widget.onRowTap!(item)
                              : null,
                          cells: [
                            for (final col in widget.columns)
                              DataCell(col.cellBuilder(context, item)),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: CatalystSpacing.s12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${start + 1}–$end of ${sorted.length}',
              style: catalystMonoStyle(context, fontSize: 12, color: c.textMuted),
            ),
            Row(
              children: [
                CatalystButton(
                  label: 'Prev',
                  size: CatalystButtonSize.compact,
                  variant: CatalystButtonVariant.secondary,
                  icon: LucideIcons.chevronLeft,
                  onPressed: safePage > 0
                      ? () => setState(() => _page = safePage - 1)
                      : null,
                ),
                const SizedBox(width: CatalystSpacing.s8),
                Text(
                  '${safePage + 1} / $totalPages',
                  style: catalystMonoStyle(context, fontSize: 12, color: c.textSecondary),
                ),
                const SizedBox(width: CatalystSpacing.s8),
                CatalystButton(
                  label: 'Next',
                  size: CatalystButtonSize.compact,
                  variant: CatalystButtonVariant.secondary,
                  icon: LucideIcons.chevronRight,
                  onPressed: safePage < totalPages - 1
                      ? () => setState(() => _page = safePage + 1)
                      : null,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
