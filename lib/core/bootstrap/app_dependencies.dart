import '../../controllers/account_controller.dart';
import '../../controllers/app_bootstrap_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/category_controller.dart';
import '../../controllers/dashboard_controller.dart';
import '../../controllers/onboarding_controller.dart';
import '../../controllers/graphiques_controller.dart';
import '../../controllers/reminder_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../controllers/transfer_controller.dart';
import '../../models/app_database.dart';
import '../../models/repositories/account_repository.dart';
import '../../models/repositories/bootstrap_repository.dart';
import '../../models/repositories/category_repository.dart';
import '../../models/repositories/financial_entry_repository.dart';
import '../../models/repositories/onboarding_repository.dart';
import '../../models/repositories/reminder_repository.dart';
import '../../models/repositories/transfer_repository.dart';
import '../../services/connectivity/connectivity_service.dart';
import '../../services/local/local_database_service.dart';
import '../../services/sync/sync_service.dart';
import '../../services/supabase/supabase_auth_service.dart';
import '../../services/supabase/supabase_data_service.dart';

class AppDependencies {
  AppDependencies({
    required this.database,
    required this.localDatabaseService,
    required this.authService,
    required this.dataService,
    required this.connectivityService,
    required this.syncService,
    required this.bootstrapRepository,
    required this.accountRepository,
    required this.categoryRepository,
    required this.financialEntryRepository,
    required this.onboardingRepository,
    required this.reminderRepository,
    required this.transferRepository,
    required this.appBootstrapController,
    required this.authController,
    required this.dashboardController,
    required this.transactionController,
    required this.accountController,
    required this.categoryController,
    required this.onboardingController,
    required this.reminderController,
    required this.transferController,
    required this.graphiquesController,
    required this.settingsController,
  });

  final AppDatabase database;
  final LocalDatabaseService localDatabaseService;
  final SupabaseAuthService authService;
  final SupabaseDataService dataService;
  final ConnectivityService connectivityService;
  final SyncService syncService;
  final BootstrapRepository bootstrapRepository;
  final AccountRepository accountRepository;
  final CategoryRepository categoryRepository;
  final FinancialEntryRepository financialEntryRepository;
  final OnboardingRepository onboardingRepository;
  final ReminderRepository reminderRepository;
  final TransferRepository transferRepository;
  final AppBootstrapController appBootstrapController;
  final AuthController authController;
  final DashboardController dashboardController;
  final TransactionController transactionController;
  final AccountController accountController;
  final CategoryController categoryController;
  final OnboardingController onboardingController;
  final ReminderController reminderController;
  final TransferController transferController;
  final GraphiquesController graphiquesController;
  final SettingsController settingsController;
}
