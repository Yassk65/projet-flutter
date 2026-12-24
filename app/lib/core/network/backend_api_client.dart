import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:sante_faso/core/config/app_config.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/logging/safe_logger.dart';
import 'package:sante_faso/core/security/secure_kv_store.dart';

class BackendHealthInfo {
  const BackendHealthInfo({
    required this.aiProvider,
    required this.aiProviderLabel,
    required this.sendsImageAbroad,
  });

  final String aiProvider;
  final String aiProviderLabel;
  final bool sendsImageAbroad;
}

class RemoteConsentInfo {
  const RemoteConsentInfo({
    required this.id,
    required this.consentType,
    required this.consentVersion,
    required this.aiProviderName,
    required this.grantedAt,
    this.revokedAt,
    required this.isActive,
  });

  final String id;
  final String consentType;
  final String consentVersion;
  final String aiProviderName;
  final DateTime grantedAt;
  final DateTime? revokedAt;
  final bool isActive;
}

class RemoteExtractedItem {
  const RemoteExtractedItem({
    this.name,
    this.dosage,
    this.frequency,
    this.duration,
    this.instructions,
    required this.frequencyAmbiguous,
    required this.suggestedTimesMinutes,
    required this.needsVerificationFields,
    this.pedagogicalExplanation,
  });

  final String? name;
  final String? dosage;
  final String? frequency;
  final String? duration;
  final String? instructions;
  final bool frequencyAmbiguous;
  final List<int> suggestedTimesMinutes;
  final List<String> needsVerificationFields;
  final String? pedagogicalExplanation;
}

class RemotePrescriptionAnalysis {
  const RemotePrescriptionAnalysis({
    required this.providerName,
    required this.providerLabel,
    required this.disclaimer,
    this.summary,
    required this.items,
  });

  final String providerName;
  final String providerLabel;
  final String disclaimer;
  final String? summary;
  final List<RemoteExtractedItem> items;
}

abstract interface class BackendApiClient {
  Future<String?> getSignedInIdentifier();
  Future<bool> isSignedIn();
  Future<BackendHealthInfo> fetchHealth();
  Future<void> register({required String identifier, required String password});
  Future<void> login({required String identifier, required String password});
  Future<void> logout();
  Future<void> deleteServerAccount();
  Future<RemoteConsentInfo> grantConsent({
    required String consentType,
    required String consentVersion,
  });
  Future<List<RemoteConsentInfo>> listConsents();
  Future<void> revokeConsent(String consentType);
  Future<RemotePrescriptionAnalysis> analyzePrescription({
    required Uint8List imageBytes,
    required String mimeType,
    String locale = 'fr',
  });
}

class DioBackendApiClient implements BackendApiClient {
  DioBackendApiClient(this._store, {Dio? dio}) : _dio = dio ?? _createDio();

  static const String _keyAccess = 'backend_access_token_v1';
  static const String _keyRefresh = 'backend_refresh_token_v1';
  static const String _keyIdentifier = 'backend_account_identifier_v1';

  final SecureKvStore _store;
  final Dio _dio;
  Completer<bool>? _refreshInFlight;

  static Dio _createDio() {
    return Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 35),
        sendTimeout: const Duration(seconds: 25),
      ),
    );
  }

  String _requireBaseUrl() {
    if (AppConfig.isInsecureReleaseApiUrl) {
      throw const NetworkFailure(
        'insecure_api_url',
        'Configuration invalide : HTTPS est obligatoire en version release.',
      );
    }
    final url = AppConfig.validatedApiBaseUrl;
    if (url == null) {
      throw const NetworkFailure(
        'invalid_api_url',
        'Adresse du serveur backend invalide.',
      );
    }
    return '$url/api/v1';
  }

  @override
  Future<String?> getSignedInIdentifier() => _store.read(_keyIdentifier);

  @override
  Future<bool> isSignedIn() async {
    final token = await _store.read(_keyRefresh);
    return token != null && token.isNotEmpty;
  }

  @override
  Future<BackendHealthInfo> fetchHealth() async {
    final base = _requireBaseUrl();
    try {
      final res = await _dio.get<Map<String, dynamic>>('$base/health');
      final data = res.data;
      if (data == null) throw const NetworkFailure();
      return BackendHealthInfo(
        aiProvider: (data['ai_provider'] as String?) ?? 'fake',
        aiProviderLabel: (data['ai_provider_label'] as String?) ?? 'Inconnu',
        sendsImageAbroad: (data['sends_image_abroad'] as bool?) ?? false,
      );
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  @override
  Future<void> register({
    required String identifier,
    required String password,
  }) async {
    final base = _requireBaseUrl();
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '$base/auth/register',
        data: {'identifier': identifier.trim(), 'password': password},
      );
      await _persistTokens(res.data!, identifier.trim().toLowerCase());
      SafeLogger.info('backend', 'registered');
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  @override
  Future<void> login({
    required String identifier,
    required String password,
  }) async {
    final base = _requireBaseUrl();
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '$base/auth/login',
        data: {'identifier': identifier.trim(), 'password': password},
      );
      await _persistTokens(res.data!, identifier.trim().toLowerCase());
      SafeLogger.info('backend', 'logged_in');
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  @override
  Future<void> logout() async {
    final refresh = await _store.read(_keyRefresh);
    if (refresh != null && refresh.isNotEmpty) {
      try {
        final base = _requireBaseUrl();
        await _dio.post<void>(
          '$base/auth/logout',
          data: {'refresh_token': refresh},
        );
      } catch (_) {
        // Toujours purger localement même hors ligne
      }
    }
    await _clearTokens();
  }

  @override
  Future<void> deleteServerAccount() async {
    final base = _requireBaseUrl();
    await _authorizedRequest<void>(
      (token) => _dio.delete<void>(
        '$base/account',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
    await _clearTokens();
    SafeLogger.info('backend', 'server_account_deleted');
  }

  @override
  Future<RemoteConsentInfo> grantConsent({
    required String consentType,
    required String consentVersion,
  }) async {
    final base = _requireBaseUrl();
    final res = await _authorizedRequest<Map<String, dynamic>>(
      (token) => _dio.post<Map<String, dynamic>>(
        '$base/consents',
        data: {
          'consent_type': consentType,
          'consent_version': consentVersion,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
    return _parseConsent(res.data!);
  }

  @override
  Future<List<RemoteConsentInfo>> listConsents() async {
    final base = _requireBaseUrl();
    final res = await _authorizedRequest<List<dynamic>>(
      (token) => _dio.get<List<dynamic>>(
        '$base/consents',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
    final list = res.data ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(_parseConsent)
        .toList();
  }

  @override
  Future<void> revokeConsent(String consentType) async {
    final base = _requireBaseUrl();
    await _authorizedRequest<void>(
      (token) => _dio.delete<void>(
        '$base/consents/$consentType',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      ),
    );
  }

  @override
  Future<RemotePrescriptionAnalysis> analyzePrescription({
    required Uint8List imageBytes,
    required String mimeType,
    String locale = 'fr',
  }) async {
    final base = _requireBaseUrl();
    final ext = mimeType == 'image/png' ? 'png' : 'jpg';
    final res = await _authorizedRequest<Map<String, dynamic>>((token) {
      final formData = FormData.fromMap({
        'locale': locale,
        'image': MultipartFile.fromBytes(
          imageBytes,
          filename: 'prescription.$ext',
          contentType: DioMediaType.parse(mimeType),
        ),
      });
      return _dio.post<Map<String, dynamic>>(
        '$base/prescriptions/analyze',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    });

    final data = res.data;
    if (data == null) {
      throw const NetworkFailure(
        'empty_analysis',
        'Réponse vide du serveur d\'analyse.',
      );
    }

    final rawItems = (data['items'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((m) {
          final rawTimes = (m['suggested_times_minutes'] as List<dynamic>? ?? [])
              .whereType<num>()
              .map((n) => n.toInt())
              .toList();
          final rawNeeds =
              (m['needs_verification_fields'] as List<dynamic>? ?? [])
                  .whereType<String>()
                  .toList();
          final ambiguous = (m['frequency_ambiguous'] as bool?) ?? true;
          return RemoteExtractedItem(
            name: m['name'] as String?,
            dosage: m['dosage'] as String?,
            frequency: m['frequency'] as String?,
            duration: m['duration'] as String?,
            instructions: m['instructions'] as String?,
            frequencyAmbiguous: ambiguous,
            suggestedTimesMinutes: ambiguous ? const [] : rawTimes,
            needsVerificationFields: rawNeeds,
            pedagogicalExplanation: m['pedagogical_explanation'] as String?,
          );
        })
        .toList();

    return RemotePrescriptionAnalysis(
      providerName: (data['provider_name'] as String?) ?? 'unknown',
      providerLabel: (data['provider_label'] as String?) ?? 'Inconnu',
      disclaimer:
          (data['disclaimer'] as String?) ??
          'Explication non vérifiée — consultez un médecin ou un pharmacien.',
      summary: data['summary'] as String?,
      items: rawItems,
    );
  }

  Future<Response<T>> _authorizedRequest<T>(
    Future<Response<T>> Function(String accessToken) call,
  ) async {
    var access = await _store.read(_keyAccess);
    if (access == null || access.isEmpty) {
      final refreshed = await _tryRefresh();
      if (!refreshed) {
        throw const AuthFailure(
          'not_signed_in',
          'Connectez-vous à votre compte pour utiliser l\'analyse d\'ordonnance.',
        );
      }
      access = await _store.read(_keyAccess);
    }

    try {
      return await call(access!);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        final refreshed = await _tryRefresh();
        if (refreshed) {
          final newAccess = await _store.read(_keyAccess);
          try {
            return await call(newAccess!);
          } on DioException catch (retryErr) {
            throw _mapDioError(retryErr);
          }
        }
        await _clearTokens();
        throw const AuthFailure();
      }
      throw _mapDioError(e);
    }
  }

  Future<bool> _tryRefresh() async {
    if (_refreshInFlight != null) {
      return _refreshInFlight!.future;
    }
    final completer = Completer<bool>();
    _refreshInFlight = completer;

    try {
      final refresh = await _store.read(_keyRefresh);
      if (refresh == null || refresh.isEmpty) {
        completer.complete(false);
        return false;
      }
      final base = _requireBaseUrl();
      final res = await _dio.post<Map<String, dynamic>>(
        '$base/auth/refresh',
        data: {'refresh_token': refresh},
      );
      final id = (await _store.read(_keyIdentifier)) ?? '';
      await _persistTokens(res.data!, id);
      completer.complete(true);
      return true;
    } catch (_) {
      completer.complete(false);
      return false;
    } finally {
      _refreshInFlight = null;
    }
  }

  Future<void> _persistTokens(
    Map<String, dynamic> data,
    String identifier,
  ) async {
    final access = data['access_token'] as String?;
    final refresh = data['refresh_token'] as String?;
    if (access == null || refresh == null) {
      throw const AuthFailure('invalid_token_response', 'Réponse serveur invalide.');
    }
    await _store.write(_keyAccess, access);
    await _store.write(_keyRefresh, refresh);
    if (identifier.isNotEmpty) {
      await _store.write(_keyIdentifier, identifier);
    }
  }

  Future<void> _clearTokens() async {
    await _store.delete(_keyAccess);
    await _store.delete(_keyRefresh);
    await _store.delete(_keyIdentifier);
  }

  RemoteConsentInfo _parseConsent(Map<String, dynamic> m) {
    return RemoteConsentInfo(
      id: m['id'] as String,
      consentType: m['consent_type'] as String,
      consentVersion: m['consent_version'] as String,
      aiProviderName: m['ai_provider_name'] as String,
      grantedAt: DateTime.parse(m['granted_at'] as String),
      revokedAt: m['revoked_at'] == null
          ? null
          : DateTime.parse(m['revoked_at'] as String),
      isActive: (m['is_active'] as bool?) ?? false,
    );
  }

  AppFailure _mapDioError(DioException e) {
    final code = e.response?.statusCode;
    final data = e.response?.data;
    final rawDetail = data is Map<String, dynamic> ? data['detail'] : null;
    // FastAPI renvoie une liste (et non un texte) pour les erreurs 422.
    final detail = rawDetail is String ? rawDetail : null;

    if (code == 403) return const ConsentRequiredFailure();
    if (code == 401) {
      return AuthFailure('unauthorized', detail ?? 'Identifiants ou session invalides.');
    }
    if (code == 409) {
      return ValidationFailure(
        detail ?? 'Un compte existe déjà avec cet identifiant.',
        code: 'conflict',
      );
    }
    if (code == 429) {
      return NetworkFailure(
        'rate_limited',
        detail ?? 'Trop de requêtes. Patientez une minute avant de réessayer.',
      );
    }
    if (code == 502 || code == 504) {
      return NetworkFailure(
        'ai_unavailable',
        detail ?? 'Le service d\'analyse n\'a pas pu répondre de façon fiable.',
      );
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return const NetworkFailure();
    }
    return NetworkFailure(
      'http_${code ?? 'unknown'}',
      detail ?? 'Erreur lors de la communication avec le serveur.',
    );
  }
}
