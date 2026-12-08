import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/motion_widgets.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/app_models.dart';
import '../../../data/state/app_state.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key});

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  static const int _pageSize = 6;

  final TextEditingController _searchController = TextEditingController();
  InvoiceStatus? _statusFilter;
  String _query = '';
  int _visibleLimit = _pageSize;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  (String, StatusTone) _statusMeta(AppLocalizations l10n, InvoiceStatus status) {
    return switch (status) {
      InvoiceStatus.paid => (l10n.invoicesStatusPaid, StatusTone.success),
      InvoiceStatus.unpaid => (l10n.invoicesStatusUnpaid, StatusTone.warning),
      InvoiceStatus.refunded => (l10n.invoicesStatusRefunded, StatusTone.neutral),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
    final theme = Theme.of(context);
    final state = context.watch<AppState>();

    final filtered = state.invoices.where((inv) {
      if (_statusFilter != null && inv.status != _statusFilter) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        return inv.number.toLowerCase().contains(q) || inv.carLabel.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final visible = filtered.take(_visibleLimit).toList();
    final remaining = filtered.length - visible.length;

    return AutoHideTopBarScaffold(
      topBarBuilder: (context, isScrolled) => AppTopBar(
        variant: AppTopBarVariant.detail,
        title: l10n.invoicesTitle,
        isScrolled: isScrolled,
        backSemanticLabel: l10n.commonBack,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.outerPadding,
              AppSpacing.cardPadding,
              AppSpacing.outerPadding,
              AppSpacing.headingToContent,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SearchBar(
                  controller: _searchController,
                  hintText: l10n.invoicesSearchHint,
                  leading: const Padding(
                    padding: EdgeInsetsDirectional.only(start: AppSpacing.microGap),
                    child: Icon(Icons.search_rounded, size: AppIconSize.md, color: AppColors.textMuted),
                  ),
                  trailing: _query.isNotEmpty
                      ? [
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: AppIconSize.md),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _query = '';
                                _visibleLimit = _pageSize;
                              });
                            },
                          ),
                        ]
                      : null,
                  onChanged: (v) => setState(() {
                    _query = v;
                    _visibleLimit = _pageSize;
                  }),
                ),
                const SizedBox(height: AppSpacing.headingToContent),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final st in [null, ...InvoiceStatus.values])
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: AppSpacing.elementGap),
                          child: ChoiceChip(
                            label: Text(st == null ? l10n.commonAll : _statusMeta(l10n, st).$1),
                            selected: _statusFilter == st,
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _statusFilter = st;
                                _visibleLimit = _pageSize;
                              });
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SkeletonCrossFade(
              skeleton: ListView(
                padding: const EdgeInsetsDirectional.all(AppSpacing.outerPadding),
                children: const [
                  SkeletonBox(height: 96, radius: AppRadius.lg),
                  SizedBox(height: AppSpacing.headingToContent),
                  SkeletonBox(height: 96, radius: AppRadius.lg),
                  SizedBox(height: AppSpacing.headingToContent),
                  SkeletonBox(height: 96, radius: AppRadius.lg),
                ],
              ),
              child: filtered.isEmpty
                  ? EmptyStateView(
                      icon: Icons.receipt_long_outlined,
                      message: l10n.invoicesEmptyTitle,
                      actionLabel: l10n.invoicesEmptyAction,
                      onAction: () {
                        _searchController.clear();
                        setState(() {
                          _query = '';
                          _statusFilter = null;
                          _visibleLimit = _pageSize;
                        });
                      },
                    )
                  : ListView.separated(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.outerPadding,
                        0,
                        AppSpacing.outerPadding,
                        AppSpacing.sectionGap,
                      ),
                      itemCount: visible.length + (remaining > 0 ? 1 : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.headingToContent),
                      itemBuilder: (context, index) {
                        if (index == visible.length) {
                          return AppSecondaryButton(
                            label: isAr
                                ? 'عرض المزيد ($remaining متبقي)'
                                : 'Load more ($remaining left)',
                            icon: Icons.expand_more_rounded,
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              setState(() => _visibleLimit += _pageSize);
                            },
                          );
                        }

                        final inv = visible[index];
                        final (statusLabel, tone) = _statusMeta(l10n, inv.status);
                        final typeLabel = inv.type == InvoiceType.service
                            ? l10n.invoicesTypeService
                            : l10n.invoicesTypeShop;

                        return StaggeredEntrance(
                          index: index,
                          child: AppCard(
                            onTap: () => context.push('/invoices/${inv.id}'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        inv.number,
                                        style: AppTheme.tabular(theme.textTheme.titleSmall),
                                      ),
                                    ),
                                    StatusChip(label: statusLabel, tone: tone),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.tinyGap),
                                Text(
                                  '$typeLabel • ${inv.carLabel}',
                                  style: theme.textTheme.bodySmall,
                                ),
                                const SizedBox(height: AppSpacing.headingToContent),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        AppFormatters.dateShort(inv.date, lang),
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ),
                                    Text(
                                      AppFormatters.price(inv.total, lang),
                                      style: AppTheme.tabular(theme.textTheme.titleMedium),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
