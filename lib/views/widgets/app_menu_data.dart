import 'package:flutter/material.dart';

class AppMenuGroup {
  const AppMenuGroup({required this.title, required this.items});

  final String title;
  final List<AppMenuItemData> items;
}

class AppMenuItemData {
  const AppMenuItemData({
    required this.label,
    required this.icon,
    this.routeName,
  });

  final String label;
  final IconData icon;
  final String? routeName;
}

const List<AppMenuGroup> appMenuGroups = <AppMenuGroup>[
  AppMenuGroup(
    title: 'Navigation',
    items: <AppMenuItemData>[
      AppMenuItemData(
        label: 'Accueil',
        icon: Icons.home_rounded,
        routeName: '/dashboard',
      ),
      AppMenuItemData(
        label: 'Comptes',
        icon: Icons.account_balance_wallet_rounded,
        routeName: '/accounts',
      ),
      AppMenuItemData(
        label: 'Graphiques',
        icon: Icons.bar_chart_rounded,
        routeName: '/graphiques',
      ),
      AppMenuItemData(
        label: 'Categories',
        icon: Icons.category_rounded,
        routeName: '/categories',
      ),
      AppMenuItemData(label: 'Paiements reguliers', icon: Icons.sync_rounded),
      AppMenuItemData(
        label: 'Rappels',
        icon: Icons.notifications_active_rounded,
        routeName: '/rappels',
      ),
    ],
  ),
  AppMenuGroup(
    title: 'Configuration & Support',
    items: <AppMenuItemData>[
      AppMenuItemData(
        label: 'Reglages',
        icon: Icons.settings_rounded,
        routeName: '/settings',
      ),
      AppMenuItemData(
        label: 'Desactiver les annonces',
        icon: Icons.hide_source_rounded,
        routeName: '/disable-ads',
      ),
      AppMenuItemData(
        label: 'Partager avec des amis',
        icon: Icons.share_rounded,
      ),
      AppMenuItemData(label: "Evaluer l'application", icon: Icons.star_rounded),
      AppMenuItemData(
        label: "Contacter l'assistance",
        icon: Icons.support_agent_rounded,
      ),
    ],
  ),
];
