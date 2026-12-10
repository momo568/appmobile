import 'package:equatable/equatable.dart';

import '../domain/place.dart';

/// États possibles du résumé Wikipédia.
///
/// `sealed` : l'interface fait un `switch` exhaustif sur ces trois cas.
sealed class PlaceState extends Equatable {
  const PlaceState();

  @override
  List<Object?> get props => [];
}

final class PlaceLoading extends PlaceState {
  const PlaceLoading();
}

final class PlaceLoaded extends PlaceState {
  const PlaceLoaded(this.place);

  final Place place;

  @override
  List<Object?> get props => [place];
}

final class PlaceError extends PlaceState {
  const PlaceError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
