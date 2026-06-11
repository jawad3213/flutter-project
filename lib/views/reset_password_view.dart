import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../core/bootstrap/app_scope.dart';
import '../core/design_system/app_design_system.dart';

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key});

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmationController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthController controller) async {
    final String password = _passwordController.text;
    if (password.length < 8 || password != _confirmationController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Utilisez au moins 8 caracteres et confirmez le meme mot de passe.',
          ),
        ),
      );
      return;
    }

    await controller.updatePassword(password);
    if (!mounted || controller.errorMessage != null) {
      return;
    }
    AppScope.of(context).appBootstrapController.markPasswordRecoveryCompleted();
    Navigator.of(context).pushNamedAndRemoveUntil('/dashboard', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final AuthController controller = AppScope.of(context).authController;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Nouveau mot de passe')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (BuildContext context, Widget? child) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Mot de passe'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _confirmationController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirmer le mot de passe',
              ),
            ),
            if (controller.errorMessage != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Text(
                controller.errorMessage!,
                style: const TextStyle(color: AppColors.error),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: controller.isLoading
                  ? null
                  : () => _submit(controller),
              child: controller.isLoading
                  ? const CircularProgressIndicator(strokeWidth: 2)
                  : const Text('Mettre a jour'),
            ),
          ],
        ),
      ),
    );
  }
}
