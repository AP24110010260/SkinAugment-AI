// Serverpod's Flutter auth widgets build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../constants.dart';

class LandingAndSignInView extends StatelessWidget {
  const LandingAndSignInView({super.key, this.onAuthenticated});

  final VoidCallback? onAuthenticated;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final hero = _HeroOverview();
        final signInCard = _SignInCard(onAuthenticated: onAuthenticated);

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 40 : 16,
            vertical: isWide ? 36 : 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: hero),
                        const SizedBox(width: 36),
                        Expanded(flex: 5, child: signInCard),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        hero,
                        const SizedBox(height: 24),
                        signInCard,
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _HeroOverview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFE6F4F3),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFFB8DFDC)),
          ),
          child: const Text(
            'EFFICIENTNET-B0 · RESEARCH EDITION',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: Color(0xFF0F766E),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'SkinAugment AI Pro',
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w800,
            height: 1.12,
            color: Color(0xFF123B50),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Explore five-category skincare image classification with confidence '
          'breakdowns, optional Grad-CAM attention heatmaps, and private, '
          'consent-controlled prediction history.',
          style: TextStyle(
            fontSize: 16,
            height: 1.55,
            color: Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: kClassNames
              .map(
                (label) => Chip(
                  label: Text(
                    formatDisplayLabel(label),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF123B50),
                    ),
                  ),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFD6E2EA)),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF123B50),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Wrap(
            spacing: 24,
            runSpacing: 12,
            children: [
              _StatBadge(label: 'Architecture', value: 'EfficientNet-B0'),
              _StatBadge(label: 'Reported Test Acc.', value: '91.95%'),
              _StatBadge(label: 'Input Size', value: '224 × 224'),
              _StatBadge(label: 'Photo Storage', value: 'Consent Only'),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFCD34D)),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: Color(0xFFB45309), size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  kMedicalDisclaimer,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: Color(0xFF92400E),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFFCBD5E1)),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _SignInCard extends StatelessWidget {
  const _SignInCard({this.onAuthenticated});

  final VoidCallback? onAuthenticated;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Sign in or create an account',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF123B50),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Authentication protects the inference API and keeps your '
              'prediction history isolated to your account.',
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),
            SignInWidget(
              client: client,
              onAuthenticated: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Signed in successfully.'),
                  ),
                );
                onAuthenticated?.call();
              },
              onError: (error) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Authentication failed: $error'),
                    backgroundColor: const Color(0xFFB91C1C),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            const Text(
              'Note: In local development, verification codes print to the server '
              'terminal. On Serverpod Cloud, codes are sent by email.',
              style: TextStyle(
                fontSize: 11,
                height: 1.4,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Privacy: Photos are never saved unless you explicitly check '
              'the consent box before prediction. Stored photos live in '
              'private storage and can be deleted anytime.',
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
