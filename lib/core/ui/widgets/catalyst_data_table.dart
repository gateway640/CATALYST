import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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

/// FinScope-style responsive data table with uppercase headers, 1px dividers,
/// tabular pagination, and clean phone card fallback.
class CatalystDataTable<T> extends StatefulWidget {
  const CatalystDataTable({
    required this.items,
    required this.columns,
    required this.mobileCardBuilder,
    this.onRowTap,
    this.pageSize = 10,
    this.emptyTitle = 'No records found',
    this.emptyMessage = 'Adjust your filters or add a new record.',
    this.embedded = false,
    super.key,
  });

  final List<T> items;
  final List<CatalystColumn<T>> columns;
  final Widget Function(BuildContext context, T item) mobileCardBuilder;
  final ValueChanged<T>? onRowTap;
  final int pageSize;
  final String emptyTitle;
  final String emptyMessage;
  final bool embedded;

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

    Widget wrapSurface(Widget tableChild) => widget.embedded
        ? tableChild
        : CatalystCard(padding: EdgeInsets.zero, child: tableChild);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isPhone)
          wrapSurface(
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: pageItems.length,
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
              itemBuilder: (ctx, i) {
                final item = pageItems[i];
                return InkWell(
                  onTap: widget.onRowTap != null
                      ? () => widget.onRowTap!(item)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(CatalystSpacing.s16),
                    child: widget.mobileCardBuilder(ctx, item),
                  ),
                );
              },
            ),
          )
        else
          wrapSurface(
            ClipRRect(
              borderRadius: BorderRadius.circular(
                  widget.embedded ? 0 : CatalystRadius.card),
              child: LayoutBuilder(
                builder: (ctx, constraints) => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: constraints.maxWidth > 0
                          ? constraints.maxWidth
                          : 720,
                    ),
                    child: DataTable(
                      showCheckboxColumn: false,
                      headingRowHeight: widget.embedded ? 36 : 40,
                      dataRowMinHeight: widget.embedded ? 46 : 50,
                      dataRowMaxHeight: widget.embedded ? 52 : 58,
                      sortColumnIndex: _sortColumnIndex,
                      sortAscending: _sortAscending,
                      headingRowColor: WidgetStatePropertyAll(
                        widget.embedded
                            ? const Color(0xFFF3F7FF)
                            : const Color(0xFFEFF5FF),
                      ),
                      dividerThickness: 1,
                      horizontalMargin: widget.embedded ? 12 : 20,
                      columnSpacing: widget.embedded ? 20 : 24,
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
                              widget.columns[i].label.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                                color: _sortColumnIndex == i
                                    ? c.accent
                                    : const Color(0xFF475569),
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
          ),
        if (!widget.embedded || totalPages > 1) ...[
          const SizedBox(height: CatalystSpacing.s12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Showing ${start + 1}–$end of ${sorted.length}',
                style: TextStyle(
                  fontSize: 12.5,
                  color: c.textMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Row(
                children: [
                  CatalystButton(
                    label: 'Previous',
                    size: CatalystButtonSize.compact,
                    variant: CatalystButtonVariant.secondary,
                    icon: LucideIcons.chevronLeft,
                    onPressed: safePage > 0
                        ? () => setState(() => _page = safePage - 1)
                        : null,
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
      ],
    );
  }
}
