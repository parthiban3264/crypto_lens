import 'package:crypto_lens/viewmodels/auth_viewmodel.dart';
import 'package:crypto_lens/viewmodels/crypto_viewmodel.dart';
import 'package:crypto_lens/viewmodels/profile_viewmodel.dart';
import 'package:crypto_lens/viewmodels/watchlist_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'core/constants/api_constants.dart';
import 'core/network/api_client.dart';
import 'core/routes/api_routes.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/watchlist_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GoogleSignIn.instance.initialize(
    serverClientId: ApiConstants.googleWebClientId,
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>(create: (_) => ApiClient()),
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => CryptoViewModel()),
        ChangeNotifierProvider(
          create: (context) => WatchlistViewModel(
            WatchlistRepository(context.read<ApiClient>()),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              ProfileViewModel(ProfileRepository(context.read<ApiClient>())),
        ),
      ],
      child: const CryptoLensApp(),
    ),
  );
}

class CryptoLensApp extends StatelessWidget {
  const CryptoLensApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CryptoLens',
      theme: ThemeData.dark(),
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
    );
  }
}
