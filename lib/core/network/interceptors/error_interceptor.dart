import 'package:dio/dio.dart';

import '../../errors/exceptions.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        throw const NetworkException(
          message: 'Connexion lente. Vérifiez votre réseau.',
        );
      case DioExceptionType.connectionError:
        throw const NetworkException(
          message: 'Pas de connexion internet.',
        );
      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        final message = _extractMessage(err.response?.data);
        throw ServerException(message: message, statusCode: statusCode);
      default:
        throw ServerException(
          message: err.message ?? 'Erreur inconnue',
          statusCode: 500,
        );
    }
  }

  String _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['message'] as String? ?? 'Erreur serveur';
    }
    return 'Erreur serveur';
  }
}
