class OnboardingCategorySeed {
  const OnboardingCategorySeed({
    required this.name,
    required this.entryType,
    required this.iconName,
    required this.colorHex,
  });

  final String name;
  final String entryType;
  final String iconName;
  final String colorHex;
}

class OnboardingData {
  const OnboardingData._();

  static const List<OnboardingCategorySeed> defaultCategories =
      <OnboardingCategorySeed>[
        OnboardingCategorySeed(
          name: 'Alimentation',
          entryType: 'expense',
          iconName: 'restaurant',
          colorHex: 'FF4CAF50',
        ),
        OnboardingCategorySeed(
          name: 'Transport',
          entryType: 'expense',
          iconName: 'directions_car',
          colorHex: 'FF2196F3',
        ),
        OnboardingCategorySeed(
          name: 'Logement',
          entryType: 'expense',
          iconName: 'home',
          colorHex: 'FF9C27B0',
        ),
        OnboardingCategorySeed(
          name: 'Loisirs',
          entryType: 'expense',
          iconName: 'sports_esports',
          colorHex: 'FFFF9800',
        ),
        OnboardingCategorySeed(
          name: 'Sante',
          entryType: 'expense',
          iconName: 'favorite',
          colorHex: 'FFF44336',
        ),
        OnboardingCategorySeed(
          name: 'Shopping',
          entryType: 'expense',
          iconName: 'shopping_bag',
          colorHex: 'FFE91E63',
        ),
        OnboardingCategorySeed(
          name: 'Education',
          entryType: 'expense',
          iconName: 'school',
          colorHex: 'FF3F51B5',
        ),
        OnboardingCategorySeed(
          name: 'Factures',
          entryType: 'expense',
          iconName: 'receipt_long',
          colorHex: 'FF607D8B',
        ),
        OnboardingCategorySeed(
          name: 'Salaire',
          entryType: 'income',
          iconName: 'account_balance',
          colorHex: 'FF4CAF50',
        ),
        OnboardingCategorySeed(
          name: 'Freelance',
          entryType: 'income',
          iconName: 'computer',
          colorHex: 'FF2196F3',
        ),
        OnboardingCategorySeed(
          name: 'Cadeaux',
          entryType: 'income',
          iconName: 'card_giftcard',
          colorHex: 'FFFF9800',
        ),
        OnboardingCategorySeed(
          name: 'Investissements',
          entryType: 'income',
          iconName: 'trending_up',
          colorHex: 'FF9C27B0',
        ),
      ];

  static double? parseBalance(String value) {
    final String normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }
    final double? balance = double.tryParse(normalized);
    if (balance == null || !balance.isFinite || balance < 0) {
      return null;
    }
    return balance;
  }
}
