import 'package:drift/drift.dart';

import 'database/app_database_connection.dart';
import 'sync_status.dart';

part 'app_database.g.dart';

class SyncStatusConverter extends TypeConverter<SyncStatus, int> {
  const SyncStatusConverter();

  @override
  SyncStatus fromSql(int fromDb) {
    return SyncStatus.values[fromDb];
  }

  @override
  int toSql(SyncStatus value) {
    return value.index;
  }
}

class Profiles extends Table {
  TextColumn get id => text()();
  TextColumn get fullName => text().nullable()();
  TextColumn get preferredCurrencyCode => text().nullable()();
  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get syncStatus => integer()
      .map(const SyncStatusConverter())
      .withDefault(Constant(SyncStatus.synced.index))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  RealColumn get balance => real().withDefault(const Constant(0))();
  TextColumn get currencyCode => text()();
  BoolColumn get isPrimary => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get syncStatus => integer()
      .map(const SyncStatusConverter())
      .withDefault(Constant(SyncStatus.toPush.index))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get entryType => text()();
  TextColumn get iconName => text().nullable()();
  TextColumn get colorHex => text().nullable()();
  RealColumn get plannedAmount => real().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get syncStatus => integer()
      .map(const SyncStatusConverter())
      .withDefault(Constant(SyncStatus.toPush.index))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class FinancialEntries extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get accountId => text()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get entryType => text()();
  RealColumn get amount => real()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get entryDate => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get syncStatus => integer()
      .map(const SyncStatusConverter())
      .withDefault(Constant(SyncStatus.toPush.index))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class EntryTags extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get syncStatus => integer()
      .map(const SyncStatusConverter())
      .withDefault(Constant(SyncStatus.toPush.index))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class EntryTagLinks extends Table {
  TextColumn get id => text()();
  TextColumn get entryId => text()();
  TextColumn get tagId => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get syncStatus => integer()
      .map(const SyncStatusConverter())
      .withDefault(Constant(SyncStatus.toPush.index))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class EntryAttachments extends Table {
  TextColumn get id => text()();
  TextColumn get entryId => text()();
  TextColumn get localPath => text().nullable()();
  TextColumn get remotePath => text().nullable()();
  TextColumn get fileName => text().nullable()();
  TextColumn get mimeType => text().nullable()();
  BlobColumn get content => blob().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get syncStatus => integer()
      .map(const SyncStatusConverter())
      .withDefault(Constant(SyncStatus.toPush.index))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Reminders extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get accountId => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get entryType => text()();
  RealColumn get amount => real().nullable()();
  TextColumn get frequency => text()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  TextColumn get reminderTime => text().nullable()();
  BoolColumn get autoAdd => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get syncStatus => integer()
      .map(const SyncStatusConverter())
      .withDefault(Constant(SyncStatus.toPush.index))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Transfers extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get fromAccountId => text()();
  TextColumn get toAccountId => text()();
  RealColumn get amount => real()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get transferDate => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get syncStatus => integer()
      .map(const SyncStatusConverter())
      .withDefault(Constant(SyncStatus.toPush.index))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: <Type>[
    Profiles,
    Accounts,
    Categories,
    FinancialEntries,
    EntryTags,
    EntryTagLinks,
    EntryAttachments,
    Reminders,
    Transfers,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator migrator) async {
      await migrator.createAll();
      await _createIntegrityIndexes();
    },
    onUpgrade: (Migrator migrator, int from, int to) async {
      if (from < 2) {
        await customStatement('''
          WITH ranked AS (
            SELECT id,
                   ROW_NUMBER() OVER (
                     PARTITION BY user_id
                     ORDER BY created_at, id
                   ) AS row_number
            FROM accounts
            WHERE is_primary = 1 AND deleted_at IS NULL
          )
          UPDATE accounts
          SET is_primary = 0,
              updated_at = CURRENT_TIMESTAMP,
              sync_status = ${SyncStatus.toUpdate.index}
          WHERE id IN (
            SELECT id FROM ranked WHERE row_number > 1
          )
        ''');
        await customStatement('''
          WITH ranked AS (
            SELECT id,
                   ROW_NUMBER() OVER (
                     PARTITION BY user_id, lower(name), entry_type
                     ORDER BY created_at, id
                   ) AS row_number
            FROM categories
            WHERE deleted_at IS NULL
          )
          UPDATE categories
          SET deleted_at = CURRENT_TIMESTAMP,
              updated_at = CURRENT_TIMESTAMP,
              sync_status = ${SyncStatus.toDelete.index}
          WHERE id IN (
            SELECT id FROM ranked WHERE row_number > 1
          )
        ''');
        await _createIntegrityIndexes();
      }
      if (from < 3) {
        await migrator.addColumn(entryAttachments, entryAttachments.fileName);
        await migrator.addColumn(entryAttachments, entryAttachments.mimeType);
        await migrator.addColumn(entryAttachments, entryAttachments.content);
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _createIntegrityIndexes() async {
    await customStatement('''
      CREATE UNIQUE INDEX IF NOT EXISTS accounts_one_active_primary_per_user
      ON accounts (user_id)
      WHERE is_primary = 1 AND deleted_at IS NULL
    ''');
    await customStatement('''
      CREATE UNIQUE INDEX IF NOT EXISTS categories_unique_active_name
      ON categories (user_id, lower(name), entry_type)
      WHERE deleted_at IS NULL
    ''');
  }

  // ── Profiles ──────────────────────────────────────────────────────────

  Future<void> upsertProfile(ProfilesCompanion entry) {
    return into(profiles).insertOnConflictUpdate(entry);
  }

  Future<Profile?> getProfile(String id) {
    return (select(
      profiles,
    )..where((Profiles t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> updateProfile(ProfilesCompanion entry) {
    return (update(
      profiles,
    )..where((Profiles t) => t.id.equals(entry.id.value))).write(entry);
  }

  Future<List<Profile>> getUnsyncedProfiles(String userId) {
    return (select(profiles)
          ..where((Profiles t) => t.id.equals(userId))
          ..where(
            (Profiles t) =>
                t.syncStatus.equals(SyncStatus.toPush.index) |
                t.syncStatus.equals(SyncStatus.toUpdate.index),
          ))
        .get();
  }

  Future<void> upsertRemoteProfile(ProfilesCompanion entry) {
    return into(profiles).insertOnConflictUpdate(entry);
  }

  // ── Accounts ──────────────────────────────────────────────────────────

  Future<void> insertAccount(AccountsCompanion entry) {
    return into(accounts).insert(entry);
  }

  Future<void> upsertLocalAccount(AccountsCompanion entry) {
    return into(accounts).insertOnConflictUpdate(entry);
  }

  Future<void> upsertRemoteAccount(AccountsCompanion entry) {
    return into(accounts).insertOnConflictUpdate(entry);
  }

  Future<Account?> getAccountForSync(String id) {
    return (select(
      accounts,
    )..where((Accounts t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> updateAccountRow(AccountsCompanion entry) {
    return (update(
      accounts,
    )..where((Accounts t) => t.id.equals(entry.id.value))).write(entry);
  }

  Future<void> softDeleteAccount(String id) {
    return (update(accounts)..where((Accounts t) => t.id.equals(id))).write(
      AccountsCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: Value(SyncStatus.toDelete),
      ),
    );
  }

  Future<Account?> getAccountById(String id) {
    return (select(accounts)
          ..where((Accounts t) => t.id.equals(id))
          ..where((Accounts t) => t.deletedAt.isNull()))
        .getSingleOrNull();
  }

  Future<Account?> getPrimaryAccount(String userId) {
    return (select(accounts)
          ..where((Accounts t) => t.userId.equals(userId))
          ..where((Accounts t) => t.isPrimary.equals(true))
          ..where((Accounts t) => t.deletedAt.isNull()))
        .getSingleOrNull();
  }

  Stream<List<Account>> watchAccounts(String userId) {
    return (select(accounts)
          ..where((Accounts table) => table.userId.equals(userId))
          ..where((Accounts table) => table.deletedAt.isNull()))
        .watch();
  }

  Future<List<Account>> getAccounts(String userId) {
    return (select(accounts)
          ..where((Accounts t) => t.userId.equals(userId))
          ..where((Accounts t) => t.deletedAt.isNull()))
        .get();
  }

  Future<List<Account>> getUnsyncedAccounts(String userId) {
    return (select(accounts)
          ..where((Accounts t) => t.userId.equals(userId))
          ..where(
            (Accounts t) =>
                t.syncStatus.equals(SyncStatus.toPush.index) |
                t.syncStatus.equals(SyncStatus.toUpdate.index) |
                t.syncStatus.equals(SyncStatus.toDelete.index),
          ))
        .get();
  }

  // ── Categories ────────────────────────────────────────────────────────

  Future<void> insertCategory(CategoriesCompanion entry) {
    return into(categories).insertOnConflictUpdate(entry);
  }

  Future<void> upsertLocalCategory(CategoriesCompanion entry) {
    return into(categories).insertOnConflictUpdate(entry);
  }

  Future<void> upsertRemoteCategory(CategoriesCompanion entry) {
    return into(categories).insertOnConflictUpdate(entry);
  }

  Future<Category?> getCategoryForSync(String id) {
    return (select(
      categories,
    )..where((Categories t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> updateCategoryRow(CategoriesCompanion entry) {
    return (update(
      categories,
    )..where((Categories t) => t.id.equals(entry.id.value))).write(entry);
  }

  Future<void> softDeleteCategory(String id) {
    return (update(categories)..where((Categories t) => t.id.equals(id))).write(
      CategoriesCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: Value(SyncStatus.toDelete),
      ),
    );
  }

  Stream<List<Category>> watchCategories(String userId, String entryType) {
    return (select(categories)
          ..where((Categories table) => table.userId.equals(userId))
          ..where((Categories table) => table.entryType.equals(entryType))
          ..where((Categories table) => table.deletedAt.isNull()))
        .watch();
  }

  Stream<List<Category>> watchAllCategories(String userId) {
    return (select(categories)
          ..where((Categories t) => t.userId.equals(userId))
          ..where((Categories t) => t.deletedAt.isNull()))
        .watch();
  }

  Future<List<Category>> getCategories(String userId, String entryType) {
    return (select(categories)
          ..where((Categories t) => t.userId.equals(userId))
          ..where((Categories t) => t.entryType.equals(entryType))
          ..where((Categories t) => t.deletedAt.isNull()))
        .get();
  }

  Future<List<Category>> getUnsyncedCategories(String userId) {
    return (select(categories)
          ..where((Categories t) => t.userId.equals(userId))
          ..where(
            (Categories t) =>
                t.syncStatus.equals(SyncStatus.toPush.index) |
                t.syncStatus.equals(SyncStatus.toUpdate.index) |
                t.syncStatus.equals(SyncStatus.toDelete.index),
          ))
        .get();
  }

  // ── Financial Entries ─────────────────────────────────────────────────

  Future<void> insertEntry(FinancialEntriesCompanion entry) {
    return into(financialEntries).insert(entry);
  }

  Future<void> upsertRemoteEntry(FinancialEntriesCompanion entry) {
    return into(financialEntries).insertOnConflictUpdate(entry);
  }

  Future<FinancialEntry?> getEntryForSync(String id) {
    return (select(
      financialEntries,
    )..where((FinancialEntries t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> updateEntryRow(FinancialEntriesCompanion entry) {
    return (update(
      financialEntries,
    )..where((FinancialEntries t) => t.id.equals(entry.id.value))).write(entry);
  }

  Future<void> softDeleteEntry(String id) {
    return (update(
      financialEntries,
    )..where((FinancialEntries t) => t.id.equals(id))).write(
      FinancialEntriesCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: Value(SyncStatus.toDelete),
      ),
    );
  }

  Future<FinancialEntry?> getEntryById(String id) {
    return (select(financialEntries)
          ..where((FinancialEntries t) => t.id.equals(id))
          ..where((FinancialEntries t) => t.deletedAt.isNull()))
        .getSingleOrNull();
  }

  Stream<List<FinancialEntry>> watchEntries(String userId, String entryType) {
    return (select(financialEntries)
          ..where((FinancialEntries table) => table.userId.equals(userId))
          ..where((FinancialEntries table) => table.entryType.equals(entryType))
          ..where((FinancialEntries table) => table.deletedAt.isNull())
          ..orderBy([(FinancialEntries t) => OrderingTerm.desc(t.entryDate)]))
        .watch();
  }

  Stream<List<FinancialEntry>> watchAllEntries(String userId) {
    return (select(financialEntries)
          ..where((FinancialEntries t) => t.userId.equals(userId))
          ..where((FinancialEntries t) => t.deletedAt.isNull())
          ..orderBy([(FinancialEntries t) => OrderingTerm.desc(t.entryDate)]))
        .watch();
  }

  Future<List<FinancialEntry>> getEntriesByDateRange(
    String userId,
    String entryType,
    DateTime start,
    DateTime end,
  ) {
    return (select(financialEntries)
          ..where((FinancialEntries t) => t.userId.equals(userId))
          ..where((FinancialEntries t) => t.entryType.equals(entryType))
          ..where((FinancialEntries t) => t.deletedAt.isNull())
          ..where(
            (FinancialEntries t) =>
                t.entryDate.isBiggerOrEqualValue(start) &
                t.entryDate.isSmallerThanValue(end),
          )
          ..orderBy([(FinancialEntries t) => OrderingTerm.desc(t.entryDate)]))
        .get();
  }

  Future<List<FinancialEntry>> getAllEntriesByDateRange(
    String userId,
    DateTime start,
    DateTime end,
  ) {
    return (select(financialEntries)
          ..where((FinancialEntries t) => t.userId.equals(userId))
          ..where((FinancialEntries t) => t.deletedAt.isNull())
          ..where(
            (FinancialEntries t) =>
                t.entryDate.isBiggerOrEqualValue(start) &
                t.entryDate.isSmallerThanValue(end),
          )
          ..orderBy([(FinancialEntries t) => OrderingTerm.desc(t.entryDate)]))
        .get();
  }

  Future<List<FinancialEntry>> getUnsyncedEntries(String userId) {
    return (select(financialEntries)
          ..where((FinancialEntries t) => t.userId.equals(userId))
          ..where(
            (FinancialEntries t) =>
                t.syncStatus.equals(SyncStatus.toPush.index) |
                t.syncStatus.equals(SyncStatus.toUpdate.index) |
                t.syncStatus.equals(SyncStatus.toDelete.index),
          ))
        .get();
  }

  // ── Reminders ─────────────────────────────────────────────────────────

  Future<void> insertReminder(RemindersCompanion entry) {
    return into(reminders).insert(entry);
  }

  Future<void> upsertRemoteReminder(RemindersCompanion entry) {
    return into(reminders).insertOnConflictUpdate(entry);
  }

  Future<Reminder?> getReminderForSync(String id) {
    return (select(
      reminders,
    )..where((Reminders t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> updateReminderRow(RemindersCompanion entry) {
    return (update(
      reminders,
    )..where((Reminders t) => t.id.equals(entry.id.value))).write(entry);
  }

  Future<void> softDeleteReminder(String id) {
    return (update(reminders)..where((Reminders t) => t.id.equals(id))).write(
      RemindersCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: Value(SyncStatus.toDelete),
      ),
    );
  }

  Stream<List<Reminder>> watchReminders(String userId) {
    return (select(reminders)
          ..where((Reminders table) => table.userId.equals(userId))
          ..where((Reminders table) => table.deletedAt.isNull()))
        .watch();
  }

  Future<List<Reminder>> getUnsyncedReminders(String userId) {
    return (select(reminders)
          ..where((Reminders t) => t.userId.equals(userId))
          ..where(
            (Reminders t) =>
                t.syncStatus.equals(SyncStatus.toPush.index) |
                t.syncStatus.equals(SyncStatus.toUpdate.index) |
                t.syncStatus.equals(SyncStatus.toDelete.index),
          ))
        .get();
  }

  // ── Transfers ─────────────────────────────────────────────────────────

  Future<void> insertTransfer(TransfersCompanion entry) {
    return into(transfers).insert(entry);
  }

  Future<void> upsertRemoteTransfer(TransfersCompanion entry) {
    return into(transfers).insertOnConflictUpdate(entry);
  }

  Future<Transfer?> getTransferForSync(String id) {
    return (select(
      transfers,
    )..where((Transfers t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> updateTransferRow(TransfersCompanion entry) {
    return (update(
      transfers,
    )..where((Transfers t) => t.id.equals(entry.id.value))).write(entry);
  }

  Future<void> softDeleteTransfer(String id) {
    return (update(transfers)..where((Transfers t) => t.id.equals(id))).write(
      TransfersCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: Value(SyncStatus.toDelete),
      ),
    );
  }

  Stream<List<Transfer>> watchTransfers(String userId) {
    return (select(transfers)
          ..where((Transfers t) => t.userId.equals(userId))
          ..where((Transfers t) => t.deletedAt.isNull())
          ..orderBy([(Transfers t) => OrderingTerm.desc(t.transferDate)]))
        .watch();
  }

  Future<Transfer?> getTransferById(String id) {
    return (select(transfers)
          ..where((Transfers t) => t.id.equals(id))
          ..where((Transfers t) => t.deletedAt.isNull()))
        .getSingleOrNull();
  }

  Future<List<Transfer>> getUnsyncedTransfers(String userId) {
    return (select(transfers)
          ..where((Transfers t) => t.userId.equals(userId))
          ..where(
            (Transfers t) =>
                t.syncStatus.equals(SyncStatus.toPush.index) |
                t.syncStatus.equals(SyncStatus.toUpdate.index) |
                t.syncStatus.equals(SyncStatus.toDelete.index),
          ))
        .get();
  }

  // ── Tags ──────────────────────────────────────────────────────────────

  Future<void> insertTag(EntryTagsCompanion entry) {
    return into(entryTags).insertOnConflictUpdate(entry);
  }

  Future<void> insertTagLink(EntryTagLinksCompanion entry) {
    return into(entryTagLinks).insert(entry);
  }

  Stream<List<EntryTag>> watchTags(String userId) {
    return (select(entryTags)
          ..where((EntryTags t) => t.userId.equals(userId))
          ..where((EntryTags t) => t.deletedAt.isNull()))
        .watch();
  }

  Future<List<EntryTag>> getTagsByNames(String userId, Iterable<String> names) {
    final List<String> normalizedNames = names
        .map((String name) => name.trim().toLowerCase())
        .where((String name) => name.isNotEmpty)
        .toList();
    if (normalizedNames.isEmpty) {
      return Future<List<EntryTag>>.value(<EntryTag>[]);
    }
    return (select(entryTags)
          ..where((EntryTags t) => t.userId.equals(userId))
          ..where((EntryTags t) => t.name.lower().isIn(normalizedNames))
          ..where((EntryTags t) => t.deletedAt.isNull()))
        .get();
  }

  Stream<List<EntryTag>> watchTagsForEntry(String entryId) {
    final JoinedSelectStatement<HasResultSet, dynamic> query = select(entryTags)
        .join(<Join<HasResultSet, dynamic>>[
          innerJoin(entryTagLinks, entryTagLinks.tagId.equalsExp(entryTags.id)),
        ]);
    query.where(entryTagLinks.entryId.equals(entryId));
    return query.watch().map(
      (List<TypedResult> rows) =>
          rows.map((TypedResult row) => row.readTable(entryTags)).toList(),
    );
  }

  Future<void> insertAttachment(EntryAttachmentsCompanion entry) {
    return into(entryAttachments).insert(entry);
  }

  Stream<List<EntryAttachment>> watchAttachments(String entryId) {
    return (select(entryAttachments)
          ..where((EntryAttachments t) => t.entryId.equals(entryId))
          ..where((EntryAttachments t) => t.deletedAt.isNull())
          ..orderBy(<OrderingTerm Function(EntryAttachments)>[
            (EntryAttachments t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch();
  }

  // ── Sync helpers ──────────────────────────────────────────────────────

  Future<void> markAccountsSynced(List<String> ids) {
    return (update(accounts)..where((Accounts t) => t.id.isIn(ids))).write(
      AccountsCompanion(
        syncStatus: Value(SyncStatus.synced),
        lastSyncedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> markProfilesSynced(List<String> ids) {
    return (update(profiles)..where((Profiles t) => t.id.isIn(ids))).write(
      ProfilesCompanion(
        syncStatus: Value(SyncStatus.synced),
        lastSyncedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> markCategoriesSynced(List<String> ids) {
    return (update(categories)..where((Categories t) => t.id.isIn(ids))).write(
      CategoriesCompanion(
        syncStatus: Value(SyncStatus.synced),
        lastSyncedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> markEntriesSynced(List<String> ids) {
    return (update(
      financialEntries,
    )..where((FinancialEntries t) => t.id.isIn(ids))).write(
      FinancialEntriesCompanion(
        syncStatus: Value(SyncStatus.synced),
        lastSyncedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> markRemindersSynced(List<String> ids) {
    return (update(reminders)..where((Reminders t) => t.id.isIn(ids))).write(
      RemindersCompanion(
        syncStatus: Value(SyncStatus.synced),
        lastSyncedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> markTransfersSynced(List<String> ids) {
    return (update(transfers)..where((Transfers t) => t.id.isIn(ids))).write(
      TransfersCompanion(
        syncStatus: Value(SyncStatus.synced),
        lastSyncedAt: Value(DateTime.now()),
      ),
    );
  }

  // ── Clear ─────────────────────────────────────────────────────────────

  Future<void> clearAllData() async {
    await transaction(() async {
      await delete(entryAttachments).go();
      await delete(entryTagLinks).go();
      await delete(entryTags).go();
      await delete(financialEntries).go();
      await delete(transfers).go();
      await delete(reminders).go();
      await delete(categories).go();
      await delete(accounts).go();
      await delete(profiles).go();
    });
  }
}
