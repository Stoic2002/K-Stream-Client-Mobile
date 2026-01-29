import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/dio_client.dart';

/// Provider for DioClient instance (singleton)
/// DioClient is stateful and should only be instantiated once
final dioClientProvider = Provider<DioClient>((ref) {
  // Keep this provider alive for the lifetime of the app
  ref.keepAlive();
  return DioClient();
});
