import 'package:flutter/material.dart';

class LoadingShimmer extends StatelessWidget {
  const LoadingShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? const Color(0xFF2D2D3A) : Colors.grey[200]!;
    final highlightColor = isDark ? const Color(0xFF3D3D4A) : Colors.grey[50]!;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title shimmer
          _shimmerBox(width: 200, height: 24, baseColor: baseColor, highlightColor: highlightColor),
          const SizedBox(height: 20),

          // Horizontal cards shimmer
          SizedBox(
            height: 220,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 4,
              itemBuilder: (_, __) => Container(
                width: 160,
                margin: const EdgeInsets.only(right: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _shimmerBox(width: 160, height: 140, baseColor: baseColor, highlightColor: highlightColor,
                        borderRadius: 18),
                    const SizedBox(height: 10),
                    _shimmerBox(width: 120, height: 14, baseColor: baseColor, highlightColor: highlightColor),
                    const SizedBox(height: 6),
                    _shimmerBox(width: 80, height: 12, baseColor: baseColor, highlightColor: highlightColor),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // List items shimmer
          ...List.generate(3, (_) => Container(
            margin: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                _shimmerBox(width: 65, height: 90, baseColor: baseColor, highlightColor: highlightColor,
                    borderRadius: 12),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _shimmerBox(width: double.infinity, height: 14, baseColor: baseColor, highlightColor: highlightColor),
                      const SizedBox(height: 8),
                      _shimmerBox(width: 150, height: 12, baseColor: baseColor, highlightColor: highlightColor),
                      const SizedBox(height: 8),
                      _shimmerBox(width: 80, height: 10, baseColor: baseColor, highlightColor: highlightColor),
                    ],
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _shimmerBox({
    required double width,
    required double height,
    required Color baseColor,
    required Color highlightColor,
    double borderRadius = 8,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1500),
      builder: (context, value, child) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              colors: [baseColor, highlightColor, baseColor],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}
