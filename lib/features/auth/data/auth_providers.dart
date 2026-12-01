import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_service.dart';

/// The app's [AuthService]. `main.dart` overrides it with the Supabase one;
/// tests override it with a fake.
final authServiceProvider = Provider<AuthService>(
  (ref) => throw UnimplementedError('Override authServiceProvider in main()'),
);
