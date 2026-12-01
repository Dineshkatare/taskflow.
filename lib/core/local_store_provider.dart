import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'local_store.dart';

/// The app's local data. Starts with sample data; tests override it with an
/// empty or custom [LocalStore].
final localStoreProvider = Provider<LocalStore>(
  (ref) => LocalStore.withSampleData(),
);
