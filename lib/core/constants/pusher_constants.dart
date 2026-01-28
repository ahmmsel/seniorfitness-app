// Hardcoded Pusher configuration for local testing.
// Replace these values with your real Pusher credentials before shipping.
import 'package:app/core/api/endpoint.dart';
import '../../data/models/pusher_config.dart';

/// Pusher API credentials
const String kPusherAppKey = 'f1c2d6addd8373ab72d0';
const String kPusherCluster = 'eu';

/// API URL constant for broadcasting auth endpoint
/// This should match your Laravel backend URL
const String kApiBaseUrl = Endpoint.baseUrl;
const String kPusherAuthEndpoint = '${kApiBaseUrl}broadcasting/auth';

/// Get Pusher configuration
/// Returns null if credentials are not configured
PusherConfig? getHardcodedPusherConfig() {
  if (kPusherAppKey.isEmpty || kPusherAppKey == 'YOUR_PUSHER_APP_KEY') {
    return null;
  }

  return PusherConfig(
    appKey: kPusherAppKey,
    cluster: kPusherCluster,
    authEndpoint: kPusherAuthEndpoint,
  );
}
