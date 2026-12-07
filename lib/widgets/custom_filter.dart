import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/providers/filter_sensor_provider.dart';
import 'package:iqacs/providers/get_temp_humidity_provider.dart';

class CustomFilterSuhuInformation extends ConsumerWidget {
  const CustomFilterSuhuInformation({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sensorData = ref.watch(sensorDataProvider);
    final selectedIndex = ref.watch(selectedIndexProvider);

    if (sensorData.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8.0),
      decoration: const BoxDecoration(
        color: Color(0xFFE8E8E8),
        borderRadius: BorderRadius.all(Radius.circular(10.0)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final useRow =
              sensorData.length <= 3 && constraints.maxWidth >= 220;

          if (useRow) {
            return Row(
              children: [
                for (int index = 0; index < sensorData.length; index++) ...[
                  if (index > 0) const SizedBox(width: 5.0),
                  Expanded(
                    child: _FilterItem(
                      label: sensorData[index],
                      isSelected: selectedIndex == index,
                      onTap: () => _selectDevice(ref, index),
                    ),
                  ),
                ],
              ],
            );
          }

          return Wrap(
            spacing: 5.0,
            runSpacing: 8.0,
            children: [
              for (int index = 0; index < sensorData.length; index++)
                _FilterItem(
                  label: sensorData[index],
                  isSelected: selectedIndex == index,
                  onTap: () => _selectDevice(ref, index),
                ),
            ],
          );
        },
      ),
    );
  }

  void _selectDevice(WidgetRef ref, int index) {
    ref.read(selectedIndexProvider.notifier).state = index;
    if (ref.read(sensorDataApiProvider(index + 1)).hasError) {
      ref.invalidate(sensorDataApiProvider(index + 1));
    }
  }
}

class _FilterItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10.0),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF171717) : Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(10.0)),
        ),
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: isSelected ? Colors.white : const Color(0xFF171717),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
