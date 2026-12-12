import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../game/domain/game_result.dart';
import '../profile_cubit.dart';

/// Enregistre la partie [result] dans le profil quand l'écran s'ouvre,
/// puis affiche [child] (l'écran du trésor).
///
/// L'écran du trésor ne sait rien du profil : c'est la route qui
/// l'entoure de ce widget. Si l'écran est reconstruit, le repository
/// ne crée pas de doublon (même aventure, même heure de fin).
class RecordResult extends StatefulWidget {
  const RecordResult({super.key, required this.result, required this.child});

  /// `null` (lien direct sans partie) : rien à enregistrer.
  final GameResult? result;
  final Widget child;

  @override
  State<RecordResult> createState() => _RecordResultState();
}

class _RecordResultState extends State<RecordResult> {
  @override
  void initState() {
    super.initState();
    final result = widget.result;
    if (result != null) context.read<ProfileCubit>().record(result);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
