import 'package:flutter/material.dart';

/// « Quitter l'aventure ? » (règle 9). Renvoie `true` si le joueur confirme.
Future<bool> confirmQuitAdventure(BuildContext context) async {
  final quit = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Quitter l'aventure ?"),
      content: const Text(
        'Ta progression est sauvegardée : tu pourras reprendre plus tard.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Continuer à jouer'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Quitter'),
        ),
      ],
    ),
  );
  return quit ?? false;
}

/// Question de secours quand le lieu est fermé (règle 7).
/// Renvoie le texte tapé, ou `null` si le joueur annule.
Future<String?> askFallbackQuestion(BuildContext context, String question) {
  return showDialog<String>(
    context: context,
    builder: (context) => _FallbackDialog(question: question),
  );
}

class _FallbackDialog extends StatefulWidget {
  const _FallbackDialog({required this.question});

  final String question;

  @override
  State<_FallbackDialog> createState() => _FallbackDialogState();
}

class _FallbackDialogState extends State<_FallbackDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Lieu fermé ?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.question),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              labelText: 'Ta réponse',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Valider')),
      ],
    );
  }
}
