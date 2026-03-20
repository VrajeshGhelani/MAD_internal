import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'core/services/encryption_service.dart';
import 'core/services/auth_service.dart';
import 'data/local/card_local_datasource.dart';
import 'data/remote/card_remote_datasource.dart';
import 'data/repositories/card_repository_impl.dart';
import 'presentation/providers/card_provider.dart';
import 'features/auth/providers/auth_provider.dart';
import 'presentation/screens/splash_screen.dart';
import 'data/models/loyalty_card_model.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LoyaltyVaultApp());
}

class LoyaltyVaultApp extends StatefulWidget {
  const LoyaltyVaultApp({super.key});

  @override
  State<LoyaltyVaultApp> createState() => _LoyaltyVaultAppState();
}

class _LoyaltyVaultAppState extends State<LoyaltyVaultApp> {
  late Future<void> _initializationFuture;
  late CardRepositoryImpl _cardRepository;
  late AuthService _authService;

  @override
  void initState() {
    super.initState();
    _initializationFuture = _initApp();
  }

  Future<void> _initApp() async {
    // 1. Initialize Firebase
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    } catch (e) {
      debugPrint('Firebase initialization issue: $e');
    }

    // 2. Initialize Hive
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(LoyaltyCardModelAdapter());
    }

    // 3. Initialize Services
    final encryptionService = EncryptionService();
    await encryptionService.init();
    
    _authService = AuthService();
    final localDataSource = CardLocalDataSource();
    final remoteDataSource = CardRemoteDataSource();

    _cardRepository = CardRepositoryImpl(
      localDataSource: localDataSource,
      remoteDataSource: remoteDataSource,
      encryptionService: encryptionService,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initializationFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(home: Scaffold(body: Center(child: CircularProgressIndicator())));
        }

        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AuthProvider(_authService)),
            ChangeNotifierProvider(create: (_) => CardProvider(_cardRepository)),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'LoyaltyVault',
            themeMode: ThemeMode.system,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff2196F3), brightness: Brightness.light),
              textTheme: GoogleFonts.outfitTextTheme(),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              colorSchemeSeed: const Color(0xff2196F3),
              textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
            ),
            home: const SplashScreen(),
          ),
        );
      },
    );
  }
}
