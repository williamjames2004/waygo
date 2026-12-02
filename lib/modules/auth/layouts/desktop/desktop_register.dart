
import 'package:flutter/material.dart';

class DesktopRegister extends StatelessWidget {
  final Widget form;

  const DesktopRegister({
    super.key,
    required this.form,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(35),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1150),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(45),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 75,
                          width: 75,
                          decoration: BoxDecoration(
                            color: colors.onPrimary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Icon(
                            Icons.directions_bus_rounded,
                            size: 42,
                            color: colors.onPrimary,
                          ),
                        ),
                        const SizedBox(height: 35),

                        Text(
                          "WayGO",
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),

                        const SizedBox(height: 15),

                        Text(
                          "Travel smarter. Travel together.",
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 15),

                        Text(
                          "Create your account and make every journey "
                              "simpler with WayGO.",
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.onPrimary.withValues(alpha: 0.75),
                            height: 1.6,
                          ),
                        ),

                        const SizedBox(height: 35),

                        Row(
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              color: colors.onPrimary,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              "Simple. Secure. Convenient.",
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 65),

                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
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