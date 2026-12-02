
import 'package:flutter/material.dart';

class MobileLogin extends StatelessWidget {
  final Widget form;

  const MobileLogin({
    super.key,
    required this.form,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 35,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 480,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // WayGO branding
              Container(
                height: 76,
                width: 76,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(23),
                ),
                child: Icon(
                  Icons.directions_bus_rounded,
                  size: 42,
                  color: colors.onPrimary,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'WayGO',
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: 32,
                  letterSpacing: -1,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Your journey, simplified.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 35),

              // Login form card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: colors.outlineVariant,
                  ),
                ),
                child: form,
              ),

              const SizedBox(height: 25),

              Text(
                'Travel smarter. Travel together.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}