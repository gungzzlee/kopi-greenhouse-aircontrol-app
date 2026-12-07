import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

Widget cardInformationSuhuHomeShimmerEffect() {
  return LayoutBuilder(
    builder: (context, constraints) {
      final textScale = MediaQuery.textScalerOf(context).scale(1.0);
      final stackVertically = constraints.maxWidth < 300 ||
          (textScale > 1.45 && constraints.maxWidth < 380);

      if (stackVertically) {
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SensorCardShimmer(),
            SizedBox(height: 10),
            _SensorCardShimmer(),
          ],
        );
      }

      return const IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _SensorCardShimmer()),
            SizedBox(width: 10),
            Expanded(child: _SensorCardShimmer()),
          ],
        ),
      );
    },
  );
}

class _SensorCardShimmer extends StatelessWidget {
  const _SensorCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        padding: const EdgeInsets.all(14.0),
        decoration: const BoxDecoration(
          color: Color(0xFFE8E8E8),
          borderRadius: BorderRadius.all(Radius.circular(20.0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: Container(
                width: 50,
                height: 50,
                padding: const EdgeInsets.all(5.0),
                decoration: const BoxDecoration(
                  color: Color(0xFF171717),
                ),
                child: Center(
                  child: Container(
                    width: 30,
                    height: 30,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            FractionallySizedBox(
              widthFactor: 0.72,
              child: Container(
                height: 24,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            FractionallySizedBox(
              widthFactor: 0.55,
              child: Container(
                height: 15,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 5),
            FractionallySizedBox(
              widthFactor: 0.85,
              child: Container(
                height: 15,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
