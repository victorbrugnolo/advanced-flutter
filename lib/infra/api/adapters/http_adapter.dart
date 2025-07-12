import 'dart:convert';

import 'package:advanced_flutter/domain/entities/domain_error.dart';
import 'package:advanced_flutter/infra/api/clients/http_get_client.dart';
import 'package:advanced_flutter/infra/types/json.dart';
import 'package:dartx/dartx.dart';
import 'package:http/http.dart';

final class HttpAdapter implements HttpGetClient {
  final Client client;

  const HttpAdapter({required this.client});

  @override
  Future<T> get<T>({
    required String url,
    Json? headers,
    Map<String, String?>? params,
    Map<String, String>? qs,
  }) async {
    final response = await client.get(
      _buildUri(url: url, params: params, qs: qs),
      headers: _buildHeaders(headers),
    );
    return _handleResponse<T>(response);
  }

  T _handleResponse<T>(Response response) {
    switch (response.statusCode) {
      case 200:
        {
          final data = jsonDecode(response.body);
          return (T == JsonArray)
              ? data.map<Json>((e) => e as Json).toList()
              : data;
        }
      case 204:
        return null as T;
      case 401:
        throw DomainError.sessionExpired;
      default:
        throw DomainError.unexpected;
    }
  }

  Uri _buildUri({
    required String url,
    Map<String, String?>? params,
    Map<String, String>? qs,
  }) {
    url =
        params?.keys
            .fold(
              url,
              (result, key) => result.replaceFirst(':$key', params[key] ?? ''),
            )
            .removeSuffix('/') ??
        url;

    url =
        qs?.keys
            .fold('$url?', (result, key) => '$result$key=${qs[key]}&')
            .removeSuffix('&') ??
        url;

    return Uri.parse(url);
  }

  Map<String, String> _buildHeaders(Json? headers) {
    final defaultHeaders = {
      'content-type': 'application/json',
      'accept': 'application/json',
    };
    return defaultHeaders..addAll({
      for (final key in (headers ?? {}).keys) key: headers![key].toString(),
    });
  }
}
