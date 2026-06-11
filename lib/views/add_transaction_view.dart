import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/category_controller.dart';
import '../controllers/transaction_controller.dart';
import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import '../core/utils/color_utils.dart';
import '../models/app_database.dart' as db;
import '../models/transaction_photo_draft.dart';
import 'widgets/app_menu_button.dart';
import 'widgets/async_error_view.dart';
import 'widgets/rounded_top_header.dart';
import 'widgets/account_selector_dialog.dart';
import '../core/design_system/app_dialog.dart';
import 'select_category_view.dart';
import 'calculator_view.dart';

class AddTransactionView extends StatefulWidget {
  const AddTransactionView({super.key});

  @override
  State<AddTransactionView> createState() => _AddTransactionViewState();
}

class _AddTransactionViewState extends State<AddTransactionView> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  bool _isExpense = true;
  DateTime _selectedDate = DateTime.now();
  String? _selectedAccountId;
  String? _selectedCategoryId;
  final Set<String> _selectedTagNames = <String>{};
  final List<TransactionPhotoDraft> _photos = <TransactionPhotoDraft>[];

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _openCalculator(String currencyCode) async {
    final double? initialValue = double.tryParse(
      _amountController.text.trim().replaceAll(',', '.'),
    );
    final double? result = await Navigator.of(context).push<double>(
      MaterialPageRoute<double>(
        builder: (_) => CalculatorView(
          currencyCode: currencyCode,
          initialValue: initialValue,
        ),
      ),
    );
    if (!mounted || result == null) {
      return;
    }
    _amountController.text = result == result.roundToDouble()
        ? result.toStringAsFixed(0)
        : result
              .toStringAsFixed(8)
              .replaceFirst(RegExp(r'0+$'), '')
              .replaceFirst(RegExp(r'\.$'), '');
    setState(() {});
  }

  Future<void> _submit(TransactionController controller) async {
    final double? amount = double.tryParse(
      _amountController.text.replaceAll(',', '.'),
    );
    if (amount == null || amount <= 0 || _selectedAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saisissez un montant et choisissez un compte.'),
        ),
      );
      return;
    }

    await controller.addTransaction(
      accountId: _selectedAccountId!,
      entryType: _isExpense ? 'expense' : 'income',
      amount: amount,
      entryDate: _selectedDate,
      categoryId: _selectedCategoryId,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      tagNames: _selectedTagNames,
      photos: _photos,
    );

    if (!mounted) {
      return;
    }
    if (!controller.lastSaveSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            controller.errorMessage ?? "Impossible d'ajouter la transaction.",
          ),
        ),
      );
      return;
    }
    Navigator.of(context).pop(true);
  }

  Future<void> _showAddTagDialog(List<db.EntryTag> existingTags) async {
    final TextEditingController controller = TextEditingController();
    final String? tagName = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AppDialog(
        title: 'Ajouter une balise',
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 32,
          textCapitalization: TextCapitalization.sentences,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Ex. Travail, Voyage, Important',
            hintStyle: TextStyle(color: Colors.white54),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white24),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF3DBE8A)),
            ),
          ),
          onSubmitted: (String value) =>
              Navigator.of(dialogContext).pop(value.trim()),
        ),
        actions: <Widget>[
          AppDialogAction(
            label: 'Annuler',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
          AppDialogAction(
            label: 'Ajouter',
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || tagName == null || tagName.isEmpty) {
      return;
    }
    final db.EntryTag? matchingTag = existingTags
        .where(
          (db.EntryTag tag) =>
              tag.name.trim().toLowerCase() == tagName.toLowerCase(),
        )
        .firstOrNull;
    setState(() => _selectedTagNames.add(matchingTag?.name ?? tagName));
  }

  Future<void> _choosePhotoSource() async {
    if (_photos.length >= 3) {
      return;
    }
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (BuildContext context) => SafeArea(
        child: Wrap(
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Galerie'),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Appareil photo'),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) {
      return;
    }

    try {
      final List<XFile> selectedFiles;
      if (source == ImageSource.gallery) {
        selectedFiles = await _imagePicker.pickMultiImage(
          imageQuality: 75,
          maxWidth: 1600,
          maxHeight: 1600,
          limit: 3 - _photos.length,
        );
      } else {
        final XFile? file = await _imagePicker.pickImage(
          source: source,
          imageQuality: 75,
          maxWidth: 1600,
          maxHeight: 1600,
        );
        selectedFiles = file == null ? <XFile>[] : <XFile>[file];
      }
      if (!mounted || selectedFiles.isEmpty) {
        return;
      }

      final List<TransactionPhotoDraft> drafts = <TransactionPhotoDraft>[];
      for (final XFile file in selectedFiles.take(3 - _photos.length)) {
        final bytes = await file.readAsBytes();
        if (bytes.lengthInBytes > 5 * 1024 * 1024) {
          continue;
        }
        drafts.add(
          TransactionPhotoDraft(
            bytes: bytes,
            fileName: file.name,
            mimeType: file.mimeType ?? _mimeTypeFromName(file.name),
          ),
        );
      }
      if (!mounted) {
        return;
      }
      setState(() => _photos.addAll(drafts));
      if (drafts.length != selectedFiles.length) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Certaines photos depassent la limite de 5 Mo.'),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible de charger la photo.')),
        );
      }
    }
  }

  static String _mimeTypeFromName(String name) {
    final String extension = name.split('.').last.toLowerCase();
    return switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'heic' || 'heif' => 'image/heic',
      _ => 'image/jpeg',
    };
  }

  db.Account? _resolveSelectedAccount(List<db.Account> accounts) {
    for (final db.Account account in accounts) {
      if (account.id == _selectedAccountId) {
        return account;
      }
    }
    return accounts.isEmpty ? null : accounts.first;
  }

  Future<void> _openCategoryPicker() async {
    final db.Category? selected = await Navigator.of(context).push<db.Category>(
      MaterialPageRoute(
        builder: (_) => SelectCategoryView(
          entryType: _isExpense ? 'expense' : 'income',
          selectedCategoryId: _selectedCategoryId,
        ),
      ),
    );
    if (mounted && selected != null) {
      setState(() => _selectedCategoryId = selected.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dependencies = AppScope.of(context);
    final TransactionController transactionController =
        dependencies.transactionController;
    final CategoryController categoryController =
        dependencies.categoryController;

    return ListenableBuilder(
      listenable: transactionController,
      builder: (BuildContext context, Widget? child) {
        return Scaffold(
          backgroundColor: const Color(0xFF171C0B),
          body: Column(
            children: <Widget>[
              RoundedTopHeader(
                title: 'Ajouter transactions',
                leading: AppBackIconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  color: Colors.white,
                ),
                backgroundColor: const Color(0xFF1C3224),
                bottomPadding: AppSpacing.sm,
                bottom: _TypeTabs(
                  isExpense: _isExpense,
                  onSelected: (bool isExpense) {
                    setState(() {
                      _isExpense = isExpense;
                      _selectedCategoryId = null;
                    });
                  },
                ),
              ),
              Expanded(
                child: StreamBuilder<List<db.Account>>(
                  stream: dependencies.accountController.watchAccounts(),
                  builder:
                      (
                        BuildContext context,
                        AsyncSnapshot<List<db.Account>> accountSnapshot,
                      ) {
                        if (accountSnapshot.hasError) {
                          return const AsyncErrorView(
                            message: 'Impossible de charger les comptes.',
                          );
                        }

                        final List<db.Account> accounts =
                            accountSnapshot.data ?? const <db.Account>[];
                        if (_selectedAccountId == null && accounts.isNotEmpty) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted && _selectedAccountId == null) {
                              setState(() {
                                _selectedAccountId = accounts.first.id;
                              });
                            }
                          });
                        }

                        return StreamBuilder<List<db.Category>>(
                          stream: categoryController.watchCategories(
                            _isExpense ? 'expense' : 'income',
                          ),
                          builder:
                              (
                                BuildContext context,
                                AsyncSnapshot<List<db.Category>>
                                categorySnapshot,
                              ) {
                                if (categorySnapshot.hasError) {
                                  return const AsyncErrorView(
                                    message:
                                        'Impossible de charger les categories.',
                                  );
                                }

                                final List<db.Category> categories =
                                    categorySnapshot.data ??
                                    const <db.Category>[];
                                final db.Account? selectedAccount =
                                    _resolveSelectedAccount(accounts);

                                return ListView(
                                  padding: const EdgeInsets.fromLTRB(
                                    AppSpacing.md,
                                    AppSpacing.lg,
                                    AppSpacing.md,
                                    128,
                                  ),
                                  children: <Widget>[
                                    _AmountCard(
                                      amountController: _amountController,
                                      selectedAccount: selectedAccount,
                                      accounts: accounts,
                                      selectedAccountId: _selectedAccountId,
                                      onAccountChanged: (String? value) {
                                        setState(
                                          () => _selectedAccountId = value,
                                        );
                                      },
                                      onCalculatorPressed: () =>
                                          _openCalculator(
                                            selectedAccount?.currencyCode ??
                                                'MAD',
                                          ),
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                    Text(
                                      'Catégorie',
                                      style: AppTextStyles.titleSmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    if (categories.isEmpty)
                                      _EmptyCategoryPanel(
                                        onCreate: _openCategoryPicker,
                                      )
                                    else
                                      _CategoryQuickGrid(
                                        categories: categories,
                                        selectedCategoryId: _selectedCategoryId,
                                        onSelected: (String categoryId) {
                                          setState(
                                            () => _selectedCategoryId =
                                                categoryId,
                                          );
                                        },
                                        onMore: _openCategoryPicker,
                                      ),
                                    const SizedBox(height: AppSpacing.lg),
                                    Text(
                                      'Date',
                                      style: AppTextStyles.titleSmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    _QuickDateSelector(
                                      selectedDate: _selectedDate,
                                      onSelectDate: (DateTime date) {
                                        setState(() => _selectedDate = date);
                                      },
                                      onPickDate: _pickDate,
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                    Text(
                                      'Commentaire',
                                      style: AppTextStyles.titleSmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    _CommentCard(
                                      controller: _noteController,
                                      onChanged: (_) => setState(() {}),
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                    Text(
                                      'Balises',
                                      style: AppTextStyles.titleSmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    StreamBuilder<List<db.EntryTag>>(
                                      stream: transactionController.watchTags(),
                                      builder:
                                          (
                                            BuildContext context,
                                            AsyncSnapshot<List<db.EntryTag>>
                                            snapshot,
                                          ) {
                                            final List<db.EntryTag> tags =
                                                snapshot.data ??
                                                const <db.EntryTag>[];
                                            return Wrap(
                                              spacing: AppSpacing.xs,
                                              runSpacing: AppSpacing.xs,
                                              children: <Widget>[
                                                _AddTagChip(
                                                  onPressed: () =>
                                                      _showAddTagDialog(tags),
                                                ),
                                                for (final db.EntryTag tag
                                                    in tags)
                                                  FilterChip(
                                                    label: Text(tag.name),
                                                    selected: _selectedTagNames
                                                        .contains(tag.name),
                                                    onSelected:
                                                        (bool selected) {
                                                          setState(() {
                                                            if (selected) {
                                                              _selectedTagNames
                                                                  .add(
                                                                    tag.name,
                                                                  );
                                                            } else {
                                                              _selectedTagNames
                                                                  .remove(
                                                                    tag.name,
                                                                  );
                                                            }
                                                          });
                                                        },
                                                  ),
                                                for (final String tagName
                                                    in _selectedTagNames.where(
                                                      (String name) =>
                                                          !tags.any(
                                                            (db.EntryTag tag) =>
                                                                tag.name ==
                                                                name,
                                                          ),
                                                    ))
                                                  InputChip(
                                                    label: Text(tagName),
                                                    selected: true,
                                                    onDeleted: () => setState(
                                                      () => _selectedTagNames
                                                          .remove(tagName),
                                                    ),
                                                  ),
                                              ],
                                            );
                                          },
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                    Text(
                                      'Photo',
                                      style: AppTextStyles.titleSmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    LayoutBuilder(
                                      builder:
                                          (
                                            BuildContext context,
                                            BoxConstraints constraints,
                                          ) {
                                            final double itemWidth =
                                                (constraints.maxWidth -
                                                    (2 * AppSpacing.sm)) /
                                                3;
                                            return Wrap(
                                              spacing: AppSpacing.sm,
                                              runSpacing: AppSpacing.sm,
                                              children: <Widget>[
                                                for (
                                                  int index = 0;
                                                  index < _photos.length;
                                                  index++
                                                )
                                                  _PhotoPreview(
                                                    photo: _photos[index],
                                                    width: itemWidth,
                                                    onRemove: () => setState(
                                                      () => _photos.removeAt(
                                                        index,
                                                      ),
                                                    ),
                                                  ),
                                                if (_photos.length < 3)
                                                  _PhotoAddButton(
                                                    width: itemWidth,
                                                    onPressed:
                                                        _choosePhotoSource,
                                                  ),
                                              ],
                                            );
                                          },
                                    ),
                                    if (transactionController.errorMessage !=
                                        null) ...<Widget>[
                                      const SizedBox(height: AppSpacing.lg),
                                      _MutedPanel(
                                        message:
                                            transactionController.errorMessage!,
                                        accentColor: const Color(0xFFF06B6B),
                                      ),
                                    ],
                                  ],
                                );
                              },
                        );
                      },
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.lg,
              ),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.buttonDarkText,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                  textStyle: AppTextStyles.headline.copyWith(fontSize: 18),
                ),
                onPressed: transactionController.isLoading
                    ? null
                    : () => _submit(transactionController),
                child: transactionController.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Ajouter'),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TypeTabs extends StatelessWidget {
  const _TypeTabs({required this.isExpense, required this.onSelected});

  final bool isExpense;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _TabButton(
            label: 'DEPENSES',
            isSelected: isExpense,
            onTap: () => onSelected(true),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _TabButton(
            label: 'REVENUS',
            isSelected: !isExpense,
            onTap: () => onSelected(false),
          ),
        ),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? Colors.white : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.titleSmall.copyWith(
            color: isSelected ? Colors.white : const Color(0xFF8BA391),
          ),
        ),
      ),
    );
  }
}

class _AmountCard extends StatelessWidget {
  const _AmountCard({
    required this.amountController,
    required this.selectedAccount,
    required this.accounts,
    required this.selectedAccountId,
    required this.onAccountChanged,
    required this.onCalculatorPressed,
  });

  final TextEditingController amountController;
  final db.Account? selectedAccount;
  final List<db.Account> accounts;
  final String? selectedAccountId;
  final ValueChanged<String?> onAccountChanged;
  final VoidCallback onCalculatorPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: const Color(0xFF1C2212),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Compte',
            style: AppTextStyles.titleSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          GestureDetector(
            onTap: () async {
              final String? newAccountId = await showDialog<String>(
                context: context,
                builder: (_) => AccountSelectorDialog(
                  accounts: accounts,
                  selectedAccountId: selectedAccountId,
                ),
              );
              if (newAccountId != null) {
                onAccountChanged(newAccountId);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF171C0B),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      selectedAccount != null
                          ? '${selectedAccount!.name} • ${selectedAccount!.balance.toStringAsFixed(2)} ${selectedAccount!.currencyCode}'
                          : 'Choisir un compte',
                      style: AppTextStyles.body.copyWith(
                        color: selectedAccount != null
                            ? Colors.white
                            : Colors.white54,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Colors.white70),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Montant',
                  style: AppTextStyles.titleSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Ouvrir la calculatrice',
                onPressed: onCalculatorPressed,
                icon: const Icon(
                  Icons.calculate_outlined,
                  color: AppColors.secondary,
                  size: 26,
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.display.copyWith(
                    color: Colors.white,
                    fontSize: 46,
                  ),
                  decoration: InputDecoration(
                    hintText: '0.00',
                    hintStyle: AppTextStyles.display.copyWith(
                      color: Colors.white30,
                      fontSize: 46,
                    ),
                    enabledBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white24),
                    ),
                    focusedBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: AppColors.secondary),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(
                  selectedAccount?.currencyCode ?? 'MAD',
                  style: AppTextStyles.headline.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final db.Category category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = AppColorUtils.fromHex(category.colorHex);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Colors.white : Colors.white12,
                width: isSelected ? 2.5 : 1,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: color.withValues(alpha: isSelected ? 0.32 : 0.16),
                  blurRadius: isSelected ? 14 : 8,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Icon(
              _categoryIcon(category.iconName),
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            category.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(
              color: Colors.white,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 11,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryQuickGrid extends StatelessWidget {
  const _CategoryQuickGrid({
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelected,
    required this.onMore,
  });

  final List<db.Category> categories;
  final String? selectedCategoryId;
  final ValueChanged<String> onSelected;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final List<db.Category> visibleCategories = categories.take(7).toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1C2212),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white12),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 8,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisExtent: 88,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemBuilder: (BuildContext context, int index) {
          if (index == 7) {
            return _MoreCategoriesTile(onTap: onMore);
          }
          if (index >= visibleCategories.length) {
            return const SizedBox.shrink();
          }
          final db.Category category = visibleCategories[index];
          return _CategoryTile(
            category: category,
            isSelected: category.id == selectedCategoryId,
            onTap: () => onSelected(category.id),
          );
        },
      ),
    );
  }
}

class _MoreCategoriesTile extends StatelessWidget {
  const _MoreCategoriesTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFF344139),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.secondary, width: 1.5),
            ),
            child: const Icon(
              Icons.more_horiz_rounded,
              color: AppColors.secondary,
              size: 28,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Toutes',
            style: AppTextStyles.bodySmall.copyWith(
              color: Colors.white,
              fontSize: 11,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCategoryPanel extends StatelessWidget {
  const _EmptyCategoryPanel({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: const Color(0xFF1C2212),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: <Widget>[
          const Expanded(
            child: Text(
              'Aucune catégorie disponible.',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          IconButton.filled(
            tooltip: 'Créer une catégorie',
            onPressed: onCreate,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}

class _QuickDateSelector extends StatelessWidget {
  const _QuickDateSelector({
    required this.selectedDate,
    required this.onSelectDate,
    required this.onPickDate,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDate;
  final Future<void> Function() onPickDate;

  @override
  Widget build(BuildContext context) {
    final DateTime today = _dateOnly(DateTime.now());
    final List<_QuickDateOption> options = <_QuickDateOption>[
      _QuickDateOption(
        date: today,
        title: _formatDate(today),
        subtitle: 'aujourd’hui',
      ),
      _QuickDateOption(
        date: today.subtract(const Duration(days: 1)),
        title: _formatDate(today.subtract(const Duration(days: 1))),
        subtitle: 'hier',
      ),
      _QuickDateOption(
        date: today.subtract(const Duration(days: 2)),
        title: _formatDate(today.subtract(const Duration(days: 2))),
        subtitle: 'il y a 2 jours',
      ),
    ];

    final bool hasQuickMatch = options.any(
      (_QuickDateOption option) => _isSameDay(option.date, selectedDate),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          if (!hasQuickMatch) ...<Widget>[
            _DateChip(
              title: _formatDate(selectedDate),
              subtitle: 'selectionnee',
              isSelected: true,
              onTap: null,
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          for (final _QuickDateOption option in options) ...<Widget>[
            _DateChip(
              title: option.title,
              subtitle: option.subtitle,
              isSelected: _isSameDay(option.date, selectedDate),
              onTap: () => onSelectDate(option.date),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          IconButton(
            onPressed: onPickDate,
            icon: const Icon(
              Icons.calendar_month_outlined,
              color: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF429472) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.white12,
          ),
        ),
        child: Column(
          children: <Widget>[
            Text(
              title,
              style: AppTextStyles.bodySmall.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              style: AppTextStyles.bodySmall.copyWith(
                color: isSelected ? Colors.white : Colors.white60,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentCard extends StatelessWidget {
  const _CommentCard({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: const Color(0xFF1C2212),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: controller,
            onChanged: onChanged,
            maxLines: 4,
            maxLength: 4096,
            style: AppTextStyles.body.copyWith(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Commentaire',
              hintStyle: AppTextStyles.body.copyWith(color: Colors.white38),
              border: InputBorder.none,
              counterText: '${controller.text.length}/4096',
              counterStyle: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTagChip extends StatelessWidget {
  const _AddTagChip({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(Icons.add_rounded, size: 18),
      label: const Text('Ajouter balise'),
      onPressed: onPressed,
      side: const BorderSide(color: Color(0xFF429472)),
      backgroundColor: Colors.transparent,
      labelStyle: AppTextStyles.bodySmall.copyWith(
        color: const Color(0xFF69C59F),
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _PhotoAddButton extends StatelessWidget {
  const _PhotoAddButton({required this.width, required this.onPressed});

  final double width;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 96,
      child: Material(
        color: const Color(0xFF6A7D72),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(18),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 34),
        ),
      ),
    );
  }
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({
    required this.photo,
    required this.width,
    required this.onRemove,
  });

  final TransactionPhotoDraft photo;
  final double width;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 96,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.memory(photo.bytes, fit: BoxFit.cover),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton.filled(
              visualDensity: VisualDensity.compact,
              tooltip: 'Retirer la photo',
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

class _MutedPanel extends StatelessWidget {
  const _MutedPanel({
    required this.message,
    this.accentColor = AppColors.secondary,
  });

  final String message;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accentColor.withValues(alpha: 0.18)),
      ),
      child: Text(
        message,
        style: AppTextStyles.bodySmall.copyWith(color: Colors.white70),
      ),
    );
  }
}

class _QuickDateOption {
  const _QuickDateOption({
    required this.date,
    required this.title,
    required this.subtitle,
  });

  final DateTime date;
  final String title;
  final String subtitle;
}

DateTime _dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

bool _isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String _formatDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}';
}

IconData _categoryIcon(String? iconName) {
  switch (iconName?.toLowerCase()) {
    case 'restaurant':
    case 'local_cafe':
      return Icons.restaurant_rounded;
    case 'directions_car':
      return Icons.directions_car_rounded;
    case 'home':
      return Icons.home_rounded;
    case 'sports_esports':
      return Icons.sports_esports_rounded;
    case 'favorite':
      return Icons.favorite_rounded;
    case 'shopping_bag':
      return Icons.shopping_bag_rounded;
    case 'school':
      return Icons.school_rounded;
    case 'receipt_long':
      return Icons.receipt_long_rounded;
    case 'account_balance':
      return Icons.account_balance_rounded;
    case 'computer':
      return Icons.computer_rounded;
    case 'card_giftcard':
      return Icons.card_giftcard_rounded;
    case 'trending_up':
      return Icons.trending_up_rounded;
    default:
      return Icons.category_rounded;
  }
}
