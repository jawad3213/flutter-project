import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'controllers/account_controller.dart';
import 'controllers/app_bootstrap_controller.dart';
import 'controllers/auth_controller.dart';
import 'controllers/category_controller.dart';
import 'controllers/dashboard_controller.dart';
import 'controllers/onboarding_controller.dart';
import 'controllers/graphiques_controller.dart';
import 'controllers/reminder_controller.dart';
import 'controllers/settings_controller.dart';
import 'controllers/transaction_controller.dart';
import 'controllers/transfer_controller.dart';
import 'core/bootstrap/app_dependencies.dart';
import 'core/bootstrap/app_scope.dart';
import 'core/config/app_environment.dart';
import 'core/guards/auth_guard.dart';
import 'core/theme/app_theme.dart';
import 'models/app_database.dart';
import 'models/repositories/account_repository.dart';
import 'models/repositories/bootstrap_repository.dart';
import 'models/repositories/category_repository.dart';
import 'models/repositories/financial_entry_repository.dart';
import 'models/repositories/onboarding_repository.dart';
import 'models/repositories/reminder_repository.dart';
import 'models/repositories/transfer_repository.dart';
import 'services/connectivity/connectivity_service.dart';
import 'services/local/local_database_service.dart';
import 'services/supabase/supabase_auth_service.dart';
import 'services/supabase/supabase_data_service.dart';
import 'services/sync/sync_service.dart';
import 'views/app_menu_view.dart';
import 'views/add_transaction_view.dart';
import 'views/add_category_picker_view.dart';
import 'views/add_account_view.dart';
import 'views/accounts_view.dart';
import 'views/budget_welcome_view.dart';
import 'views/categories_view.dart';
import 'views/currency_setup_view.dart';
import 'views/dashboard_view.dart';
import 'views/disable_ads_view.dart';
import 'views/graphiques_view.dart';
import 'views/auth_landing_view.dart';
import 'views/login_view.dart';
import 'views/primary_balance_setup_view.dart';
import 'views/reminders_view.dart';
import 'views/reset_password_view.dart';
import 'views/settings_view.dart';
import 'views/signup_view.dart';
import 'views/transactions_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Supabase.initialize(
      url: AppEnvironment.supabaseUrl,
      publishableKey: AppEnvironment.supabasePublishableKey,
      authOptions: FlutterAuthClientOptions(authFlowType: AuthFlowType.pkce),
    );

    final AppDependencies dependencies = await _buildDependencies();
    await dependencies.appBootstrapController.initialize();
    runApp(MyApp(dependencies: dependencies));
  } catch (error) {
    runApp(BootstrapFailureApp(error: error));
  }
}

Future<AppDependencies> _buildDependencies() async {
  // ── Services ────────────────────────────────────────────────────────
  final AppDatabase database = AppDatabase();
  final LocalDatabaseService localDatabaseService = LocalDatabaseService(
    database,
  );
  final SupabaseClient client = Supabase.instance.client;
  final SupabaseAuthService authService = SupabaseAuthService(client);
  final SupabaseDataService dataService = SupabaseDataService(client);
  final ConnectivityService connectivityService = ConnectivityService(
    Connectivity(),
  );
  final SyncService syncService = SyncService(
    database: database,
    authService: authService,
    dataService: dataService,
    connectivityService: connectivityService,
  );
  syncService.startAutoSync();

  // ── Repositories ────────────────────────────────────────────────────
  final BootstrapRepository bootstrapRepository = BootstrapRepository(
    authService: authService,
    dataService: dataService,
    localDatabaseService: localDatabaseService,
    syncService: syncService,
  );
  final AccountRepository accountRepository = AccountRepository(
    localDatabaseService: localDatabaseService,
    dataService: dataService,
  );
  final CategoryRepository categoryRepository = CategoryRepository(
    localDatabaseService: localDatabaseService,
    dataService: dataService,
  );
  final FinancialEntryRepository financialEntryRepository =
      FinancialEntryRepository(
        localDatabaseService: localDatabaseService,
        dataService: dataService,
      );
  final ReminderRepository reminderRepository = ReminderRepository(
    localDatabaseService: localDatabaseService,
    dataService: dataService,
  );
  final TransferRepository transferRepository = TransferRepository(
    localDatabaseService: localDatabaseService,
    dataService: dataService,
  );
  final OnboardingRepository onboardingRepository = OnboardingRepository(
    localDatabaseService: localDatabaseService,
    syncService: syncService,
  );

  // ── Controllers ─────────────────────────────────────────────────────
  final AppBootstrapController appBootstrapController = AppBootstrapController(
    repository: bootstrapRepository,
    authService: authService,
  );
  final AuthController authController = AuthController(
    authService: authService,
    appBootstrapController: appBootstrapController,
  );
  final DashboardController dashboardController = DashboardController(
    authService: authService,
    accountRepository: accountRepository,
    categoryRepository: categoryRepository,
    entryRepository: financialEntryRepository,
  );
  final TransactionController transactionController = TransactionController(
    authService: authService,
    entryRepository: financialEntryRepository,
  );
  final AccountController accountController = AccountController(
    authService: authService,
    accountRepository: accountRepository,
  );
  final CategoryController categoryController = CategoryController(
    authService: authService,
    categoryRepository: categoryRepository,
  );
  final OnboardingController onboardingController = OnboardingController(
    authService: authService,
    onboardingRepository: onboardingRepository,
  );
  final ReminderController reminderController = ReminderController(
    authService: authService,
    reminderRepository: reminderRepository,
  );
  final TransferController transferController = TransferController(
    authService: authService,
    transferRepository: transferRepository,
  );
  final GraphiquesController graphiquesController = GraphiquesController(
    authService: authService,
    accountRepository: accountRepository,
    entryRepository: financialEntryRepository,
  );
  final SettingsController settingsController = SettingsController(
    authService: authService,
    localDatabaseService: localDatabaseService,
    syncService: syncService,
  );

  return AppDependencies(
    database: database,
    localDatabaseService: localDatabaseService,
    authService: authService,
    dataService: dataService,
    connectivityService: connectivityService,
    syncService: syncService,
    bootstrapRepository: bootstrapRepository,
    accountRepository: accountRepository,
    categoryRepository: categoryRepository,
    financialEntryRepository: financialEntryRepository,
    onboardingRepository: onboardingRepository,
    reminderRepository: reminderRepository,
    transferRepository: transferRepository,
    appBootstrapController: appBootstrapController,
    authController: authController,
    dashboardController: dashboardController,
    transactionController: transactionController,
    accountController: accountController,
    categoryController: categoryController,
    onboardingController: onboardingController,
    reminderController: reminderController,
    transferController: transferController,
    graphiquesController: graphiquesController,
    settingsController: settingsController,
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      dependencies: dependencies,
      child: ListenableBuilder(
        listenable: dependencies.appBootstrapController,
        builder: (BuildContext context, Widget? child) {
          final bool authenticated =
              dependencies.appBootstrapController.isAuthenticated;
          final bool onboardingRequired =
              dependencies.appBootstrapController.onboardingRequired;
          final bool passwordRecoveryRequired =
              dependencies.appBootstrapController.passwordRecoveryRequired;
          return MaterialApp(
            key: ValueKey<String>(
              '$authenticated:$onboardingRequired:$passwordRecoveryRequired',
            ),
            debugShowCheckedModeBanner: false,
            title: AppEnvironment.appDisplayName,
            theme: AppTheme.dark,
            home: _initialView(dependencies),
            onGenerateRoute: (RouteSettings settings) {
              final Map<String, WidgetBuilder> builders =
                  <String, WidgetBuilder>{
                    '/accounts': (_) => const AccountsView(),
                    '/add-account': (_) => const AddAccountView(),
                    '/add-category-picker': (_) =>
                        const AddCategoryPickerView(),
                    '/add-transaction': (_) => const AddTransactionView(),
                    '/dashboard': (_) => const DashboardView(),
                    '/disable-ads': (_) => const DisableAdsView(),
                    '/graphiques': (_) => const GraphiquesView(),
                    '/menu': (_) => const AppMenuView(),
                    '/welcome': (_) => const BudgetWelcomeView(),
                    '/auth': (_) => const AuthLandingView(),
                    '/categories': (_) => const CategoriesView(),
                    '/login': (_) => const LoginView(),
                    '/rappels': (_) => const RemindersView(),
                    '/settings': (_) => const SettingsView(),
                    '/signup': (_) => const SignupView(),
                    '/transactions': (_) => const TransactionsView(),
                    '/currency-setup': (_) => const CurrencySetupView(),
                    '/primary-balance': (_) => const PrimaryBalanceSetupView(),
                    '/reset-password': (_) => const ResetPasswordView(),
                  };
              final bool blocked =
                  AuthGuard.requiresAuthentication(settings.name) &&
                  !authenticated;
              final bool onboardingBlocked =
                  !blocked &&
                  AuthGuard.requiresCompletedOnboarding(settings.name) &&
                  (onboardingRequired ||
                      dependencies.authController.onboardingRequired);
              final WidgetBuilder builder = blocked
                  ? (_) => const AuthLandingView()
                  : onboardingBlocked
                  ? (_) => const CurrencySetupView()
                  : builders[settings.name] ?? (_) => const AuthLandingView();
              return MaterialPageRoute<void>(
                settings: settings,
                builder: builder,
              );
            },
          );
        },
      ),
    );
  }

  Widget _initialView(AppDependencies dependencies) {
    if (dependencies.appBootstrapController.passwordRecoveryRequired) {
      return const ResetPasswordView();
    }
    if (!dependencies.appBootstrapController.isAuthenticated) {
      return const AuthLandingView();
    }
    if (dependencies.appBootstrapController.onboardingRequired) {
      return const CurrencySetupView();
    }
    return const DashboardView();
  }
}

class BootstrapFailureApp extends StatelessWidget {
  const BootstrapFailureApp({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppEnvironment.appDisplayName,
      theme: AppTheme.dark,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.cloud_off_rounded, size: 56),
                const SizedBox(height: 16),
                const Text(
                  'Impossible de demarrer l\'application.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                FilledButton(onPressed: main, child: const Text('Reessayer')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
