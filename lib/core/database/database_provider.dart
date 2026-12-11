import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// The single database connection, closed with the app's ProviderScope.
/// Tests override it with an in-memory database.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.device();
  ref.onDispose(database.close);
  return database;
});
