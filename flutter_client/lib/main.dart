import 'package:flutter/material.dart';

import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'services/api_client.dart';
import 'services/token_storage.dart';
import 'state/auth_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FinMateApp());
}

class FinMateApp extends StatefulWidget {
  const FinMateApp({super.key});

  @override
  State<FinMateApp> createState() => _FinMateAppState();
}

class _FinMateAppState extends State<FinMateApp> {
  late final TokenStorage _tokenStorage;
  late final ApiClient _apiClient;
  late final AuthController _authController;

  @override
  void initState() {
    super.initState();
    _tokenStorage = TokenStorage();
    _apiClient = ApiClient(tokenStorage: _tokenStorage);
    _authController = AuthController(
      tokenStorage: _tokenStorage,
      apiClient: _apiClient,
    );
    _authController.init();
  }

  @override
  void dispose() {
    _apiClient.dispose();
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinMate',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
      ),
      home: ListenableBuilder(
        listenable: _authController,
        builder: (context, _) {
          if (!_authController.isInitialized) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (!_authController.isAuthenticated) {
            return LoginPage(authController: _authController);
          }

          return HomePage(
            authController: _authController,
            apiClient: _apiClient,
          );
        },
      ),
    );
  }
}
