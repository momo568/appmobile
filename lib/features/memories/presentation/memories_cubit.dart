import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../domain/memory.dart';
import '../domain/memory_repository.dart';
import 'memories_state.dart';

/// ViewModel (MVVM) des souvenirs : liste, ajout et suppression.
///
/// Il vit au-dessus des écrans (dans `KenzApp`) : un souvenir ajouté
/// depuis n'importe quel écran apparaît tout de suite dans la liste.
class MemoriesCubit extends Cubit<MemoriesState> {
  MemoriesCubit(this._repository) : super(const MemoriesLoading());

  final MemoryRepository _repository;

  Future<void> load() async {
    try {
      final memories = await _repository.getAll();
      emit(memories.isEmpty ? const MemoriesEmpty() : MemoriesLoaded(memories));
    } on Failure catch (failure) {
      emit(MemoriesError(failure.message));
    }
  }

  /// Enregistre le souvenir puis recharge la liste.
  /// Lève une [Failure] si l'enregistrement échoue (l'écran l'affiche).
  Future<Memory> add(MemoryDraft draft) async {
    final memory = await _repository.add(draft);
    await load();
    return memory;
  }

  /// Le souvenir [id] (pour l'écran de détail), ou `null`.
  Future<Memory?> find(String id) => _repository.getById(id);

  Future<void> delete(String id) async {
    try {
      await _repository.delete(id);
      await load();
    } on Failure catch (failure) {
      emit(MemoriesError(failure.message));
    }
  }
}
