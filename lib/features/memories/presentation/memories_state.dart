import 'package:equatable/equatable.dart';

import '../domain/memory.dart';

/// État de la liste des souvenirs.
///
/// `sealed` : les écrans font un `switch` exhaustif sur ces 4 cas.
sealed class MemoriesState extends Equatable {
  const MemoriesState();

  @override
  List<Object?> get props => const [];
}

/// Lecture des souvenirs en cours.
final class MemoriesLoading extends MemoriesState {
  const MemoriesLoading();
}

/// Au moins un souvenir, du plus récent au plus ancien.
final class MemoriesLoaded extends MemoriesState {
  const MemoriesLoaded(this.memories);

  final List<Memory> memories;

  /// Les souvenirs qui ont une position (pour la carte).
  List<Memory> get located =>
      memories.where((memory) => memory.position != null).toList();

  @override
  List<Object?> get props => [memories];
}

/// Aucun souvenir pour l'instant.
final class MemoriesEmpty extends MemoriesState {
  const MemoriesEmpty();
}

/// Le stockage du téléphone n'a pas répondu.
final class MemoriesError extends MemoriesState {
  const MemoriesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
