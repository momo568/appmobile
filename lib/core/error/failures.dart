import 'package:equatable/equatable.dart';

/// Erreur « métier » levée par un repository et attrapée par un Cubit.
///
/// `sealed` : la liste des erreurs possibles est fermée, donc un `switch`
/// sur un [Failure] doit traiter tous les cas (le compilateur le vérifie).
/// `implements Exception` : on peut la lever avec `throw`.
sealed class Failure extends Equatable implements Exception {
  const Failure(this.message);

  /// Message en français, affichable à l'utilisateur.
  final String message;

  @override
  List<Object?> get props => [message];
}

/// Pas de réseau, délai dépassé ou réponse invalide d'une API.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Problème de connexion au réseau.']);
}

/// Lecture ou écriture impossible dans le stockage local (Hive).
final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Données locales indisponibles.']);
}

/// Toute autre erreur inattendue.
final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Une erreur inattendue est survenue.']);
}
