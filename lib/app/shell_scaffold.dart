import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Cadre commun aux trois onglets : l'écran de l'onglet courant
/// et la barre de navigation en bas.
///
/// La `NavigationRail` pour tablette (largeur ≥ 600 dp) sera ajoutée ici.
class ShellScaffold extends StatelessWidget {
  const ShellScaffold({super.key, required this.navigationShell});

  /// Fourni par `StatefulShellRoute` : il garde l'état de chaque onglet.
  final StatefulNavigationShell navigationShell;

  static const List<NavigationDestination> _destinations = [
    NavigationDestination(
      icon: Icon(Icons.explore_outlined),
      selectedIcon: Icon(Icons.explore),
      label: 'Aventures',
    ),
    NavigationDestination(
      icon: Icon(Icons.map_outlined),
      selectedIcon: Icon(Icons.map),
      label: 'Carte',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: 'Profil',
    ),
  ];

  void _onDestinationSelected(int index) {
    // Toucher l'onglet déjà ouvert le ramène à sa première page.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: _destinations,
      ),
    );
  }
}
