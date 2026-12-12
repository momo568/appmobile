import 'package:flutter/material.dart';

import '../../../../core/services/game_sensors.dart';
import '../../../adventures/domain/entities/challenge.dart';
import '../../../memories/domain/memory.dart';
import 'anagram_challenge_view.dart';
import 'code_challenge_view.dart';
import 'compass_challenge_view.dart';
import 'gps_challenge_view.dart';
import 'image_tap_challenge_view.dart';
import 'order_challenge_view.dart';
import 'photo_challenge_view.dart';
import 'puzzle_challenge_view.dart';
import 'qr_challenge_view.dart';
import 'quiz_challenge_view.dart';
import 'sound_challenge_view.dart';
import 'text_challenge_view.dart';
import 'true_false_challenge_view.dart';
import 'voice_challenge_view.dart';

/// Affiche le bon widget pour le défi d'une étape débloquée.
///
/// **Contrat commun** : chaque widget de défi reçoit
/// - `challenge` : le défi **typé** (ex. `QuizChallenge`), avec ses champs ;
/// - `onSolved` : à appeler quand le joueur réussit le défi ;
/// - `onFailed` : à appeler après une mauvaise réponse.
///
/// L'énigme (`step.riddle`) est affichée par l'écran du jeu, au-dessus.
/// Le widget de défi ne calcule ni le score ni l'attente de 30 secondes :
/// c'est le rôle du GameCubit, qui reçoit ces deux appels.
///
/// Après une réponse, un défi se bloque. Après l'attente de 30 s, l'écran
/// recrée ce widget avec une nouvelle `key` (ex. `ValueKey(nombreEssais)`) :
/// le défi repart de zéro.
class ChallengeView extends StatelessWidget {
  const ChallengeView({
    super.key,
    required this.challenge,
    required this.onSolved,
    required this.onFailed,
    this.photoMemory = const MemoryDraft(),
    this.sensors,
  });

  final Challenge challenge;
  final VoidCallback onSolved;
  final VoidCallback onFailed;

  /// Défi photo : le souvenir à créer avec la photo (étape, position).
  final MemoryDraft photoMemory;

  /// Les capteurs du jeu (la boussole pour le défi `compass`).
  /// `null` : les vrais capteurs du téléphone.
  final GameSensors? sensors;

  @override
  Widget build(BuildContext context) {
    // switch exhaustif : `Challenge` est une sealed class avec une
    // sous-classe par StepType. Si on ajoute un type, ce code ne compile
    // plus tant qu'on ne lui a pas choisi un widget.
    // `final QuizChallenge c` : si le défi est un quiz, `c` est déjà typé
    // `QuizChallenge` (ses champs `choices`, `answerIndex` sont lisibles).
    return switch (challenge) {
      final GpsChallenge c => GpsChallengeView(
        challenge: c,
        onSolved: onSolved,
        onFailed: onFailed,
      ),

      // Défis de Mahmoud (étape 4).
      final CompassChallenge c => CompassChallengeView(
        challenge: c,
        onSolved: onSolved,
        onFailed: onFailed,
        compass: (sensors ?? const GameSensors.device()).compass,
      ),
      final PuzzleChallenge c => PuzzleChallengeView(
        challenge: c,
        onSolved: onSolved,
        onFailed: onFailed,
      ),
      final ImageTapChallenge c => ImageTapChallengeView(
        challenge: c,
        onSolved: onSolved,
        onFailed: onFailed,
      ),
      final OrderChallenge c => OrderChallengeView(
        challenge: c,
        onSolved: onSolved,
        onFailed: onFailed,
      ),

      // Défis d'Oumaima.
      final QrChallenge c => QrChallengeView(
        challenge: c,
        onSolved: onSolved,
        onFailed: onFailed,
      ),
      final PhotoChallenge c => PhotoChallengeView(
        challenge: c,
        onSolved: onSolved,
        onFailed: onFailed,
        memory: photoMemory,
      ),
      final QuizChallenge c => QuizChallengeView(
        challenge: c,
        onSolved: onSolved,
        onFailed: onFailed,
      ),
      final TrueFalseChallenge c => TrueFalseChallengeView(
        challenge: c,
        onSolved: onSolved,
        onFailed: onFailed,
      ),
      final TextChallenge c => TextChallengeView(
        challenge: c,
        onSolved: onSolved,
        onFailed: onFailed,
      ),
      final AnagramChallenge c => AnagramChallengeView(
        challenge: c,
        onSolved: onSolved,
        onFailed: onFailed,
      ),
      final CodeChallenge c => CodeChallengeView(
        challenge: c,
        onSolved: onSolved,
        onFailed: onFailed,
      ),
      final VoiceChallenge c => VoiceChallengeView(
        challenge: c,
        onSolved: onSolved,
        onFailed: onFailed,
      ),
      final SoundChallenge c => SoundChallengeView(
        challenge: c,
        onSolved: onSolved,
        onFailed: onFailed,
      ),
    };
  }
}
