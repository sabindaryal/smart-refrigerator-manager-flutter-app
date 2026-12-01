import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'features/auth/auth_feature.dart';
import 'features/inventory/inventory_feature.dart';
import 'features/menu/menu_feature.dart';
import 'features/profile/profile_feature.dart';
import 'features/waste/waste_feature.dart';
import 'ui/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final api = await ApiClient.create();
  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        Provider<AuthRepository>(create: (_) => AuthRepository(api)),
        Provider<FoodRepository>(create: (_) => FoodRepository(api)),
        Provider<WasteRepository>(create: (_) => WasteRepository(api)),
        Provider<MenuRepository>(create: (_) => MenuRepository(api)),
        ChangeNotifierProvider(
          create: (context) =>
              AuthViewModel(context.read<AuthRepository>())..restoreSession(),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              InventoryViewModel(context.read<FoodRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => WasteViewModel(context.read<WasteRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => MenuViewModel(context.read<MenuRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => ProfileViewModel(context.read<ApiClient>()),
        ),
      ],
      child: const SmartRefrigeratorApp(),
    ),
  );
}

// Keep the conventional Flutter entry widget name for IDE tooling.
typedef MyApp = SmartRefrigeratorApp;
