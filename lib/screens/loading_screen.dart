import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../widgets/backgrounds.dart';
import '../widgets/openblast_logo.dart';

/// Branded launch loading screen displaying OpenBlast, a spinning loader,
/// and developer credit "Developer Sunandar3221".
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return RoyalBlueBackdrop(
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              const Spacer(flex: 4),
              const OpenBlastLogo(),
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
              // Spinning loading indicator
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
                'Memuat permainan...',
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
                  'Developer Sunandar3221',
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
