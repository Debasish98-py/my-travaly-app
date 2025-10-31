import 'package:dio/dio.dart';

class ServerException implements Exception {
  final String message;
  ServerException(this.message);
}

String friendlyNetworkMessage(Object error, {String fallback = 'Something went wrong. Please try again.'}) {
  if (error is DioError) {
    final type = error.type;
    switch (type) {
      case DioErrorType.connectionTimeout:
      case DioErrorType.sendTimeout:
      case DioErrorType.receiveTimeout:
        return 'Request timed out. Please check your connection and try again.';
      case DioErrorType.badCertificate:
      case DioErrorType.badResponse:
        final status = error.response?.statusCode ?? 0;
        if (status == 400) return 'We could not process your request. Please adjust your input and try again.';
        if (status == 401) return 'Session expired. Please sign in again.';
        if (status == 403) return 'You do not have permission for this action.';
        if (status == 404) return 'We couldn’t find what you’re looking for.';
        if (status >= 500) return 'Service is temporarily unavailable. Please try again later.';
        final serverMsg = error.response?.data?.toString() ?? '';
        if (serverMsg.isNotEmpty) return serverMsg;
        return fallback;
      case DioErrorType.cancel:
        return 'Request cancelled.';
      case DioErrorType.connectionError:
        return 'No internet connection. Please check and try again.';
      case DioErrorType.unknown:
        return 'Unexpected error occurred. Please try again.';
    }
  }
  return fallback;
}
