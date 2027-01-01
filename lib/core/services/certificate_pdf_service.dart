import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

/// Une image « brute » : 4 octets par pixel (rouge, vert, bleu, opacité).
typedef RawPicture = ({Uint8List pixels, int width, int height});

/// Crée un PDF d'une seule page A4 en paysage, remplie par [picture].
///
/// Le certificat est dessiné par Flutter, puis collé dans le PDF comme une
/// image : l'arabe s'affiche ainsi exactement comme sur le téléphone.
Future<Uint8List> buildCertificatePdf(RawPicture picture) {
  final image = pw.RawImage(
    bytes: picture.pixels,
    width: picture.width,
    height: picture.height,
  );
  final document = pw.Document(title: 'Certificat Kenz', author: 'Kenz')
    ..addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.FullPage(
          ignoreMargins: true,
          child: pw.Image(image, fit: pw.BoxFit.cover),
        ),
      ),
    );
  return document.save();
}

/// Ouvre le menu du téléphone avec le PDF : enregistrer, imprimer,
/// envoyer… [title] est l'objet du message (e-mail).
Future<void> sharePdfWithSystem(Uint8List pdf, String title) async {
  // Le partage demande un vrai fichier : on l'écrit dans le dossier
  // temporaire, qu'Android vide tout seul.
  final folder = await getTemporaryDirectory();
  final file = File('${folder.path}/certificat-kenz.pdf');
  await file.writeAsBytes(pdf, flush: true);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'application/pdf')],
      subject: title,
    ),
  );
}
