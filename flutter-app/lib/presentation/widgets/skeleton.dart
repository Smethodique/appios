// Nassreddin — new file. Pulsing placeholder blocks shown while a list or a
// card is loading, instead of a spinner (premium follow-up, 2026-11-28).

import 'package:flutter/material.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';

/// Drives one shared pulse for every [SkeletonBox] below it.
class SkeletonPulse extends StatefulWidget {
  final Widget child;
  const SkeletonPulse({super.key, required this.child});

  @override
  State<SkeletonPulse> createState() => _SkeletonPulseState();
}

class _SkeletonPulseState extends State<SkeletonPulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.55, end: 1.0).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: widget.child,
    );
  }
}

class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;
  const SkeletonBox({super.key, this.width, this.height = 14, this.radius = 8});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: AppColors.recess, borderRadius: BorderRadius.circular(radius)),
    );
  }
}

/// Grid of video-card shaped placeholders (Home and the content lists).
class SkeletonVideoGrid extends StatelessWidget {
  final int count;
  final double extent;
  const SkeletonVideoGrid({super.key, this.count = 4, this.extent = 236});

  @override
  Widget build(BuildContext context) {
    return SkeletonPulse(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: count,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          mainAxisExtent: extent,
        ),
        itemBuilder: (_, __) => Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.lgAll, boxShadow: AppShadows.card),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(height: 96, radius: 17, width: double.infinity),
              SizedBox(height: 14),
              Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: SkeletonBox(width: 120)),
              SizedBox(height: 8),
              Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: SkeletonBox(width: 80, height: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
