import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/l10n/translations.dart';

/// Un onglet : ses icônes et son libellé (record Dart).
typedef _Tab = ({IconData icon, IconData selectedIcon, String label});

/// Cadre commun aux trois onglets, qui s'adapte à la largeur de l'écran :
/// - téléphone (moins de 600 dp) : `NavigationBar` en bas ;
/// - tablette ou téléphone en paysage (600 dp et plus) : `NavigationRail`
///   sur le côté, pour garder la hauteur de l'écran au contenu.
class ShellScaffold extends StatelessWidget {
  const ShellScaffold({super.key, required this.navigationShell});

  /// Largeur à partir de laquelle on passe à la `NavigationRail`
  /// (seuil « medium » de Material 3).
  static const double railBreakpoint = 600;

  /// Fourni par `StatefulShellRoute` : il garde l'état de chaque onglet.
  final StatefulNavigationShell navigationShell;

  // Une seule liste pour la barre et le rail : ils restent identiques.
  static const List<_Tab> _tabs = [
    (
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore,
      label: 'Aventures',
    ),
    (icon: Icons.map_outlined, selectedIcon: Icons.map, label: 'Carte'),
    (icon: Icons.person_outline, selectedIcon: Icons.person, label: 'Profil'),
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
    // La largeur disponible décide : elle change quand on tourne le téléphone.
    final isWide = MediaQuery.sizeOf(context).width >= railBreakpoint;
    return isWide ? _withRail(context) : _withBar(context);
  }

  /// Téléphone en portrait : barre en bas.
  Widget _withBar(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: [
          for (final tab in _tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
              label: context.tr(tab.label),
            ),
        ],
      ),
    );
  }

  /// Tablette ou paysage : rail sur le côté, contenu à côté.
  Widget _withRail(BuildContext context) {
    // En arabe, tout est retourné : le rail est à droite.
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Scaffold(
      body: Row(
        children: [
          // SafeArea : en paysage, l'encoche de l'appareil photo est du
          // côté du rail.
          SafeArea(
            left: !isRtl,
            right: isRtl,
            child: NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onDestinationSelected,
              // Libellés toujours visibles, comme dans la barre du téléphone.
              labelType: NavigationRailLabelType.all,
              groupAlignment: 0,
              destinations: [
                for (final tab in _tabs)
                  NavigationRailDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.selectedIcon),
                    label: Text(context.tr(tab.label)),
                  ),
              ],
            ),
          ),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }
}
