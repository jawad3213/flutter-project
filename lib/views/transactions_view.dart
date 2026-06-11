import 'package:flutter/material.dart';

import '../controllers/transaction_controller.dart';
import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import '../models/app_database.dart';
import 'widgets/app_drawer.dart';
import 'widgets/async_error_view.dart';
import 'widgets/app_menu_button.dart';
import 'widgets/rounded_top_header.dart';

class TransactionsView extends StatefulWidget {
  const TransactionsView({super.key});

  @override
  State<TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<TransactionsView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  DateTime _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);
  String _query = '';

  DateTime get _monthEnd =>
      DateTime(_visibleMonth.year, _visibleMonth.month + 1);

  void _moveMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final TransactionController controller = AppScope.of(
      context,
    ).transactionController;

    return Scaffold(
      key: _scaffoldKey,
      drawer: const AppDrawer(selectedItem: 'Transactions'),
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed('/add-transaction'),
        child: const Icon(Icons.add_rounded),
      ),
      body: Column(
        children: <Widget>[
          RoundedTopHeader(
            title: 'Transactions',
            leading: AppMenuButton(
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              color: Colors.white,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              0,
            ),
            child: TextField(
              onChanged: (String value) {
                setState(() => _query = value.trim().toLowerCase());
              },
              decoration: const InputDecoration(
                hintText: 'Rechercher une transaction',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: <Widget>[
                IconButton(
                  onPressed: () => _moveMonth(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    '${_monthName(_visibleMonth.month)} ${_visibleMonth.year}',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headline.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _moveMonth(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<FinancialEntry>>(
              stream: controller.watchAllEntries(),
              builder:
                  (
                    BuildContext context,
                    AsyncSnapshot<List<FinancialEntry>> snapshot,
                  ) {
                    if (snapshot.hasError) {
                      return const AsyncErrorView(
                        message: 'Impossible de charger les transactions.',
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final List<FinancialEntry> entries =
                        (snapshot.data ?? const <FinancialEntry>[]).where((
                          FinancialEntry entry,
                        ) {
                          final bool inMonth =
                              !entry.entryDate.isBefore(_visibleMonth) &&
                              entry.entryDate.isBefore(_monthEnd);
                          final bool matchesQuery =
                              _query.isEmpty ||
                              (entry.note ?? '').toLowerCase().contains(
                                _query,
                              ) ||
                              entry.amount.toString().contains(_query);
                          return inMonth && matchesQuery;
                        }).toList()..sort(
                          (FinancialEntry a, FinancialEntry b) =>
                              b.entryDate.compareTo(a.entryDate),
                        );

                    if (entries.isEmpty) {
                      return const _EmptyTransactions();
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.md,
                        100,
                      ),
                      itemCount: entries.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (BuildContext context, int index) {
                        final FinancialEntry entry = entries[index];
                        return Dismissible(
                          key: ValueKey<String>(entry.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(
                              right: AppSpacing.lg,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.shade700,
                              borderRadius: AppRadii.large,
                            ),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.white,
                            ),
                          ),
                          confirmDismiss: (_) async {
                            final bool deleted = await controller
                                .deleteTransaction(entry.id);
                            if (!deleted && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    controller.errorMessage ??
                                        'Impossible de supprimer la transaction.',
                                  ),
                                ),
                              );
                            }
                            return deleted;
                          },
                          child: _TransactionCard(
                            entry: entry,
                            onTap: () => _showTransactionDetails(
                              context,
                              controller,
                              entry,
                            ),
                          ),
                        );
                      },
                    );
                  },
            ),
          ),
        ],
      ),
    );
  }

  static String _monthName(int month) {
    const List<String> names = <String>[
      'Janvier',
      'Fevrier',
      'Mars',
      'Avril',
      'Mai',
      'Juin',
      'Juillet',
      'Aout',
      'Septembre',
      'Octobre',
      'Novembre',
      'Decembre',
    ];
    return names[month - 1];
  }

  Future<void> _showTransactionDetails(
    BuildContext context,
    TransactionController controller,
    FinancialEntry entry,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (BuildContext context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.58,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        builder: (BuildContext context, ScrollController scrollController) {
          return ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: <Widget>[
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outline,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                entry.note?.isNotEmpty == true
                    ? entry.note!
                    : entry.entryType == 'expense'
                    ? 'Depense'
                    : 'Revenu',
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Balises',
                style: AppTextStyles.titleSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              StreamBuilder<List<EntryTag>>(
                stream: controller.watchTagsForEntry(entry.id),
                builder:
                    (
                      BuildContext context,
                      AsyncSnapshot<List<EntryTag>> snapshot,
                    ) {
                      final List<EntryTag> tags =
                          snapshot.data ?? const <EntryTag>[];
                      if (tags.isEmpty) {
                        return const Text('Aucune balise');
                      }
                      return Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: tags
                            .map((EntryTag tag) => Chip(label: Text(tag.name)))
                            .toList(),
                      );
                    },
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Photos',
                style: AppTextStyles.titleSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              StreamBuilder<List<EntryAttachment>>(
                stream: controller.watchAttachments(entry.id),
                builder:
                    (
                      BuildContext context,
                      AsyncSnapshot<List<EntryAttachment>> snapshot,
                    ) {
                      final List<EntryAttachment> attachments =
                          snapshot.data ?? const <EntryAttachment>[];
                      if (attachments.isEmpty) {
                        return const Text('Aucune photo');
                      }
                      return LayoutBuilder(
                        builder:
                            (BuildContext context, BoxConstraints constraints) {
                              final int columns = constraints.maxWidth >= 600
                                  ? 3
                                  : 2;
                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: attachments.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: columns,
                                      mainAxisSpacing: AppSpacing.sm,
                                      crossAxisSpacing: AppSpacing.sm,
                                    ),
                                itemBuilder: (BuildContext context, int index) {
                                  final EntryAttachment attachment =
                                      attachments[index];
                                  final content = attachment.content;
                                  if (content == null) {
                                    return const _MissingPhoto();
                                  }
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(18),
                                    child: Image.memory(
                                      content,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          const _MissingPhoto(),
                                    ),
                                  );
                                },
                              );
                            },
                      );
                    },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Aucune transaction pour cette periode',
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.entry, required this.onTap});

  final FinancialEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isExpense = entry.entryType == 'expense';
    final Color color = isExpense ? Colors.redAccent : AppColors.secondary;

    return Material(
      color: AppColors.surfaceHighest,
      borderRadius: AppRadii.large,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.large,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.16),
                child: Icon(
                  isExpense
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  color: color,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      entry.note?.isNotEmpty == true
                          ? entry.note!
                          : isExpense
                          ? 'Depense'
                          : 'Revenu',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${entry.entryDate.day.toString().padLeft(2, '0')}/'
                      '${entry.entryDate.month.toString().padLeft(2, '0')}/'
                      '${entry.entryDate.year}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${isExpense ? '-' : '+'}${entry.amount.toStringAsFixed(2)}',
                style: AppTextStyles.headline.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissingPhoto extends StatelessWidget {
  const _MissingPhoto();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surfaceHighest,
      child: Center(
        child: Icon(Icons.broken_image_outlined, color: AppColors.textMuted),
      ),
    );
  }
}
