import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this.client, {
    required this.host,
    this.store,
    this.localHttp = false,
    this.timeout = const Duration(seconds: 10),
  });
  final http.Client client;
  final String host;
  final SecureStore? store;
  final bool localHttp;
  final Duration timeout;

  Future<void> signIn(String email, String password) async {
    final raw = await request(
      'POST',
      '/session',
      authorize: false,
      body: {'email': email, 'password': password},
    );
    if (raw case {'token': final String token} when token.isNotEmpty) {
      await store!.saveToken(token);
    } else {
      throw const BadResponseException('session.token');
    }
  }

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    List<int> accept = const [200],
    bool authorize = true,
  }) async {
    final uri = localHttp
        ? Uri.http(host, path, query)
        : Uri.https(host, path, query);
    final req = http.Request(method, uri)
      ..headers['Accept'] = 'application/json';
    if (authorize && store != null) {
      final token = await store?.readToken();
      if (token != null) req.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      req.headers['Content-Type'] = 'application/json';
      req.body = jsonEncode(body);
    }
    final watch = Stopwatch()..start();
    int? status;
    try {
      final res = await _send(req);
      status = res.statusCode;
      _check(status, accept);
      if (status == 204 || method == 'DELETE') return null;
      return _decode(res, path);
    } finally {
      if (kDebugMode) {
        dev.log(
          '$method ${uri.path} ${status ?? "transport failure"} ${watch.elapsedMilliseconds}ms',
          name: 'api',
        );
      }
    }
  }

  Future<http.Response> _send(http.Request req) async {
    try {
      return await client
          .send(req)
          .then(http.Response.fromStream)
          .timeout(timeout);
    } on TimeoutException {
      throw const NoConnectionException();
    } on IOException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  void _check(int status, List<int> accept) {
    if (accept.contains(status)) return;
    throw switch (status) {
      401 || 403 => const UnauthorizedException(),
      404 => const NotFoundException(),
      >= 500 => ServerException(status),
      _ => ClientException(status),
    };
  }

  dynamic _decode(http.Response res, String path) {
    try {
      return jsonDecode(utf8.decode(res.bodyBytes));
    } on FormatException {
      throw BadResponseException('$path JSON');
    }
  }
}
