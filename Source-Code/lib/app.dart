import "package:material_ui/material_ui.dart";
import "theme/app_theme.dart";
import "theme/theme_controller.dart";
import "features/shell/app_shell.dart";
import "features/splash/splash_screen.dart";
import "app_scope.dart";
import "data/storage_service.dart";
import "data/repositories/relief_request_repository.dart";
import "data/repositories/readiness_guide_repository.dart";
import "data/repositories/triage_session_repository.dart";
import "data/repositories/seed_repository.dart";
import "data/repositories/activity_log_repository.dart";

class NeedoraApp extends StatefulWidget {
  final ThemeController themeController;
  final StorageService storage;
  final ReliefRequestRepository requests;
  final ReadinessGuideRepository guides;
  final TriageSessionRepository triage;
  final SeedRepository seed;
  final ActivityLogRepository? activityLog;
  final bool showSplash;

  const NeedoraApp({
    super.key,
    required this.themeController,
    required this.storage,
    required this.requests,
    required this.guides,
    required this.triage,
    required this.seed,
    this.activityLog,
    this.showSplash = false,
  });

  @override
  State<NeedoraApp> createState() => _NeedoraAppState();
}

class _NeedoraAppState extends State<NeedoraApp> {
  late bool _showingSplash;
  late final ActivityLogRepository _activityLog;

  @override
  void initState() {
    super.initState();
    _showingSplash = widget.showSplash;
    _activityLog = widget.activityLog ?? ActivityLogRepository(widget.storage);
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      storage: widget.storage,
      requests: widget.requests,
      guides: widget.guides,
      triage: widget.triage,
      seed: widget.seed,
      activityLog: _activityLog,
      child: AnimatedBuilder(
        animation: widget.themeController,
        builder: (context, _) {
          return MaterialApp(
            title: "Needora",
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: widget.themeController.mode,
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: _showingSplash
                  ? SplashScreen(
                      key: const ValueKey("splash"),
                      onFinished: () {
                        if (mounted) setState(() => _showingSplash = false);
                      },
                    )
                  : AppShell(
                      key: const ValueKey("shell"),
                      themeController: widget.themeController,
                    ),
            ),
          );
        },
      ),
    );
  }
}
