
import 'package:flutter/material.dart';

class DesktopLogin extends StatelessWidget {
  final Widget form;

  const DesktopLogin({
    super.key,
    required this.form,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 1100,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Brand panel
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(45),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 72,
                          width: 72,
                          decoration: BoxDecoration(
                            color: colors.onPrimary.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            Icons.directions_bus_rounded,
                            size: 40,
                            color: colors.onPrimary,
                          ),
                        ),

                        const SizedBox(height: 35),

                        Text(
                          'WayGO',
                          style: theme.textTheme.displayLarge?.copyWith(
                            color: colors.onPrimary,
                            fontSize: 48,
                            letterSpacing: -1.5,
                          ),
                        ),

                        const SizedBox(height: 14),

                        Text(
                          'Your journey, simplified.',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.w400,
                          ),
                        ),

                        const SizedBox(height: 20),

                        Text(
                          'Book your seats, explore routes and '
                              'travel smarter with WayGO.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.onPrimary.withValues(
                              alpha: 0.75,
                            ),
                            height: 1.7,
                          ),
                        ),

                        const SizedBox(height: 55),

                        Row(
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              color: colors.onPrimary.withValues(
                                alpha: 0.8,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'A simpler way to travel',
                              style: TextStyle(
                                color: colors.onPrimary.withValues(
                                  alpha: 0.8,
                                ),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 55),

                // Login form
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 430,
                      ),
                      child: form,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}