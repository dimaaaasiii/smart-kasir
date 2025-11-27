import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:cashier/constants/api_constants.dart';
import 'package:cashier/providers/auth_provider.dart';
import 'package:cashier/providers/theme_provider.dart';
import 'package:cashier/providers/cart_provider.dart';
import 'package:cashier/providers/product_provider.dart';
import 'package:cashier/screens/login_screen.dart';
import 'package:cashier/screens/home_screen.dart';
import 'package:cashier/screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp.router(
            title: AppConstants.appName,
            theme: ThemeData.light().copyWith(
              primaryColor: Colors.blue,
              colorScheme: const ColorScheme.light(primary: Colors.blue),
            ),
            darkTheme: ThemeData.dark().copyWith(
              primaryColor: Colors.blue,
              colorScheme: const ColorScheme.dark(primary: Colors.blue),
            ),
            themeMode: themeProvider.themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}

final GoRouter _router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
  ],
  redirect: (context, state) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isLoggedIn = authProvider.isAuthenticated;
    final isSplash = state.matchedLocation == '/splash';
    final isLogin = state.matchedLocation == '/login';

    if (isSplash) {
      return isLoggedIn ? '/home' : '/login';
    }

    if (!isLoggedIn && !isLogin) {
      return '/login';
    }

    if (isLoggedIn && isLogin) {
      return '/home';
    }

    return null;
  },
);
