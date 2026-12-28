import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

const _generic = 'Impossible de charger le contenu. Vérifiez votre connexion.';

String friendlyError(Object error) {
  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'Le serveur met trop de temps à répondre. Réessayez.';
      case DioExceptionType.connectionError:
        return 'Connexion impossible au serveur. Vérifiez votre réseau.';
      case DioExceptionType.badResponse:
        final code = error.response?.statusCode;
        if (code != null && code >= 500) {
          return 'Le serveur est momentanément indisponible ($code).';
        }
        return 'Le serveur a refusé la demande. Réessayez.';
      case DioExceptionType.badCertificate:
        return 'Connexion sécurisée impossible avec le serveur.';
      case DioExceptionType.cancel:
        return 'Demande annulée.';
      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return 'Connexion impossible au serveur. Vérifiez votre réseau.';
        }
        return _generic;
    }
  }
  if (error is SocketException || error is TimeoutException) {
    return 'Connexion impossible au serveur. Vérifiez votre réseau.';
  }
  if (error is FormatException) {
    return 'La réponse du serveur est illisible. Réessayez.';
  }
  return _generic;
}
