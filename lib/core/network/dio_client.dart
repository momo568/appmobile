import 'package:dio/dio.dart';

import '../config/api_config.dart';

/// Fabrique l'unique client HTTP [Dio] de l'application.
///
/// Toutes les sources de données distantes (aventures, Wikipédia, météo)
/// reçoivent ce client : le User-Agent et les délais sont réglés une seule fois.
abstract final class DioClient {
  static Dio create() {
    return Dio(
      BaseOptions(
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        headers: {'User-Agent': ApiConfig.userAgent},
        responseType: ResponseType.json,
      ),
    );
  }
}
