import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/add_account_controller.dart';
import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import 'widgets/app_menu_button.dart';
import 'widgets/rounded_top_header.dart';

class AddAccountView extends StatefulWidget {
  const AddAccountView({super.key});

  @override
  State<AddAccountView> createState() => _AddAccountViewState();
}

class _AddAccountViewState extends State<AddAccountView> {
  static const Color _pageBackground = Color(0xFF12160D);
  static const Color _headerColor = Color(0xFF1A3224);
  static const Color _iconBackground = Color(0xFF53685C);
  static const Color _accent = Color(0xFF46A570);
  static const Color _muted = Color(0xFF9AA095);
  static const Color _buttonColor = Color(0xFF96761C);

  static const List<IconData> _icons = <IconData>[
    Icons.monetization_on_outlined,
    Icons.account_balance_outlined,
    Icons.currency_pound_rounded,
    Icons.credit_card_rounded,
    Icons.percent_rounded,
    Icons.paid_outlined,
    Icons.attach_money_rounded,
    Icons.euro_rounded,
    Icons.bar_chart_rounded,
    Icons.smartphone_rounded,
    Icons.paypal_rounded,
    Icons.savings_outlined,
    Icons.info_outline_rounded,
    Icons.currency_bitcoin_rounded,
    Icons.account_balance_wallet_outlined,
    Icons.currency_rupee_rounded,
  ];

  static const List<Color> _colors = <Color>[
    Color(0xFFF44336),
    Color(0xFF8BC34A),
    Color(0xFF2196F3),
    Color(0xFFFFC107),
    Color(0xFFE91E63),
    Color(0xFFA5D6A7),
    Color(0xFF64B5F6),
    Color(0xFFFF8A65),
    Color(0xFFBA68C8),
    Color(0xFF4DB6AC),
    Color(0xFFFFD54F),
    Color(0xFF90A4AE),
  ];
  static const int _visibleColorCount = 7;

  final TextEditingController _balanceController = TextEditingController(
    text: '0',
  );
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  late AddAccountController _controller;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final dependencies = AppScope.of(context);
    _controller = AddAccountController(
      authService: dependencies.authService,
      accountRepository: dependencies.accountRepository,
    );
    _initialized = true;
  }

  @override
  void dispose() {
    _balanceController.dispose();
    _nameController.dispose();
    _noteController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final bool created = await _controller.submit(
      name: _nameController.text,
      balanceText: _balanceController.text,
    );
    if (!mounted) return;
    if (created) {
      Navigator.of(context).pop();
      return;
    }
    final String? message = _controller.errorMessage;
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
    }
  }

  Future<void> _showMoreColors() async {
    final int? selectedIndex = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: const Color(0xFF27301A),
      showDragHandle: true,
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Choisir une couleur',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: <Widget>[
                    for (int index = 0; index < _colors.length; index++)
                      _ColorChoice(
                        color: _colors[index],
                        selected: index == _controller.selectedColorIndex,
                        onTap: () => Navigator.of(context).pop(index),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    if (selectedIndex != null) {
      _controller.selectColor(selectedIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, Widget? child) {
        return Scaffold(
          backgroundColor: _pageBackground,
          body: Column(
            children: <Widget>[
              RoundedTopHeader(
                title: 'Ajouter compte',
                leading: AppBackIconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  color: Colors.white,
                ),
              ),
              Expanded(
                child: Stack(
                  children: <Widget>[
              ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 130),
                children: <Widget>[
                  _BalanceInput(
                    controller: _balanceController,
                    currencyCode: _controller.currencyCode,
                  ),
                  const SizedBox(height: 36),
                  _NameInput(
                    controller: _nameController,
                    errorText: _controller.nameError,
                    onChanged: (_) => _controller.clearNameError(),
                  ),
                  const SizedBox(height: 30),
                  const _SectionLabel('Icônes'),
                  const SizedBox(height: 14),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _icons.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 24,
                        ),
                    itemBuilder: (BuildContext context, int index) {
                      final bool selected =
                          index == _controller.selectedIconIndex;
                      return Semantics(
                        button: true,
                        selected: selected,
                        label: 'Icône de compte ${index + 1}',
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => _controller.selectIcon(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _iconBackground,
                              border: selected
                                  ? Border.all(color: _accent, width: 3)
                                  : null,
                            ),
                            child: Icon(
                              _icons[index],
                              color: Colors.white,
                              size: 27,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  const _SectionLabel('Couleur'),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: <Widget>[
                      for (int index = 0; index < _visibleColorCount; index++)
                        _ColorChoice(
                          color: _colors[index],
                          selected: index == _controller.selectedColorIndex,
                          onTap: () => _controller.selectColor(index),
                        ),
                      _ColorChoice(
                        color:
                            _controller.selectedColorIndex >= _visibleColorCount
                            ? _colors[_controller.selectedColorIndex]
                            : _iconBackground,
                        selected:
                            _controller.selectedColorIndex >=
                            _visibleColorCount,
                        icon:
                            _controller.selectedColorIndex >= _visibleColorCount
                            ? Icons.check_rounded
                            : Icons.add_rounded,
                        onTap: _showMoreColors,
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const _SectionLabel('Sélectionnez une devise'),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _controller.currencyCode,
                        dropdownColor: const Color(0xFF27301A),
                        iconEnabledColor: _accent,
                        style: const TextStyle(
                          color: _accent,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        items: const <String>['MAD', 'EUR', 'USD', 'GBP']
                            .map(
                              (String currency) => DropdownMenuItem<String>(
                                value: currency,
                                child: Text(currency),
                              ),
                            )
                            .toList(),
                        onChanged: (String? value) {
                          if (value != null) {
                            _controller.selectCurrency(value);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Ne pas inclure dans le solde total',
                      style: TextStyle(color: Colors.white, fontSize: 15),
                    ),
                    activeTrackColor: _accent,
                    value: _controller.excludeFromTotal,
                    onChanged: _controller.setExcludeFromTotal,
                  ),
                  const SizedBox(height: 18),
                  const _SectionLabel('Note'),
                  TextField(
                    controller: _noteController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Saisissez une note',
                      hintStyle: TextStyle(color: Color(0xFF6A6C65)),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFF5B5B53)),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: _accent),
                      ),
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    24,
                    20,
                    20 + MediaQuery.paddingOf(context).bottom,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Color(0x0012160D),
                        _pageBackground,
                        _pageBackground,
                      ],
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: _controller.isSaving ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: _buttonColor,
                        disabledBackgroundColor: _buttonColor.withValues(
                          alpha: 0.55,
                        ),
                        foregroundColor: const Color(0xFFE2C45F),
                        shape: const StadiumBorder(),
                      ),
                      child: _controller.isSaving
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Ajouter',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ), // SizedBox
                ), // Container
              ), // Align
            ], // Stack children
          ), // Stack
        ), // Expanded
      ], // Column children
    ), // Column
  ); // Scaffold
},
);
  }
}

class _BalanceInput extends StatelessWidget {
  const _BalanceInput({required this.controller, required this.currencyCode});

  final TextEditingController controller;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        SizedBox(
          width: 150,
          child: TextField(
            controller: controller,
            textAlign: TextAlign.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
            ],
            style: const TextStyle(color: Colors.white, fontSize: 36),
            decoration: const InputDecoration(
              isDense: true,
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF5B5B53)),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: _AddAccountViewState._accent),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Text(
            currencyCode,
            style: const TextStyle(
              color: _AddAccountViewState._accent,
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _NameInput extends StatelessWidget {
  const _NameInput({
    required this.controller,
    required this.errorText,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textCapitalization: TextCapitalization.sentences,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: 'Nom du compte',
        hintText: 'Saisissez un nom de compte',
        errorText: errorText,
        labelStyle: const TextStyle(color: _AddAccountViewState._muted),
        hintStyle: const TextStyle(color: Color(0xFF6A6C65)),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFDF8E64), width: 1.5),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: _AddAccountViewState._accent, width: 2),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: _AddAccountViewState._muted,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.color,
    required this.onTap,
    this.selected = false,
    this.icon,
  });

  final Color color;
  final VoidCallback onTap;
  final bool selected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: icon == null ? 'Choisir cette couleur' : 'Ajouter une couleur',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 38,
          height: 38,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: selected ? Border.all(color: Colors.white, width: 2) : null,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: icon == null
                ? null
                : Icon(icon, color: Colors.white, size: 19),
          ),
        ),
      ),
    );
  }
}
