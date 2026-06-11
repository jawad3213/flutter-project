import 'package:flutter/material.dart';

import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import '../models/app_database.dart' as db;
import 'widgets/app_menu_button.dart';
import 'widgets/async_error_view.dart';
import 'widgets/rounded_top_header.dart';

class AddCategoryPickerView extends StatefulWidget {
  const AddCategoryPickerView({super.key});

  @override
  State<AddCategoryPickerView> createState() => _AddCategoryPickerViewState();
}

class _AddCategoryPickerViewState extends State<AddCategoryPickerView> {
  bool _isExpense = true;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final categoryController = AppScope.of(context).categoryController;

    return Scaffold(
      backgroundColor: const Color(0xFF11140C),
      body: Column(
        children: <Widget>[
          RoundedTopHeader(
            title: 'Choisir une categorie',
            leading: AppBackIconButton(
              onPressed: () => Navigator.of(context).pop(),
              color: Colors.white,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: <Widget>[
                SegmentedButton<bool>(
                  segments: const <ButtonSegment<bool>>[
                    ButtonSegment(value: true, label: Text('Depenses')),
                    ButtonSegment(value: false, label: Text('Revenus')),
                  ],
                  selected: <bool>{_isExpense},
                  onSelectionChanged: (Set<bool> values) {
                    setState(() => _isExpense = values.first);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  onChanged: (String value) {
                    setState(() => _query = value.trim().toLowerCase());
                  },
                  decoration: const InputDecoration(
                    hintText: 'Rechercher',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<db.Category>>(
              stream: categoryController.watchCategories(
                _isExpense ? 'expense' : 'income',
              ),
              builder:
                  (
                    BuildContext context,
                    AsyncSnapshot<List<db.Category>> snapshot,
                  ) {
                    if (snapshot.hasError) {
                      return const AsyncErrorView(
                        message: 'Impossible de charger les categories.',
                      );
                    }
                    final List<db.Category> categories =
                        (snapshot.data ?? const <db.Category>[]).where((
                          db.Category category,
                        ) {
                          return _query.isEmpty ||
                              category.name.toLowerCase().contains(_query);
                        }).toList();
                    return GridView.builder(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: AppSpacing.sm,
                            mainAxisSpacing: AppSpacing.md,
                            childAspectRatio: 1,
                          ),
                      itemCount: categories.length + 1,
                      itemBuilder: (BuildContext context, int index) {
                        if (index == categories.length) {
                          return InkWell(
                            onTap: () =>
                                Navigator.of(context).pushNamed('/categories'),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                CircleAvatar(
                                  radius: 30,
                                  child: Icon(Icons.add_rounded),
                                ),
                                SizedBox(height: AppSpacing.sm),
                                Text('Creer'),
                              ],
                            ),
                          );
                        }
                        final db.Category category = categories[index];
                        return InkWell(
                          onTap: () => Navigator.of(context).pop(category.id),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: _parseColor(category.colorHex),
                                child: const Icon(
                                  Icons.category_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(category.name, textAlign: TextAlign.center),
                            ],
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

  static Color _parseColor(String? value) {
    final int? color = int.tryParse(
      (value ?? '').replaceFirst('#', ''),
      radix: 16,
    );
    return Color(color ?? 0xFF607D8B);
  }
}
