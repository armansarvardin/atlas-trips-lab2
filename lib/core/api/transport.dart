import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/io_client.dart';
import 'package:http/http.dart' as http;

http.Client publicTransport() => http.Client();
Future<http.Client> tripsTransport(String host) async {
  if (host != 'localhost:3443') return http.Client();
  final cert = await rootBundle.load('assets/local_mock.pem');
  final context = SecurityContext()
    ..setTrustedCertificatesBytes(
      cert.buffer.asUint8List(cert.offsetInBytes, cert.lengthInBytes),
    );
  return IOClient(HttpClient(context: context));
}
