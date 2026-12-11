import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/adventure.dart';
import '../../domain/entities/adventure_filter.dart';
import '../../domain/repositories/adventure_repository.dart';
import 'adventures_state.dart';

/// ViewModel (MVVM) de l'écran « Aventures » : charge la liste
/// et applique les filtres. L'écran ne fait qu'afficher l'état.
class AdventuresCubit extends Cubit<AdventuresState> {
  AdventuresCubit(this._repository) : super(const AdventuresInitial());

  final AdventureRepository _repository;

  /// Premier chargement : affiche le chargement, puis le résultat.
  Future<void> load() async {
    emit(const AdventuresLoading());
    await _fetch(forceRefresh: false);
  }

  /// « Tirer pour rafraîchir » ou « Réessayer » : on redemande à l'API.
  /// La liste reste affichée pendant ce temps, et les filtres sont gardés.
  Future<void> refresh() => _fetch(forceRefresh: true);

  Future<void> _fetch({required bool forceRefresh}) async {
    final previous = state;
    try {
      final catalog = await _repository.getAdventures(
        forceRefresh: forceRefresh,
      );
      if (catalog.adventures.isEmpty) {
        emit(AdventuresEmpty(isOffline: catalog.isOffline));
        return;
      }
      emit(
        AdventuresLoaded(
          adventures: catalog.adventures,
          isOffline: catalog.isOffline,
          filter: previous is AdventuresLoaded
              ? previous.filter
              : const AdventureFilter(),
        ),
      );
    } on Failure catch (failure) {
      emit(AdventuresError(failure.message));
    }
  }

  void search(String query) {
    _updateFilter(
      (filter) => AdventureFilter(
        query: query,
        difficulty: filter.difficulty,
        city: filter.city,
      ),
    );
  }

  /// [difficulty] `null` = toutes les difficultés.
  void selectDifficulty(Difficulty? difficulty) {
    _updateFilter(
      (filter) => AdventureFilter(
        query: filter.query,
        difficulty: difficulty,
        city: filter.city,
      ),
    );
  }

  /// [city] `null` = toutes les villes.
  void selectCity(String? city) {
    _updateFilter(
      (filter) => AdventureFilter(
        query: filter.query,
        difficulty: filter.difficulty,
        city: city,
      ),
    );
  }

  void clearFilters() => _updateFilter((_) => const AdventureFilter());

  /// Les filtres n'ont de sens que si la liste est chargée.
  void _updateFilter(AdventureFilter Function(AdventureFilter) change) {
    final current = state;
    if (current is! AdventuresLoaded) return;
    emit(current.copyWith(filter: change(current.filter)));
  }
}
