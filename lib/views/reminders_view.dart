import 'package:flutter/material.dart';

import '../controllers/reminder_controller.dart';
import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import '../models/app_database.dart';
import 'widgets/app_drawer.dart';
import 'widgets/async_error_view.dart';
import 'widgets/app_menu_button.dart';
import 'widgets/rounded_top_header.dart';
import '../core/design_system/app_dialog.dart';

class RemindersView extends StatefulWidget {
  const RemindersView({super.key});

  @override
  State<RemindersView> createState() => _RemindersViewState();
}

class _RemindersViewState extends State<RemindersView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Future<void> _showCreateDialog(ReminderController controller) async {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController amountController = TextEditingController();
    DateTime startDate = DateTime.now();
    TimeOfDay time = TimeOfDay.now();
    String frequency = 'monthly';
    bool isExpense = true;
    bool autoAdd = false;

    final bool? create = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AppDialog(
              title: 'Créer un rappel',
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextField(
                      controller: titleController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Titre',
                        labelStyle: TextStyle(color: Colors.white54),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white24),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF3DBE8A)),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Montant',
                        labelStyle: TextStyle(color: Colors.white54),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white24),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF3DBE8A)),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SegmentedButton<bool>(
                      segments: const <ButtonSegment<bool>>[
                        ButtonSegment(value: true, label: Text('Dépense')),
                        ButtonSegment(value: false, label: Text('Revenu')),
                      ],
                      selected: <bool>{isExpense},
                      onSelectionChanged: (Set<bool> values) {
                        setDialogState(() => isExpense = values.first);
                      },
                      style: SegmentedButton.styleFrom(
                        foregroundColor: Colors.white,
                        selectedForegroundColor: const Color(0xFF3DBE8A),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DropdownButtonFormField<String>(
                      initialValue: frequency,
                      dropdownColor: const Color(0xFF27301A),
                      iconEnabledColor: Colors.white70,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Fréquence',
                        labelStyle: TextStyle(color: Colors.white54),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white24),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF3DBE8A)),
                        ),
                      ),
                      items: const <DropdownMenuItem<String>>[
                        DropdownMenuItem(
                          value: 'once',
                          child: Text('Une fois'),
                        ),
                        DropdownMenuItem(
                          value: 'weekly',
                          child: Text('Chaque semaine'),
                        ),
                        DropdownMenuItem(
                          value: 'monthly',
                          child: Text('Chaque mois'),
                        ),
                      ],
                      onChanged: (String? value) {
                        if (value != null) {
                          setDialogState(() => frequency = value);
                        }
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Date de début',
                        style: TextStyle(color: Colors.white70),
                      ),
                      subtitle: Text(
                        '${startDate.day}/${startDate.month}/${startDate.year}',
                        style: const TextStyle(color: Colors.white),
                      ),
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: startDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 3650),
                          ),
                        );
                        if (picked != null) {
                          setDialogState(() => startDate = picked);
                        }
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Heure',
                        style: TextStyle(color: Colors.white70),
                      ),
                      subtitle: Text(
                        time.format(context),
                        style: const TextStyle(color: Colors.white),
                      ),
                      onTap: () async {
                        final TimeOfDay? picked = await showTimePicker(
                          context: context,
                          initialTime: time,
                        );
                        if (picked != null) {
                          setDialogState(() => time = picked);
                        }
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Ajouter automatiquement',
                        style: TextStyle(color: Colors.white),
                      ),
                      value: autoAdd,
                      activeColor: const Color(0xFF3DBE8A),
                      inactiveThumbColor: Colors.white,
                      inactiveTrackColor: Colors.grey.shade500,
                      onChanged: (bool value) {
                        setDialogState(() => autoAdd = value);
                      },
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                AppDialogAction(
                  label: 'Annuler',
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                ),
                AppDialogAction(
                  label: 'Créer',
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                ),
              ],
            );
          },
        );
      },
    );

    if (create == true && titleController.text.trim().isNotEmpty) {
      await controller.createReminder(
        title: titleController.text.trim(),
        entryType: isExpense ? 'expense' : 'income',
        frequency: frequency,
        startDate: startDate,
        amount: double.tryParse(amountController.text.replaceAll(',', '.')),
        reminderTime:
            '${time.hour.toString().padLeft(2, '0')}:'
            '${time.minute.toString().padLeft(2, '0')}',
        autoAdd: autoAdd,
      );
    }
    titleController.dispose();
    amountController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ReminderController controller = AppScope.of(
      context,
    ).reminderController;

    return Scaffold(
      key: _scaffoldKey,
      drawer: const AppDrawer(selectedItem: 'Rappels'),
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateDialog(controller),
        icon: const Icon(Icons.add_alarm_rounded),
        label: const Text('Creer'),
      ),
      body: Column(
        children: <Widget>[
          RoundedTopHeader(
            title: 'Rappels',
            leading: AppMenuButton(
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              color: Colors.white,
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Reminder>>(
              stream: controller.watchReminders(),
              builder:
                  (
                    BuildContext context,
                    AsyncSnapshot<List<Reminder>> snapshot,
                  ) {
                    if (snapshot.hasError) {
                      return const AsyncErrorView(
                        message: 'Impossible de charger les rappels.',
                      );
                    }
                    final List<Reminder> reminders =
                        snapshot.data ?? const <Reminder>[];
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (reminders.isEmpty) {
                      return const Center(
                        child: Text('Aucun rappel configure.'),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.lg,
                        AppSpacing.md,
                        100,
                      ),
                      itemCount: reminders.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (BuildContext context, int index) {
                        final Reminder reminder = reminders[index];
                        return Dismissible(
                          key: ValueKey<String>(reminder.id),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (_) async {
                            final bool deleted = await controller
                                .deleteReminder(reminder.id);
                            if (!deleted && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    controller.errorMessage ??
                                        'Impossible de supprimer le rappel.',
                                  ),
                                ),
                              );
                            }
                            return deleted;
                          },
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(
                              right: AppSpacing.lg,
                            ),
                            color: Colors.red.shade700,
                            child: const Icon(
                              Icons.delete_outline,
                              color: Colors.white,
                            ),
                          ),
                          child: Card(
                            child: ListTile(
                              leading: const Icon(Icons.notifications_active),
                              title: Text(reminder.title),
                              subtitle: Text(
                                '${reminder.frequency} · '
                                '${reminder.startDate.day}/'
                                '${reminder.startDate.month}/'
                                '${reminder.startDate.year}'
                                '${reminder.reminderTime == null ? '' : ' · ${reminder.reminderTime}'}',
                              ),
                              trailing: reminder.amount == null
                                  ? null
                                  : Text(reminder.amount!.toStringAsFixed(2)),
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
}
