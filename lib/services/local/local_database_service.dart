import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/money_math.dart';
import '../../models/app_database.dart';
import '../../models/onboarding_data.dart';
import '../../models/sync_status.dart';
import '../../models/transaction_photo_draft.dart';

class LocalDatabaseService {
  const LocalDatabaseService(this.database);

  final AppDatabase database;

  static const Uuid _uuid = Uuid();

  String generateId() => _uuid.v4();

  // ── Profiles ──────────────────────────────────────────────────────────

  Future<void> upsertProfile({
    required String id,
    String? fullName,
    String? preferredCurrencyCode,
    bool? onboardingCompleted,
  }) {
    final DateTime now = DateTime.now();
    return database.upsertProfile(
      ProfilesCompanion(
        id: Value(id),
        fullName: Value.absentIfNull(fullName),
        preferredCurrencyCode: Value.absentIfNull(preferredCurrencyCode),
        onboardingCompleted: onboardingCompleted != null
            ? Value(onboardingCompleted)
            : const Value.absent(),
        createdAt: Value(now),
        updatedAt: Value(now),
        syncStatus: Value(SyncStatus.toPush),
      ),
    );
  }

  Future<Profile?> getProfile(String id) => database.getProfile(id);

  Future<void> saveRemoteProfile({
    required String id,
    String? fullName,
    String? preferredCurrencyCode,
    required bool onboardingCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final DateTime now = DateTime.now();
    return database.upsertRemoteProfile(
      ProfilesCompanion(
        id: Value(id),
        fullName: Value(fullName),
        preferredCurrencyCode: Value(preferredCurrencyCode),
        onboardingCompleted: Value(onboardingCompleted),
        createdAt: Value(createdAt ?? now),
        updatedAt: Value(updatedAt ?? now),
        syncStatus: const Value(SyncStatus.synced),
        lastSyncedAt: Value(now),
      ),
    );
  }

  Future<void> updateProfile({
    required String id,
    String? fullName,
    String? preferredCurrencyCode,
    bool? onboardingCompleted,
  }) {
    return database.updateProfile(
      ProfilesCompanion(
        id: Value(id),
        fullName: Value.absentIfNull(fullName),
        preferredCurrencyCode: Value.absentIfNull(preferredCurrencyCode),
        onboardingCompleted: onboardingCompleted != null
            ? Value(onboardingCompleted)
            : const Value.absent(),
        updatedAt: Value(DateTime.now()),
        syncStatus: Value(SyncStatus.toUpdate),
      ),
    );
  }

  Future<void> completeOnboarding({
    required String userId,
    required String currencyCode,
    required double initialBalance,
    required String primaryAccountId,
    required List<OnboardingCategorySeed> categories,
    required Map<String, String> categoryIds,
  }) {
    return database.transaction(() async {
      final DateTime now = DateTime.now();

      await database.upsertLocalAccount(
        AccountsCompanion(
          id: Value(primaryAccountId),
          userId: Value(userId),
          name: const Value('Principal'),
          balance: Value(MoneyMath.normalize(initialBalance)),
          currencyCode: Value(currencyCode),
          isPrimary: const Value(true),
          createdAt: Value(now),
          updatedAt: Value(now),
          deletedAt: const Value(null),
          syncStatus: const Value(SyncStatus.toPush),
        ),
      );

      for (final OnboardingCategorySeed category in categories) {
        final String categoryKey = '${category.entryType}:${category.name}';
        await database.upsertLocalCategory(
          CategoriesCompanion(
            id: Value(categoryIds[categoryKey]!),
            userId: Value(userId),
            name: Value(category.name),
            entryType: Value(category.entryType),
            iconName: Value(category.iconName),
            colorHex: Value(category.colorHex),
            createdAt: Value(now),
            updatedAt: Value(now),
            deletedAt: const Value(null),
            syncStatus: const Value(SyncStatus.toPush),
          ),
        );
      }

      await database.upsertProfile(
        ProfilesCompanion(
          id: Value(userId),
          preferredCurrencyCode: Value(currencyCode),
          onboardingCompleted: const Value(true),
          createdAt: Value(now),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.toPush),
        ),
      );
    });
  }

  // ── Accounts ──────────────────────────────────────────────────────────

  Future<void> createAccount({
    required String userId,
    required String name,
    required String currencyCode,
    double balance = 0,
    bool isPrimary = false,
    String? id,
  }) {
    final DateTime now = DateTime.now();
    return database.insertAccount(
      AccountsCompanion(
        id: Value(id ?? generateId()),
        userId: Value(userId),
        name: Value(name),
        balance: Value(MoneyMath.normalize(balance)),
        currencyCode: Value(currencyCode),
        isPrimary: Value(isPrimary),
        createdAt: Value(now),
        updatedAt: Value(now),
        syncStatus: Value(SyncStatus.toPush),
      ),
    );
  }

  Future<void> updateAccount({
    required String id,
    String? name,
    double? balance,
    bool? isPrimary,
  }) {
    return database.updateAccountRow(
      AccountsCompanion(
        id: Value(id),
        name: Value.absentIfNull(name),
        balance: balance != null
            ? Value(MoneyMath.normalize(balance))
            : const Value.absent(),
        isPrimary: isPrimary != null ? Value(isPrimary) : const Value.absent(),
        updatedAt: Value(DateTime.now()),
        syncStatus: Value(SyncStatus.toUpdate),
      ),
    );
  }

  Future<void> deleteAccount(String id) => database.softDeleteAccount(id);

  Future<Account?> getAccountById(String id) => database.getAccountById(id);

  Future<Account?> getPrimaryAccount(String userId) =>
      database.getPrimaryAccount(userId);

  Stream<List<Account>> watchAccounts(String userId) =>
      database.watchAccounts(userId);

  Future<List<Account>> getAccounts(String userId) =>
      database.getAccounts(userId);

  // ── Categories ────────────────────────────────────────────────────────

  Future<void> createCategory({
    required String userId,
    required String name,
    required String entryType,
    String? iconName,
    String? colorHex,
    double? plannedAmount,
    String? id,
  }) {
    final DateTime now = DateTime.now();
    return database.insertCategory(
      CategoriesCompanion(
        id: Value(id ?? generateId()),
        userId: Value(userId),
        name: Value(name),
        entryType: Value(entryType),
        iconName: Value(iconName),
        colorHex: Value(colorHex),
        plannedAmount: Value(
          plannedAmount == null ? null : MoneyMath.normalize(plannedAmount),
        ),
        createdAt: Value(now),
        updatedAt: Value(now),
        syncStatus: Value(SyncStatus.toPush),
      ),
    );
  }

  Future<void> updateCategory({
    required String id,
    String? name,
    String? iconName,
    String? colorHex,
    double? plannedAmount,
  }) {
    return database.updateCategoryRow(
      CategoriesCompanion(
        id: Value(id),
        name: Value.absentIfNull(name),
        iconName: Value.absentIfNull(iconName),
        colorHex: Value.absentIfNull(colorHex),
        plannedAmount: plannedAmount != null
            ? Value(MoneyMath.normalize(plannedAmount))
            : const Value.absent(),
        updatedAt: Value(DateTime.now()),
        syncStatus: Value(SyncStatus.toUpdate),
      ),
    );
  }

  Future<void> deleteCategory(String id) => database.softDeleteCategory(id);

  Stream<List<Category>> watchCategories(String userId, String entryType) =>
      database.watchCategories(userId, entryType);

  Stream<List<Category>> watchAllCategories(String userId) =>
      database.watchAllCategories(userId);

  Future<List<Category>> getCategories(String userId, String entryType) =>
      database.getCategories(userId, entryType);

  // ── Financial Entries ─────────────────────────────────────────────────

  Future<void> createEntry({
    required String userId,
    required String accountId,
    required String entryType,
    required double amount,
    required DateTime entryDate,
    String? categoryId,
    String? note,
    String? id,
  }) {
    final DateTime now = DateTime.now();
    return database.insertEntry(
      FinancialEntriesCompanion(
        id: Value(id ?? generateId()),
        userId: Value(userId),
        accountId: Value(accountId),
        categoryId: Value(categoryId),
        entryType: Value(entryType),
        amount: Value(MoneyMath.normalize(amount)),
        note: Value(note),
        entryDate: Value(entryDate),
        createdAt: Value(now),
        updatedAt: Value(now),
        syncStatus: Value(SyncStatus.toPush),
      ),
    );
  }

  Future<void> createEntryAndUpdateBalance({
    required String userId,
    required String accountId,
    required String entryType,
    required double amount,
    required DateTime entryDate,
    String? categoryId,
    String? note,
    String? id,
    Set<String> tagNames = const <String>{},
    List<TransactionPhotoDraft> photos = const <TransactionPhotoDraft>[],
  }) {
    return database.transaction(() async {
      final Account? account = await database.getAccountById(accountId);
      if (account == null || account.userId != userId) {
        throw StateError('Compte introuvable.');
      }

      final DateTime now = DateTime.now();
      final String entryId = id ?? generateId();
      await database.insertEntry(
        FinancialEntriesCompanion(
          id: Value(entryId),
          userId: Value(userId),
          accountId: Value(accountId),
          categoryId: Value(categoryId),
          entryType: Value(entryType),
          amount: Value(MoneyMath.normalize(amount)),
          note: Value(note),
          entryDate: Value(entryDate),
          createdAt: Value(now),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.toPush),
        ),
      );

      final Map<String, EntryTag> existingTags = <String, EntryTag>{
        for (final EntryTag tag in await database.getTagsByNames(
          userId,
          tagNames,
        ))
          tag.name.trim().toLowerCase(): tag,
      };
      for (final String rawName in tagNames) {
        final String name = rawName.trim();
        if (name.isEmpty) {
          continue;
        }
        final String normalizedName = name.toLowerCase();
        final String tagId = existingTags[normalizedName]?.id ?? generateId();
        if (!existingTags.containsKey(normalizedName)) {
          await database.insertTag(
            EntryTagsCompanion(
              id: Value(tagId),
              userId: Value(userId),
              name: Value(name),
              createdAt: Value(now),
              updatedAt: Value(now),
              syncStatus: const Value(SyncStatus.toPush),
            ),
          );
        }
        await database.insertTagLink(
          EntryTagLinksCompanion(
            id: Value(generateId()),
            entryId: Value(entryId),
            tagId: Value(tagId),
            createdAt: Value(now),
            syncStatus: const Value(SyncStatus.toPush),
          ),
        );
      }

      for (final TransactionPhotoDraft photo in photos.take(3)) {
        await database.insertAttachment(
          EntryAttachmentsCompanion(
            id: Value(generateId()),
            entryId: Value(entryId),
            fileName: Value(photo.fileName),
            mimeType: Value(photo.mimeType),
            content: Value(photo.bytes),
            createdAt: Value(now),
            syncStatus: const Value(SyncStatus.toPush),
          ),
        );
      }

      final double delta = entryType == 'expense' ? -amount : amount;
      await database.updateAccountRow(
        AccountsCompanion(
          id: Value(accountId),
          balance: Value(MoneyMath.add(account.balance, delta)),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.toUpdate),
        ),
      );
    });
  }

  Future<void> deleteEntryAndRestoreBalance(String entryId) {
    return database.transaction(() async {
      final FinancialEntry? entry = await database.getEntryById(entryId);
      if (entry == null) {
        return;
      }
      final Account? account = await database.getAccountById(entry.accountId);
      if (account == null) {
        throw StateError('Compte introuvable.');
      }

      await database.softDeleteEntry(entryId);
      final double delta = entry.entryType == 'expense'
          ? entry.amount
          : -entry.amount;
      await database.updateAccountRow(
        AccountsCompanion(
          id: Value(account.id),
          balance: Value(MoneyMath.add(account.balance, delta)),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value(SyncStatus.toUpdate),
        ),
      );
    });
  }

  Future<void> updateEntry({
    required String id,
    double? amount,
    String? categoryId,
    String? note,
    DateTime? entryDate,
  }) {
    return database.updateEntryRow(
      FinancialEntriesCompanion(
        id: Value(id),
        amount: amount != null
            ? Value(MoneyMath.normalize(amount))
            : const Value.absent(),
        categoryId: Value.absentIfNull(categoryId),
        note: Value.absentIfNull(note),
        entryDate: entryDate != null ? Value(entryDate) : const Value.absent(),
        updatedAt: Value(DateTime.now()),
        syncStatus: Value(SyncStatus.toUpdate),
      ),
    );
  }

  Future<void> deleteEntry(String id) => database.softDeleteEntry(id);

  Stream<List<FinancialEntry>> watchEntries(String userId, String entryType) =>
      database.watchEntries(userId, entryType);

  Stream<List<FinancialEntry>> watchAllEntries(String userId) =>
      database.watchAllEntries(userId);

  Future<List<FinancialEntry>> getEntriesByDateRange(
    String userId,
    String entryType,
    DateTime start,
    DateTime end,
  ) => database.getEntriesByDateRange(userId, entryType, start, end);

  Future<List<FinancialEntry>> getAllEntriesByDateRange(
    String userId,
    DateTime start,
    DateTime end,
  ) => database.getAllEntriesByDateRange(userId, start, end);

  Stream<List<EntryTag>> watchTags(String userId) => database.watchTags(userId);

  Stream<List<EntryTag>> watchTagsForEntry(String entryId) =>
      database.watchTagsForEntry(entryId);

  Stream<List<EntryAttachment>> watchAttachments(String entryId) =>
      database.watchAttachments(entryId);

  // ── Reminders ─────────────────────────────────────────────────────────

  Future<void> createReminder({
    required String userId,
    required String title,
    required String entryType,
    required String frequency,
    required DateTime startDate,
    String? accountId,
    String? categoryId,
    double? amount,
    DateTime? endDate,
    String? reminderTime,
    bool autoAdd = false,
    String? id,
  }) {
    final DateTime now = DateTime.now();
    return database.insertReminder(
      RemindersCompanion(
        id: Value(id ?? generateId()),
        userId: Value(userId),
        accountId: Value(accountId),
        categoryId: Value(categoryId),
        title: Value(title),
        entryType: Value(entryType),
        amount: Value(amount == null ? null : MoneyMath.normalize(amount)),
        frequency: Value(frequency),
        startDate: Value(startDate),
        endDate: Value(endDate),
        reminderTime: Value(reminderTime),
        autoAdd: Value(autoAdd),
        createdAt: Value(now),
        updatedAt: Value(now),
        syncStatus: Value(SyncStatus.toPush),
      ),
    );
  }

  Future<void> deleteReminder(String id) => database.softDeleteReminder(id);

  Stream<List<Reminder>> watchReminders(String userId) =>
      database.watchReminders(userId);

  // ── Transfers ─────────────────────────────────────────────────────────

  Future<void> createTransfer({
    required String userId,
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    required DateTime transferDate,
    String? note,
    String? id,
  }) {
    if (fromAccountId == toAccountId || amount <= 0) {
      throw ArgumentError('Transfert invalide.');
    }
    return database.transaction(() async {
      final Account? source = await database.getAccountById(fromAccountId);
      final Account? destination = await database.getAccountById(toAccountId);
      if (source == null ||
          destination == null ||
          source.userId != userId ||
          destination.userId != userId) {
        throw StateError('Compte introuvable.');
      }
      if (source.currencyCode != destination.currencyCode) {
        throw StateError('Les comptes doivent utiliser la meme devise.');
      }
      if (source.balance < amount) {
        throw StateError('Solde insuffisant.');
      }

      final DateTime now = DateTime.now();
      await database.insertTransfer(
        TransfersCompanion(
          id: Value(id ?? generateId()),
          userId: Value(userId),
          fromAccountId: Value(fromAccountId),
          toAccountId: Value(toAccountId),
          amount: Value(MoneyMath.normalize(amount)),
          note: Value(note),
          transferDate: Value(transferDate),
          createdAt: Value(now),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.toPush),
        ),
      );
      await database.updateAccountRow(
        AccountsCompanion(
          id: Value(source.id),
          balance: Value(MoneyMath.subtract(source.balance, amount)),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.toUpdate),
        ),
      );
      await database.updateAccountRow(
        AccountsCompanion(
          id: Value(destination.id),
          balance: Value(MoneyMath.add(destination.balance, amount)),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.toUpdate),
        ),
      );
    });
  }

  Future<void> deleteTransfer(String id) {
    return database.transaction(() async {
      final Transfer? transfer = await database.getTransferById(id);
      if (transfer == null) {
        return;
      }
      final Account? source = await database.getAccountById(
        transfer.fromAccountId,
      );
      final Account? destination = await database.getAccountById(
        transfer.toAccountId,
      );
      if (source == null || destination == null) {
        throw StateError('Compte introuvable.');
      }

      final DateTime now = DateTime.now();
      await database.softDeleteTransfer(id);
      await database.updateAccountRow(
        AccountsCompanion(
          id: Value(source.id),
          balance: Value(MoneyMath.add(source.balance, transfer.amount)),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.toUpdate),
        ),
      );
      await database.updateAccountRow(
        AccountsCompanion(
          id: Value(destination.id),
          balance: Value(
            MoneyMath.subtract(destination.balance, transfer.amount),
          ),
          updatedAt: Value(now),
          syncStatus: const Value(SyncStatus.toUpdate),
        ),
      );
    });
  }

  Stream<List<Transfer>> watchTransfers(String userId) =>
      database.watchTransfers(userId);

  // ── Bulk / Clear ──────────────────────────────────────────────────────

  Future<void> clearAllData() => database.clearAllData();
}
