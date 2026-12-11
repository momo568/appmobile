import 'package:flutter/services.dart';

import '../../../../core/config/api_config.dart';
import '../models/adventure_model.dart';
import '../models/json_reader.dart';

/// Source locale : la copie du JSON livrée avec l'application
/// (`assets/data/adventures.json`). Elle marche sans réseau.
abstract interface class AdventureLocalDataSource {
  Future<List<AdventureModel>> loadAdventures();
}

/// Implémentation réelle, qui lit le fichier dans les assets.
class AssetAdventureLocalDataSource implements AdventureLocalDataSource {
  /// [bundle] : `rootBundle` dans l'application, un faux dans les tests.
  const AssetAdventureLocalDataSource(this._bundle);

  final AssetBundle _bundle;

  @override
  Future<List<AdventureModel>> loadAdventures() async {
    final text = await _bundle.loadString(ApiConfig.localAdventuresAsset);
    return AdventureModel.listFromJson(decodeJsonObject(text));
  }
}
