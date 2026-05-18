// main.dart
// FitCache App er core initial bootstrapper.
// Hive cache setup, Supabase database client initialization, Riverpod scopes abong routing configs active kore.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'services/bootstrap/app_initializer.dart';
import 'routes/app_routes.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_typography.dart';
import 'core/constants/app_radius.dart';

import 'core/providers/theme_provider.dart';

void main() async {
  // Ensure widget bindings are active first
  WidgetsFlutterBinding.ensureInitialized();

  // Run the core synchronous/asynchronous bootstrapper sequence
  final result = await AppInitializer.initialize();

  runApp(
    ProviderScope(
      child: FitCacheApp(initResult: result),
    ),
  );
}

class FitCacheApp extends ConsumerStatefulWidget {
  final InitializationResult initResult;
  const FitCacheApp({super.key, required this.initResult});

  @override
  ConsumerState<FitCacheApp> createState() => _FitCacheAppState();
}

class _FitCacheAppState extends ConsumerState<FitCacheApp> {
  late InitializationResult _result;
  bool _isRetrying = false;

  @override
  void initState() {
    super.initState();
    _result = widget.initResult;
  }

  Future<void> _handleRetry() async {
    setState(() {
      _isRetrying = true;
    });

    final retryResult = await AppInitializer.initialize();

    setState(() {
      _result = retryResult;
      _isRetrying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    // --- Premium Startup Failure Screen ---
    if (!_result.isSuccess) {
      return MaterialApp(
        title: 'FitCache - Startup Failure',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.light,
        theme: ThemeData(
          brightness: Brightness.light,
          scaffoldBackgroundColor: AppColors.lightBg,
        ),
        home: Scaffold(
          backgroundColor: AppColors.lightBg,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppRadius.lgBorder,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        color: AppColors.error,
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Startup Configuration Failed",
                        style: AppTypography.headlineMd(color: AppColors.lightTextPrimary),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _result.errorMessage ?? "An unexpected initialization error occurred.",
                        style: AppTypography.bodyMd(color: AppColors.lightTextSecondary),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isRetrying ? null : _handleRetry,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.emeraldPrimary,
                            foregroundColor: Colors.white,
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppRadius.mdBorder,
                            ),
                          ),
                          child: _isRetrying
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  "Retry Connection",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    // --- Premium Emerald Light Theme Configurations ---
    final ThemeData lightTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.emeraldPrimary,
      scaffoldBackgroundColor: AppColors.lightBg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.emeraldPrimary,
        secondary: AppColors.emeraldLight,
        surface: AppColors.lightSurface,
        outline: AppColors.lightOutline,
        error: AppColors.error,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightBg,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.headlineMd(color: AppColors.lightTextPrimary),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.lgBorder),
      ),
      fontFamily: AppTypography.fontFamily,
      textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme),
    );

    // --- Premium Emerald Dark Theme Configurations ---
    final ThemeData darkTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: AppColors.emeraldPrimary,
      scaffoldBackgroundColor: AppColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.emeraldPrimary,
        secondary: AppColors.emeraldLight,
        surface: AppColors.darkSurface,
        outline: AppColors.darkOutline,
        error: AppColors.error,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBg,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.headlineMd(color: AppColors.darkTextPrimary),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.lgBorder),
      ),
      fontFamily: AppTypography.fontFamily,
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
    );

    return MaterialApp.router(
      title: 'FitCache - Track Smart',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
    );
  }
}
