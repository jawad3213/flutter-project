import 'package:flutter/material.dart';

import '../controllers/settings_controller.dart';
import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';
import 'widgets/app_drawer.dart';
import 'widgets/app_menu_button.dart';
import 'widgets/rounded_top_header.dart';
import '../core/design_system/app_dialog.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final SettingsController controller = AppScope.of(
      context,
    ).settingsController;

    return Scaffold(
      key: _scaffoldKey,
      drawer: const AppDrawer(selectedItem: 'Parametres'),
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          RoundedTopHeader(
            title: 'Parametres',
            leading: AppMenuButton(
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              color: Colors.white,
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: controller,
              builder: (BuildContext context, Widget? child) {
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: <Widget>[
                    if (controller.errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Text(
                          controller.errorMessage!,
                          style: const TextStyle(color: AppColors.error),
                        ),
                      ),
                    ListTile(
                      leading: const Icon(Icons.sync_rounded),
                      title: const Text('Synchroniser maintenant'),
                      trailing: controller.isLoading
                          ? const CircularProgressIndicator(strokeWidth: 2)
                          : const Icon(Icons.chevron_right_rounded),
                      onTap: controller.isLoading
                          ? null
                          : () async {
                              final bool synced = await controller.syncNow();
                              if (context.mounted && synced) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Synchronisation terminee.'),
                                  ),
                                );
                              }
                            },
                    ),
                    ListTile(
                      leading: const Icon(Icons.delete_sweep_outlined),
                      title: const Text('Effacer les donnees locales'),
                      subtitle: const Text(
                        'Les donnees distantes seront rechargees au prochain sync.',
                      ),
                      onTap: controller.isLoading
                          ? null
                          : () => _confirmClear(context, controller),
                    ),
                    ListTile(
                      leading: const Icon(Icons.logout_rounded),
                      title: const Text('Se deconnecter'),
                      onTap: controller.isLoading
                          ? null
                          : () async {
                              final bool signedOut = await controller.signOut();
                              if (context.mounted && signedOut) {
                                Navigator.of(context).pushNamedAndRemoveUntil(
                                  '/auth',
                                  (_) => false,
                                );
                              }
                            },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(
    BuildContext context,
    SettingsController controller,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AppDialog(
        title: 'Effacer les donnees locales ?',
        content: Text(
          'Cette action ne peut pas etre annulee.',
          style: AppTextStyles.body.copyWith(color: Colors.white70),
        ),
        actions: <Widget>[
          AppDialogAction(
            label: 'Annuler',
            onPressed: () => Navigator.of(context).pop(false),
          ),
          AppDialogAction(
            label: 'Effacer',
            onPressed: () => Navigator.of(context).pop(true),
            isDestructive: true,
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final bool cleared = await controller.clearLocalData();
      if (context.mounted && cleared) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Donnees locales effacees.')),
        );
      }
    }
  }
}
