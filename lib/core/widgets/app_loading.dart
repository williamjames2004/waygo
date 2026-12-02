
import 'package:flutter/material.dart';

class WayGoLoading extends StatefulWidget {
  final String message;
  final double size;

  const WayGoLoading({
    super.key,
    this.message = "Please wait...",
    this.size = 35,
  });

  @override
  State<WayGoLoading> createState() => _WayGoLoadingState();
}

class _WayGoLoadingState extends State<WayGoLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _busAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);

    _busAnimation = Tween<double>(
      begin: -5,
      end: 5,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Container(
        width: 270,
        padding: const EdgeInsets.symmetric(
          horizontal: 28,
          vertical: 30,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: colors.outlineVariant,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: 0.12),
              blurRadius: 30,
              spreadRadius: 2,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _busAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _busAnimation.value),
                  child: child,
                );
              },
              child: Container(
                height: 76,
                width: 76,
                decoration: BoxDecoration(
                  color: colors.onSurface,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  Icons.directions_bus_rounded,
                  color: colors.surface,
                  size: 42,
                ),
              ),
            ),

            const SizedBox(height: 25),

            Text(
              "WAYGO",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: 170,
              child: LinearProgressIndicator(
                minHeight: 4,
                borderRadius: BorderRadius.circular(10),
                backgroundColor: colors.surfaceContainerHighest,
                color: colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WayGoLoadingOverlay extends StatelessWidget {
  final Widget child;
  final bool isLoading;
  final String message;

  const WayGoLoadingOverlay({
    super.key,
    required this.child,
    required this.isLoading,
    this.message = "Please wait...",
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Stack(
      children: [
        child,

        if (isLoading) ...[
          ModalBarrier(
            dismissible: false,
            color: colors.scrim.withValues(alpha: 0.45),
          ),

          WayGoLoading(
            message: message,
          ),
        ],
      ],
    );
  }
}