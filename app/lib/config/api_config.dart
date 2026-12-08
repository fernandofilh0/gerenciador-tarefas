import 'package:flutter/foundation.dart';

/// Endereço base da API REST.
///
/// - Emulador Android: o PC hospedeiro é acessado por `10.0.2.2`.
/// - Web (Chrome), desktop e simulador iOS: `localhost`.
/// - Celular físico: informe o IP do computador na rede local com
///   `flutter run --dart-define=API_URL=http://192.168.0.10:3000`.
class ApiConfig {
  const ApiConfig._();

  static const String _urlDefinida = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_urlDefinida.isNotEmpty) return _urlDefinida;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }
}
