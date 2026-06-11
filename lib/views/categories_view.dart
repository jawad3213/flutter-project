import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../controllers/category_controller.dart';
import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import 'widgets/app_menu_button.dart';
import 'widgets/rounded_top_header.dart';
import 'widgets/app_drawer.dart';

class CategoriesView extends StatefulWidget {
  const CategoriesView({
    super.key,
    this.initialEntryType,
    this.popAfterCreate = false,
  });

  final String? initialEntryType;
  final bool popAfterCreate;

  @override
  State<CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<CategoriesView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _plannedAmountController =
      TextEditingController();

  bool _isExpense = true;
  int _selectedIconIndex = 7;
  int _selectedColorIndex = 4;

  static const List<_CategoryIconOption> _categoryIcons = <_CategoryIconOption>[
    _CategoryIconOption(
      'Sante',
      'favorite',
      Icons.favorite_rounded,
      Color(0xFFE65A59),
    ),
    _CategoryIconOption(
      'Loisirs',
      'sports_esports',
      Icons.sports_esports_rounded,
      Color(0xFFE89A47),
    ),
    _CategoryIconOption(
      'Maison',
      'home',
      Icons.home_rounded,
      Color(0xFFF0BE47),
    ),
    _CategoryIconOption(
      'Cafe',
      'local_cafe',
      Icons.local_cafe_rounded,
      Color(0xFFB5B334),
    ),
    _CategoryIconOption(
      'Enseignement',
      'school',
      Icons.school_rounded,
      Color(0xFF79BE94),
    ),
    _CategoryIconOption(
      'Courses',
      'shopping_bag',
      Icons.shopping_cart_rounded,
      Color(0xFF69B2AB),
    ),
    _CategoryIconOption(
      'Transport',
      'directions_car',
      Icons.directions_car_rounded,
      Color(0xFF66727B),
    ),
    _CategoryIconOption(
      'Cadeaux',
      'card_giftcard',
      Icons.card_giftcard_rounded,
      Color(0xFF34B39C),
    ),
  ];

  static const List<Color> _categoryColors = <Color>[
    Color(0xFFFF5A4F),
    Color(0xFF57D56D),
    Color(0xFF2D8DFF),
    Color(0xFFF5C645),
    Color(0xFFE96096),
    Color(0xFF8A948E),
    Color(0xFF60D4FF),
    Color(0xFF7C8F86),
  ];

  @override
  void initState() {
    super.initState();
    _isExpense = widget.initialEntryType != 'income';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _plannedAmountController.dispose();
    super.dispose();
  }

  bool get _canSubmit => _nameController.text.trim().isNotEmpty;

  Future<void> _submit() async {
    final CategoryController controller = AppScope.of(
      context,
    ).categoryController;
    final _CategoryIconOption icon = _categoryIcons[_selectedIconIndex];
    final Color color = _categoryColors[_selectedColorIndex];
    final double? plannedAmount = _isExpense
        ? double.tryParse(
            _plannedAmountController.text.trim().replaceAll(',', '.'),
          )
        : null;
    if (_isExpense &&
        _plannedAmountController.text.trim().isNotEmpty &&
        plannedAmount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saisissez un montant prevu valide.')),
      );
      return;
    }

    await controller.createCategory(
      name: _nameController.text.trim(),
      entryType: _isExpense ? 'expense' : 'income',
      iconName: icon.iconName,
      colorHex: color
          .toARGB32()
          .toRadixString(16)
          .padLeft(8, '0')
          .toUpperCase(),
      plannedAmount: plannedAmount,
    );

    if (!mounted) {
      return;
    }
    if (controller.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(controller.errorMessage!)));
      return;
    }

    _nameController.clear();
    _plannedAmountController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Categorie ajoutee avec succes.')),
    );
    if (widget.popAfterCreate) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const AppDrawer(selectedItem: 'Categories'),
      backgroundColor: const Color(0xFF1A1E12),
      body: Column(
        children: <Widget>[
          RoundedTopHeader(
            title: 'Creer categorie',
            leading: widget.popAfterCreate
                ? AppBackIconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    color: Colors.white,
                  )
                : AppMenuButton(
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                    color: Colors.white,
                  ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.md,
                32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _CategoryNameField(
                    controller: _nameController,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 32),
                  _TypeToggle(
                    isExpense: _isExpense,
                    onChanged: (bool value) {
                      setState(() {
                        _isExpense = value;
                      });
                    },
                  ),
                  const SizedBox(height: 32),
                  if (_isExpense) ...<Widget>[
                    _PlannedExpenseSection(
                      controller: _plannedAmountController,
                    ),
                    const SizedBox(height: 32),
                  ],
                  _SectionLabel(label: 'Icones'),
                  const SizedBox(height: AppSpacing.md),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _categoryIcons.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 24,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.78,
                        ),
                    itemBuilder: (BuildContext context, int index) {
                      final bool isSelected = index == _selectedIconIndex;
                      return _IconChoice(
                        option: _categoryIcons[index],
                        isSelected: isSelected,
                        onTap: () {
                          setState(() {
                            _selectedIconIndex = index;
                          });
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                  _SectionLabel(label: 'Couleur'),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: List<Widget>.generate(_categoryColors.length, (
                      int index,
                    ) {
                      final bool isSelected = index == _selectedColorIndex;
                      final bool isAdd = index == _categoryColors.length - 1;
                      return _ColorChoice(
                        color: _categoryColors[index],
                        isSelected: isSelected,
                        isAdd: isAdd,
                        onTap: () {
                          setState(() {
                            _selectedColorIndex = index;
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 40),
                  Center(
                    child: SizedBox(
                      width: 280,
                      height: 56,
                      child: FilledButton(
                        onPressed: _canSubmit ? _submit : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF9C7B16),
                          disabledBackgroundColor: const Color(
                            0xFF8D731F,
                          ).withValues(alpha: 0.7),
                          foregroundColor: Colors.white,
                          disabledForegroundColor: Colors.white.withValues(
                            alpha: 0.42,
                          ),
                        ),
                        child: Text(
                          'Ajouter',
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryNameField extends StatelessWidget {
  const _CategoryNameField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: Color(0xFF7B8E84),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            CupertinoIcons.doc_text,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            style: AppTextStyles.body.copyWith(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Nom de la categorie',
              hintStyle: AppTextStyles.body.copyWith(
                color: Colors.white.withValues(alpha: 0.34),
              ),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF4CD6A1), width: 2),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF4CD6A1), width: 2),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.only(bottom: AppSpacing.xs),
            ),
          ),
        ),
      ],
    );
  }
}

class _TypeToggle extends StatelessWidget {
  const _TypeToggle({required this.isExpense, required this.onChanged});

  final bool isExpense;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        _RadioOption(
          label: 'Depenses',
          selected: isExpense,
          onTap: () => onChanged(true),
        ),
        const SizedBox(width: 28),
        _RadioOption(
          label: 'Revenus',
          selected: !isExpense,
          onTap: () => onChanged(false),
        ),
      ],
    );
  }
}

class _RadioOption extends StatelessWidget {
  const _RadioOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.pill,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: <Widget>[
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? const Color(0xFF4CD6A1)
                      : Colors.white.withValues(alpha: 0.55),
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF4CD6A1),
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              label,
              style: AppTextStyles.body.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlannedExpenseSection extends StatelessWidget {
  const _PlannedExpenseSection({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _SectionLabel(label: 'Depenses prevues'),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: AppTextStyles.body.copyWith(color: Colors.white),
          decoration: InputDecoration(
            hintText: '0.00',
            hintStyle: AppTextStyles.body.copyWith(
              color: Colors.white.withValues(alpha: 0.34),
            ),
            suffixText: 'par mois',
            suffixStyle: AppTextStyles.bodySmall.copyWith(
              color: Colors.white.withValues(alpha: 0.65),
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF4CD6A1), width: 2),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF4CD6A1), width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTextStyles.bodySmall.copyWith(
        color: Colors.white.withValues(alpha: 0.5),
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final _CategoryIconOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 180),
        scale: isSelected ? 1.02 : 1,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: option.color,
                border: isSelected
                    ? Border.all(color: Colors.white, width: 2.6)
                    : null,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: option.color.withValues(
                      alpha: isSelected ? 0.34 : 0.18,
                    ),
                    blurRadius: isSelected ? 18 : 12,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(option.icon, color: Colors.white, size: 30),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              option.label,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: Colors.white,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: option.label.length > 11 ? 12 : 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.color,
    required this.isSelected,
    required this.isAdd,
    required this.onTap,
  });

  final Color color;
  final bool isSelected;
  final bool isAdd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: isSelected
              ? Border.all(color: Colors.white, width: 2.5)
              : null,
          boxShadow: isSelected
              ? const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x33FFFFFF),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: isAdd
            ? const Icon(Icons.add_rounded, color: Colors.white, size: 20)
            : null,
      ),
    );
  }
}

class _CategoryIconOption {
  const _CategoryIconOption(this.label, this.iconName, this.icon, this.color);

  final String label;
  final String iconName;
  final IconData icon;
  final Color color;
}
