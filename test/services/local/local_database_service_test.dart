import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_project/models/app_database.dart';
import 'package:flutter_project/models/onboarding_data.dart';
import 'package:flutter_project/models/sync_status.dart';
import 'package:flutter_project/models/transaction_photo_draft.dart';
import 'package:flutter_project/services/local/local_database_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocalDatabaseService', () {
    late AppDatabase database;
    late LocalDatabaseService service;

    setUp(() {
      database = AppDatabase(NativeDatabase.memory());
      service = LocalDatabaseService(database);
    });

    tearDown(() => database.close());

    test('creates and updates an account', () async {
      await service.createAccount(
        id: 'account-1',
        userId: 'user-1',
        name: 'Principal',
        currencyCode: 'MAD',
        balance: 250,
        isPrimary: true,
      );

      Account? account = await service.getAccountById('account-1');
      expect(account, isNotNull);
      expect(account!.balance, 250);
      expect(account.syncStatus, SyncStatus.toPush);

      await service.updateAccount(id: 'account-1', balance: 300);
      account = await service.getAccountById('account-1');
      expect(account!.balance, 300);
      expect(account.syncStatus, SyncStatus.toUpdate);
    });

    test('creates categories and filters them by entry type', () async {
      await service.createCategory(
        id: 'category-1',
        userId: 'user-1',
        name: 'Courses',
        entryType: 'expense',
      );
      await service.createCategory(
        id: 'category-2',
        userId: 'user-1',
        name: 'Salaire',
        entryType: 'income',
      );

      final List<Category> expenses = await service.getCategories(
        'user-1',
        'expense',
      );
      expect(expenses.map((Category item) => item.name), <String>['Courses']);
    });

    test('creates and soft deletes a financial entry', () async {
      await service.createAccount(
        id: 'account-1',
        userId: 'user-1',
        name: 'Principal',
        currencyCode: 'MAD',
      );
      await service.createEntry(
        id: 'entry-1',
        userId: 'user-1',
        accountId: 'account-1',
        entryType: 'expense',
        amount: 42,
        entryDate: DateTime(2026, 6, 5),
      );

      List<FinancialEntry> entries = await service.getEntriesByDateRange(
        'user-1',
        'expense',
        DateTime(2026, 6),
        DateTime(2026, 7),
      );
      expect(entries, hasLength(1));
      expect(entries.single.amount, 42);

      await service.deleteEntry('entry-1');
      entries = await service.getEntriesByDateRange(
        'user-1',
        'expense',
        DateTime(2026, 6),
        DateTime(2026, 7),
      );
      expect(entries, isEmpty);

      final List<FinancialEntry> pending = await database.getUnsyncedEntries(
        'user-1',
      );
      expect(pending.single.syncStatus, SyncStatus.toDelete);
    });

    test(
      'creates and deletes transactions with atomic balance updates',
      () async {
        await service.createAccount(
          id: 'account-1',
          userId: 'user-1',
          name: 'Principal',
          currencyCode: 'MAD',
          balance: 100,
        );

        await service.createEntryAndUpdateBalance(
          id: 'entry-1',
          userId: 'user-1',
          accountId: 'account-1',
          entryType: 'expense',
          amount: 25,
          entryDate: DateTime(2026, 6, 6),
        );

        Account? account = await service.getAccountById('account-1');
        expect(account?.balance, 75);
        expect(await database.getEntryById('entry-1'), isNotNull);

        await service.deleteEntryAndRestoreBalance('entry-1');

        account = await service.getAccountById('account-1');
        expect(account?.balance, 100);
        expect(await database.getEntryById('entry-1'), isNull);
      },
    );

    test(
      'stores transaction tags and photo bytes in the local database',
      () async {
        await service.createAccount(
          id: 'account-1',
          userId: 'user-1',
          name: 'Principal',
          currencyCode: 'MAD',
          balance: 100,
        );

        final Uint8List imageBytes = Uint8List.fromList(<int>[1, 2, 3, 4]);
        await service.createEntryAndUpdateBalance(
          id: 'entry-1',
          userId: 'user-1',
          accountId: 'account-1',
          entryType: 'expense',
          amount: 10,
          entryDate: DateTime(2026, 6, 9),
          tagNames: const <String>{'Voyage', 'Important'},
          photos: <TransactionPhotoDraft>[
            TransactionPhotoDraft(
              bytes: imageBytes,
              fileName: 'receipt.jpg',
              mimeType: 'image/jpeg',
            ),
          ],
        );

        final List<EntryTag> tags = await service
            .watchTagsForEntry('entry-1')
            .first;
        final List<EntryAttachment> attachments = await service
            .watchAttachments('entry-1')
            .first;

        expect(tags.map((EntryTag tag) => tag.name).toSet(), <String>{
          'Voyage',
          'Important',
        });
        expect(attachments, hasLength(1));
        expect(attachments.single.fileName, 'receipt.jpg');
        expect(attachments.single.mimeType, 'image/jpeg');
        expect(attachments.single.content, imageBytes);
      },
    );

    test(
      'rolls back transaction creation when the account is missing',
      () async {
        await expectLater(
          service.createEntryAndUpdateBalance(
            id: 'entry-1',
            userId: 'user-1',
            accountId: 'missing',
            entryType: 'expense',
            amount: 25,
            entryDate: DateTime(2026, 6, 6),
          ),
          throwsStateError,
        );

        expect(await database.getEntryById('entry-1'), isNull);
      },
    );

    test('creates and reverses transfers atomically', () async {
      await service.createAccount(
        id: 'source',
        userId: 'user-1',
        name: 'Source',
        currencyCode: 'MAD',
        balance: 100,
      );
      await service.createAccount(
        id: 'destination',
        userId: 'user-1',
        name: 'Destination',
        currencyCode: 'MAD',
        balance: 20,
      );

      await service.createTransfer(
        id: 'transfer-1',
        userId: 'user-1',
        fromAccountId: 'source',
        toAccountId: 'destination',
        amount: 30,
        transferDate: DateTime(2026, 6, 9),
      );

      expect((await service.getAccountById('source'))?.balance, 70);
      expect((await service.getAccountById('destination'))?.balance, 50);

      await service.deleteTransfer('transfer-1');

      expect((await service.getAccountById('source'))?.balance, 100);
      expect((await service.getAccountById('destination'))?.balance, 20);
      expect(await database.getTransferById('transfer-1'), isNull);
    });

    test('rolls back invalid transfers without changing balances', () async {
      await service.createAccount(
        id: 'source',
        userId: 'user-1',
        name: 'Source',
        currencyCode: 'MAD',
        balance: 10,
      );
      await service.createAccount(
        id: 'destination',
        userId: 'user-1',
        name: 'Destination',
        currencyCode: 'MAD',
      );

      await expectLater(
        service.createTransfer(
          id: 'transfer-1',
          userId: 'user-1',
          fromAccountId: 'source',
          toAccountId: 'destination',
          amount: 30,
          transferDate: DateTime(2026, 6, 9),
        ),
        throwsStateError,
      );

      expect((await service.getAccountById('source'))?.balance, 10);
      expect((await service.getAccountById('destination'))?.balance, 0);
      expect(await database.getTransferById('transfer-1'), isNull);
    });

    test('scopes unsynced rows to one user', () async {
      await service.createAccount(
        id: 'user-1-account',
        userId: 'user-1',
        name: 'One',
        currencyCode: 'MAD',
      );
      await service.createAccount(
        id: 'user-2-account',
        userId: 'user-2',
        name: 'Two',
        currencyCode: 'MAD',
      );

      final List<Account> pending = await database.getUnsyncedAccounts(
        'user-1',
      );
      expect(pending.map((Account account) => account.id), <String>[
        'user-1-account',
      ]);
    });

    test('enforces one active primary account per user', () async {
      await service.createAccount(
        id: 'account-1',
        userId: 'user-1',
        name: 'Principal',
        currencyCode: 'MAD',
        isPrimary: true,
      );

      await expectLater(
        service.createAccount(
          id: 'account-2',
          userId: 'user-1',
          name: 'Secondaire',
          currencyCode: 'MAD',
          isPrimary: true,
        ),
        throwsA(anything),
      );
    });

    test('completes onboarding atomically and idempotently', () async {
      final Map<String, String> categoryIds = <String, String>{
        for (final OnboardingCategorySeed category
            in OnboardingData.defaultCategories)
          '${category.entryType}:${category.name}':
              'category-${category.entryType}-${category.name}',
      };

      Future<void> complete(double balance) {
        return service.completeOnboarding(
          userId: 'user-1',
          currencyCode: 'MAD',
          initialBalance: balance,
          primaryAccountId: 'account-primary',
          categories: OnboardingData.defaultCategories,
          categoryIds: categoryIds,
        );
      }

      await complete(100);
      await complete(250);

      final Profile? profile = await service.getProfile('user-1');
      final List<Account> accounts = await service.getAccounts('user-1');
      final List<Category> categories = await database
          .watchAllCategories('user-1')
          .first;

      expect(profile?.onboardingCompleted, isTrue);
      expect(profile?.preferredCurrencyCode, 'MAD');
      expect(accounts, hasLength(1));
      expect(accounts.single.balance, 250);
      expect(accounts.single.isPrimary, isTrue);
      expect(categories, hasLength(OnboardingData.defaultCategories.length));
    });
  });
}
