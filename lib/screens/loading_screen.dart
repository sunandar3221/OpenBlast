import 'package:material_ui/material_ui.dart';
import '../services/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/backgrounds.dart';
import '../widgets/openblast_logo.dart';

/// Branded launch loading screen displaying OpenBlast, a spinning loader,
/// and developer credit.
class LoadingScreen extends StatelessWidget {
  final AppStrings strings;

  const LoadingScreen({
    super.key,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    return RoyalBlueBackdrop(
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              const Spacer(flex: 4),
              OpenBlastLogo(subtitle: strings.logoSubtitle),
              const SizedBox(height: 18),
              const Text(
                'OpenBlast',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: 42,
                height: 42,
                child: CircularProgressIndicator(
                  strokeWidth: 4.0,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                strings.loadingGame,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.8),
                  letterSpacing: 0.4,
                ),
              ),
              const Spacer(flex: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 28),
                child: Text(
                  strings.developerCredit,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.88),
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
