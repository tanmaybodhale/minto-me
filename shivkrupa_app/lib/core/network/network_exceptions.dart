import 'package:dio/dio.dart';

import '../error/failure.dart';

/// Maps a [DioException] to a typed [Failure] — see FLUTTER_APP_SPEC.md §8.
Failure mapDioExceptionToFailure(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    case DioExceptionType.badResponse:
      final statusCode = error.response?.statusCode;
      final data = error.response?.data;
      final message = (data is Map && data['message'] is String)
          ? data['message'] as String
          : 'Server error, please try again';
      if (statusCode == 401) return const UnauthorizedFailure();
      return ServerFailure(message, statusCode: statusCode);
    case DioExceptionType.cancel:
      return const UnknownFailure('Request cancelled');
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      return const NetworkFailure();
  }
}
