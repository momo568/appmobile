import 'package:equatable/equatable.dart';

import '../domain/profile_stats.dart';

/// État de l'écran Profil.
///
/// `sealed` : l'écran fait un `switch` exhaustif sur ces 4 cas.
sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => const [];
}

/// Lecture de l'historique en cours.
final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

/// Au moins une partie terminée : statistiques, lettres et badges.
final class ProfileLoaded extends ProfileState {
  const ProfileLoaded(this.stats);

  final ProfileStats stats;

  @override
  List<Object?> get props => [stats];
}

/// Aucune aventure terminée pour l'instant.
final class ProfileEmpty extends ProfileState {
  const ProfileEmpty();
}

/// Le stockage du téléphone n'a pas répondu.
final class ProfileError extends ProfileState {
  const ProfileError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
