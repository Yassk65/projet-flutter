import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sante_faso/core/errors/app_failure.dart';
import 'package:sante_faso/core/network/backend_api_client.dart';

import 'support/test_app.dart';

typedef _Reply = (int, Object?);

/// Remplace le réseau : chaque requête reçoit la réponse de [handler].
class _FakeServer implements HttpClientAdapter {
  _FakeServer(this.handler);

  final _Reply Function(RequestOptions request) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = handler(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _tokens = {'access_token': 'acces-1', 'refresh_token': 'refresh-1'};

void main() {
  (DioBackendApiClient, _FakeServer) build(
    _Reply Function(RequestOptions) handler,
  ) {
    final server = _FakeServer(handler);
    final dio = Dio()..httpClientAdapter = server;
    return (DioBackendApiClient(MemoryKvStore(), dio: dio), server);
  }

  Future<void> login(DioBackendApiClient api) =>
      api.login(identifier: 'Patient@Test.bf', password: 'motdepasse');

  final image = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0x00]);

  test('lit la réponse JSON de /health', () async {
    final (api, _) = build(
      (_) => (
        200,
        {
          'status': 'ok',
          'ai_provider': 'fake',
          'ai_provider_label': 'Démonstration',
          'sends_image_abroad': false,
        },
      ),
    );
    final health = await api.fetchHealth();
    expect(health.aiProvider, 'fake');
    expect(health.aiProviderLabel, 'Démonstration');
    expect(health.sendsImageAbroad, isFalse);
  });

  test('conserve la session après connexion', () async {
    final (api, _) = build((_) => (200, _tokens));
    await login(api);
    expect(await api.isSignedIn(), isTrue);
    expect(await api.getSignedInIdentifier(), 'patient@test.bf');
  });

  test('lit une analyse et ignore les horaires d\'une fréquence ambiguë', () async {
    final (api, server) = build((r) {
      if (r.path.endsWith('/auth/login')) return (200, _tokens);
      return (
        200,
        {
          'provider_name': 'fake',
          'provider_label': 'Démonstration',
          'disclaimer': 'Non vérifiée',
          'summary': null,
          'items': [
            {
              'name': 'Metformine',
              'dosage': '500 mg',
              'frequency_ambiguous': false,
              'suggested_times_minutes': [480, 1200],
              'needs_verification_fields': <String>[],
            },
            {
              'name': null,
              'frequency_ambiguous': true,
              'suggested_times_minutes': [480],
              'needs_verification_fields': ['name'],
            },
          ],
        },
      );
    });
    await login(api);
    final result = await api.analyzePrescription(
      imageBytes: image,
      mimeType: 'image/jpeg',
    );
    expect(server.requests.last.headers['Authorization'], 'Bearer acces-1');
    expect(result.items.first.suggestedTimesMinutes, [480, 1200]);
    expect(result.items.last.name, isNull);
    expect(result.items.last.suggestedTimesMinutes, isEmpty);
  });

  test('jeton expiré : rafraîchit la session puis rejoue la requête', () async {
    final (api, server) = build((r) {
      if (r.path.endsWith('/auth/login')) return (200, _tokens);
      if (r.path.endsWith('/auth/refresh')) {
        return (
          200,
          {'access_token': 'acces-2', 'refresh_token': 'refresh-2'},
        );
      }
      return r.headers['Authorization'] == 'Bearer acces-2'
          ? (200, <Object>[])
          : (401, {'detail': 'expiré'});
    });
    await login(api);
    expect(await api.listConsents(), isEmpty);
    expect(server.requests.last.headers['Authorization'], 'Bearer acces-2');
  });

  test('session révoquée : déconnecte l\'utilisateur', () async {
    final (api, _) = build(
      (r) => r.path.endsWith('/auth/login')
          ? (200, _tokens)
          : (401, {'detail': 'révoquée'}),
    );
    await login(api);
    await expectLater(api.listConsents(), throwsA(isA<AuthFailure>()));
    expect(await api.isSignedIn(), isFalse);
  });

  group('traduit les erreurs du serveur', () {
    final cases = <int, Matcher>{
      401: isA<AuthFailure>(),
      403: isA<ConsentRequiredFailure>(),
      409: isA<ValidationFailure>(),
      429: isA<NetworkFailure>().having((e) => e.code, 'code', 'rate_limited'),
      500: isA<NetworkFailure>().having((e) => e.code, 'code', 'http_500'),
      504: isA<NetworkFailure>().having((e) => e.code, 'code', 'ai_unavailable'),
    };
    for (final c in cases.entries) {
      test('HTTP ${c.key}', () async {
        final (api, _) = build((_) => (c.key, {'detail': 'message'}));
        await expectLater(login(api), throwsA(c.value));
      });
    }

    test('HTTP 422 : `detail` est une liste (non-régression)', () async {
      final (api, _) = build(
        (_) => (
          422,
          {
            'detail': [
              {'msg': 'Field required'},
            ],
          },
        ),
      );
      await expectLater(login(api), throwsA(isA<NetworkFailure>()));
    });

    test('réseau coupé', () async {
      final (api, _) = build(
        (r) => throw DioException.connectionError(
          requestOptions: r,
          reason: 'hors ligne',
        ),
      );
      await expectLater(
        api.fetchHealth(),
        throwsA(
          isA<NetworkFailure>().having((e) => e.code, 'code', 'network_error'),
        ),
      );
    });
  });
}
