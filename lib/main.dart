import 'package:flutter/material.dart';

import 'app.dart';
import 'app_scope.dart';
import 'data/repositories/clothes_repository.dart';
import 'data/repositories/favorites_repository.dart';
import 'data/repositories/prefs_repository.dart';
import 'data/services/hive_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();

  runApp(
    AppScope(
      clothes: ClothesRepository(HiveService.clothes),
      favorites: FavoritesRepository(HiveService.collects),
      prefs: PrefsRepository(HiveService.prefs),
      child: const DressingApp(),
    ),
  );
}
