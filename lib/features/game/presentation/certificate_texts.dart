import '../../../core/l10n/translations.dart';
import '../../../core/utils/french_format.dart';
import '../domain/certificate.dart';

/// Les textes du certificat, dans la langue choisie.
extension CertificateTexts on Certificate {
  /// Sous-titre de la carte : « Le secret de Sufetula · 10 déc. 2026 ».
  String subtitle(Translations translations) =>
      '$adventureTitle · ${translations.date(date)}';

  /// Message envoyé quand le joueur partage sa victoire.
  String shareText(Translations translations) => translations.tr(
    '🏆 Certificat d\'explorateur Kenz\n'
    'J\'ai trouvé le trésor de « {title} » !\n'
    'Code secret : {code}\n'
    'Score : {score} points · Temps : {time}\n'
    'Le {date}',
    {
      'title': adventureTitle,
      'code': code,
      'score': FrenchFormat.number(score),
      'time': translations.duration(duration),
      'date': translations.date(date),
    },
  );
}
