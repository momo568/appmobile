import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/game_sensors.dart';
import '../../../settings/presentation/settings_cubit.dart';

/// Joue la mélodie du trésor une seule fois, à l'ouverture de l'écran,
/// si le réglage « Sons » est activé.
///
/// StatefulWidget : `initState` n'est appelé qu'une fois, alors que
/// `build` peut l'être plusieurs fois.
class TreasureSound extends StatefulWidget {
  const TreasureSound({super.key, required this.enabled, required this.child});

  /// `false` s'il n'y a pas de trésor à ouvrir.
  final bool enabled;
  final Widget child;

  @override
  State<TreasureSound> createState() => _TreasureSoundState();
}

class _TreasureSoundState extends State<TreasureSound> {
  @override
  void initState() {
    super.initState();
    if (!widget.enabled) return;
    if (!context.read<SettingsCubit>().state.soundsEnabled) return;
    unawaited(context.read<GameSensors>().sounds.treasure());
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
