import 'dart:async';

import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';
import 'package:skinaugmentpro_client/skinaugmentpro_client.dart';

/// Server API URL resolved from `--dart-define=SERVER_URL=...`,
/// `assets/config.json` (served dynamically by Serverpod's AppConfigRoute),
/// or `http://localhost:8080/` as fallback.
final serverUrl = getServerUrl();

/// Global Serverpod client shared across the Flutter Web application.
/// Flutter ONLY communicates with Serverpod — never directly with FastAPI.
late final Client client;

Future<void> initializeClient() async {
  client = Client(await serverUrl)
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager();
  unawaited(client.auth.initialize());
}
