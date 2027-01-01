import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/game_sensors.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/geo_utils.dart';
import 'settings_cubit.dart';

/// Le Capitole de Sufetula, à Sbeitla : la position du joueur en mode démo.
const LatLon demoPosition = (lat: 35.2403, lon: 9.1197);

/// Le GPS des écrans « Sites à proximité » et « Nouveau souvenir ».
///
/// En mode démo, c'est un faux GPS posé à Sbeitla : ces écrans marchent
/// aussi dans une salle, où le vrai GPS ne capte pas.
LocationService playerLocation(BuildContext context) {
  final demoMode = context.read<SettingsCubit>().state.demoMode;
  return demoMode
      ? FakeLocationService(start: demoPosition)
      : context.read<GameSensors>().location;
}
