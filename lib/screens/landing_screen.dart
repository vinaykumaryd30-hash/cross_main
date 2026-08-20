import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';

/// Landing page — mirrors CrossCheck_Landing_page.pdf:
///  Page 1: top nav, hero ("Before You Hire.") with 4 floating stat cards,
///          "Built For Modern Hiring Teams" strip.
///  Page 2: "How It Works — Building Trust In Every Hire" with 4 numbered steps.
class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  final _howItWorksKey = GlobalKey();

  void _scrollToHowItWorks() {
    final ctx = _howItWorksKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            return SingleChildScrollView(
              child: Column(
                children: [
                  _NavBar(wide: wide, onExplore: _scrollToHowItWorks),
                  _Hero(wide: wide, onExplore: _scrollToHowItWorks),
                  Container(key: _howItWorksKey, child: _HowItWorks(wide: wide)),
                  const _Footer(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Nav bar
// ---------------------------------------------------------------------------
class _NavBar extends StatelessWidget {
  const _NavBar({required this.wide, required this.onExplore});
  final bool wide;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: wide ? 64 : 20, vertical: wide ? 24 : 16),
      child: Row(
        children: [
          Image.asset('assets/images/logo_icon.png', width: wide ? 38 : 32, height: wide ? 38 : 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'CrossCheck',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.navyDark, fontWeight: FontWeight.w800, fontSize: wide ? 20 : 16, height: 1.1),
                ),
                Text(
                  'Before You Hire',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.textMuted, fontSize: wide ? 11 : 9.5),
                ),
              ],
            ),
          ),
          if (wide) ...[
            _NavLink('Features', onExplore),
            _NavLink('How It Works', onExplore),
            _NavLink('About Us', onExplore),
            _NavLink('Contact', onExplore),
            const SizedBox(width: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              ),
              onPressed: () => context.go('/login'),
              child: const Text('Login'),
            ),
            const SizedBox(width: 10),
          ] else ...[
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () => context.go('/login'),
              child: const Text('Login', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            ),
            const SizedBox(width: 4),
          ],
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: wide ? 22 : 12, vertical: wide ? 12 : 10),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: TextStyle(fontSize: wide ? 15 : 12.5, fontWeight: FontWeight.w600),
            ),
            onPressed: () => context.go('/register'),
            child: const Text('Request Demo'),
          ),
        ],
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(foregroundColor: AppColors.navyDark),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
    );
  }
}

// ---------------------------------------------------------------------------
// Hero
// ---------------------------------------------------------------------------
class _Hero extends StatelessWidget {
  const _Hero({required this.wide, required this.onExplore});
  final bool wide;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final left = _HeroContent(wide: wide, onExplore: onExplore);
    final right = _HeroGraphic(wide: wide);

    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 64 : 20, wide ? 40 : 20, wide ? 64 : 20, wide ? 60 : 30),
      child: wide
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 6, child: left),
                  const SizedBox(width: 40),
                  Expanded(flex: 5, child: right),
                ],
              ),
            )
          : Column(children: [left, const SizedBox(height: 28), right]),
    );
  }
}

class _HeroContent extends StatelessWidget {
  const _HeroContent({required this.wide, required this.onExplore});
  final bool wide;
  final VoidCallback onExplore;

  static const _builtFor = ['IT Companies', 'Recruitment Agencies', 'Enterprises'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text('HIRING INTELLIGENCE PLATFORM',
            textAlign: wide ? TextAlign.left : TextAlign.center,
            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, letterSpacing: 1.4, fontSize: 12.5)),
        const SizedBox(height: 14),
        Text.rich(
          TextSpan(
            style: TextStyle(fontSize: wide ? 46 : 28, fontWeight: FontWeight.w800, height: 1.2),
            children: const [
              TextSpan(text: 'Before You Hire.\n', style: TextStyle(color: AppColors.primary)),
              TextSpan(text: 'Know The Complete Hiring Risk Before Releasing An Offer Letter.', style: TextStyle(color: AppColors.navyDark)),
            ],
          ),
          textAlign: wide ? TextAlign.left : TextAlign.center,
        ),
        const SizedBox(height: 18),
        Text(
          'CrossCheck Helps Employers Verify Candidate Information, Detect Duplicate Profiles And Active Offers, Assess Hiring Risk, And Predict Joining Probability.',
          textAlign: wide ? TextAlign.left : TextAlign.center,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 15.5, height: 1.55),
        ),
        const SizedBox(height: 26),
        Wrap(
          alignment: wide ? WrapAlignment.start : WrapAlignment.center,
          spacing: 14,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              ),
              onPressed: () => context.go('/register'),
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('Request Demo'),
            ),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.navyDark,
                side: const BorderSide(color: AppColors.border, width: 1.4),
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              ),
              onPressed: onExplore,
              child: const Text('Explore Features'),
            ),
          ],
        ),
        const SizedBox(height: 40),
        Text('BUILT FOR MODERN HIRING TEAMS',
            textAlign: wide ? TextAlign.left : TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700, letterSpacing: 1, fontSize: 11)),
        const SizedBox(height: 10),
        Wrap(
          alignment: wide ? WrapAlignment.start : WrapAlignment.center,
          spacing: 26,
          runSpacing: 8,
          children: _builtFor
              .map((t) => Text(t, style: const TextStyle(color: AppColors.navyDark, fontSize: 14.5, fontWeight: FontWeight.w700)))
              .toList(),
        ),
      ],
    );
  }
}

/// Hero artwork — the real CrossCheck shield + floating stat cards image.
class _HeroGraphic extends StatelessWidget {
  const _HeroGraphic({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: wide ? 0 : 24),
      child: Image.asset('assets/images/hero_graphic.png', fit: BoxFit.contain),
    );
  }
}

// ---------------------------------------------------------------------------
// How It Works
// ---------------------------------------------------------------------------
class _HowItWorks extends StatelessWidget {
  const _HowItWorks({required this.wide});
  final bool wide;

  static const _steps = [
    ['01', 'Add Candidate', 'Capture candidate details and basic information.', Icons.person_add_alt_outlined],
    ['02', 'Verify Information', 'Verify employment, education and identity documents.', Icons.description_outlined],
    ['03', 'Assess Risk', 'Calculate risk score and joining probability.', Icons.verified_user_outlined],
    ['04', 'Make Decision', 'Review report and make confident hiring decisions.', Icons.check_circle_outline],
  ];

  @override
  Widget build(BuildContext context) {
    final art = _TrustArt(wide: wide);
    final content = _HowItWorksContent(wide: wide, steps: _steps);

    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: wide ? 64 : 20, vertical: wide ? 70 : 40),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: art),
                const SizedBox(width: 50),
                Expanded(flex: 6, child: content),
              ],
            )
          : Column(children: [art, const SizedBox(height: 32), content]),
    );
  }
}

/// The real CrossCheck security/identity hologram artwork.
class _TrustArt extends StatelessWidget {
  const _TrustArt({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: wide ? 0.95 : 1.15,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset('assets/images/trust_art.png', fit: BoxFit.cover),
      ),
    );
  }
}

class _HowItWorksContent extends StatelessWidget {
  const _HowItWorksContent({required this.wide, required this.steps});
  final bool wide;
  final List<List<Object>> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('HOW IT WORKS', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, letterSpacing: 1.4, fontSize: 12.5)),
        const SizedBox(height: 10),
        Text('Building Trust In Every Hire', style: TextStyle(color: AppColors.navyDark, fontSize: wide ? 32 : 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        const Text(
          'Capture Candidate Details, Verify Employment, Education And Identity, Calculate Risk And Joining Probability, And Generate A Complete Report.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 14.5, height: 1.55),
        ),
        const SizedBox(height: 28),
        GridView.count(
          crossAxisCount: wide ? 2 : (MediaQuery.of(context).size.width > 560 ? 2 : 1),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: wide ? 1.55 : 1.9,
          children: steps.map((s) {
            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s[0] as String, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 20)),
                  const SizedBox(height: 8),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                    child: Icon(s[3] as IconData, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(height: 10),
                  Text(s[1] as String, style: const TextStyle(color: AppColors.navyDark, fontWeight: FontWeight.w700, fontSize: 14.5)),
                  const SizedBox(height: 3),
                  Expanded(
                    child: Text(s[2] as String,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5, height: 1.3), overflow: TextOverflow.fade),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Footer
// ---------------------------------------------------------------------------
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.navyDark,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
      child: Column(
        children: [
          Text('© 2026 CrossCheck. Secure • Reliable • Professional',
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
        ],
      ),
    );
  }
}
