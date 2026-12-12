import 'package:flutter/widgets.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import '../../l10n/l10n.dart';

class AppErrorHandler {
  AppErrorHandler._();

  /// Converts any error or exception into a clean, human-readable message.
  static String getMessage(dynamic error, {bool isBn = true}) {
    final l10n = lookupAppLocalizations(Locale(isBn ? 'bn' : 'en'));
    if (error == null) {
      return l10n.anUnexpectedErrorOccurred;
    }

    if (error is DioException) {
      return _formatDioError(error, isBn: isBn);
    }

    if (error is SocketException) {
      return l10n.noInternetConnectionPleaseCheckYour;
    }

    final errStr = error.toString();

    // Catch nested DioException string representations
    if (errStr.contains('DioException') || errStr.contains('SocketException')) {
      if (errStr.contains('connection error') ||
          errStr.contains('Failed host lookup') ||
          errStr.contains('Connection refused')) {
        return l10n.cannotConnectToServerPleaseCheck;
      }
      if (errStr.contains('timeout') || errStr.contains('timed out')) {
        return l10n.connectionTimedOutPleaseTryAgain;
      }
      if (errStr.contains('401')) {
        return l10n.sessionExpiredPleaseLogInAgain;
      }
      if (errStr.contains('403')) {
        return l10n.youDoNotHavePermissionFor;
      }
      if (errStr.contains('404')) {
        return l10n.requestedResourceWasNotFound;
      }
      if (errStr.contains('500') || errStr.contains('502') || errStr.contains('503')) {
        return l10n.serverErrorOccurredPleaseTryAgain;
      }
    }

    // Clean up Exception: prefix if present
    String cleaned = errStr.replaceAll(RegExp(r'^Exception:\s*'), '').trim();
    if (cleaned.isEmpty) {
      return l10n.anErrorOccurredPleaseTryAgain;
    }

    return cleaned;
  }

  static String _formatDioError(DioException error, {required bool isBn}) {
    final l10n = lookupAppLocalizations(Locale(isBn ? 'bn' : 'en'));
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return l10n.connectionTimedOutPleaseTryAgain;

      case DioExceptionType.connectionError:
        return l10n.noInternetConnectionOrServerUnreachable;

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;

        // Try to extract server-provided error message
        String? serverMsg;
        if (data is Map) {
          if (data['message'] != null && data['message'].toString().trim().isNotEmpty) {
            serverMsg = data['message'].toString().trim();
          } else if (data['error'] != null && data['error'].toString().trim().isNotEmpty) {
            serverMsg = data['error'].toString().trim();
          } else if (data['errors'] != null && data['errors'] is Map) {
            final errors = data['errors'] as Map;
            final firstVal = errors.values.firstOrNull;
            if (firstVal is List && firstVal.isNotEmpty) {
              serverMsg = firstVal.first.toString();
            } else if (firstVal != null) {
              serverMsg = firstVal.toString();
            }
          }
        }

        if (serverMsg != null && serverMsg.isNotEmpty) {
          return serverMsg;
        }

        if (statusCode == 401) {
          return l10n.yourSessionHasExpiredPleaseLog;
        } else if (statusCode == 403) {
          return l10n.youDoNotHavePermissionTo;
        } else if (statusCode == 404) {
          return l10n.requestedDataWasNotFoundOn;
        } else if (statusCode == 422) {
          return l10n.invalidDataSubmittedPleaseCheckThe;
        } else if (statusCode != null && statusCode >= 500) {
          return l10n.serverEncounteredAnErrorStatuscodePlease(statusCode);
        }

        return l10n.serverReturnedAnErrorValue(statusCode ?? "unknown");

      case DioExceptionType.cancel:
        return l10n.requestWasCancelled;

      case DioExceptionType.badCertificate:
        return l10n.sslCertificateCouldNotBeValidated;

      case DioExceptionType.unknown:
      default:
        if (error.error is SocketException) {
          return l10n.noInternetConnectionPleaseVerifyYour;
        }
        return l10n.connectionFailedPleaseCheckYourInternet;
    }
  }
}
