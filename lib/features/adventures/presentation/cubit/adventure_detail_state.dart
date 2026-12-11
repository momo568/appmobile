import 'package:equatable/equatable.dart';

import '../../domain/entities/adventure.dart';

/// État de l'écran de détail d'une aventure (`/adventure/:id`).
sealed class AdventureDetailState extends Equatable {
  const AdventureDetailState();

  @override
  List<Object?> get props => const [];
}

final class AdventureDetailLoading extends AdventureDetailState {
  const AdventureDetailLoading();
}

final class AdventureDetailLoaded extends AdventureDetailState {
  const AdventureDetailLoaded(this.adventure);

  final Adventure adventure;

  @override
  List<Object?> get props => [adventure];
}

/// Aucune aventure n'a cet identifiant (lien ancien ou faux).
final class AdventureDetailNotFound extends AdventureDetailState {
  const AdventureDetailNotFound();
}

final class AdventureDetailError extends AdventureDetailState {
  const AdventureDetailError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
