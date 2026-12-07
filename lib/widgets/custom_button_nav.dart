import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iqacs/providers/page_provider.dart';

class CustomBottomNavigationBarWidget extends ConsumerWidget {
  const CustomBottomNavigationBarWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedIndexProvider);
    final pageController = ref.watch(pageControllerProvider);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14.0, 6.0, 14.0, 12.0),
        child: Container(
          height: 76,
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          decoration: BoxDecoration(
            color: const Color(0xFF171717),
            borderRadius: const BorderRadius.all(Radius.circular(14.0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                  'assets/icons/home', 0, selectedIndex, ref, pageController),
              _buildNavItem(
                  'assets/icons/scan', 1, selectedIndex, ref, pageController),
              _buildNavItem(
                  'assets/icons/docs', 2, selectedIndex, ref, pageController),
              _buildNavItem(
                  'assets/icons/user', 3, selectedIndex, ref, pageController),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(String iconBasePath, int index, int selectedIndex,
      WidgetRef ref, PageController pageController) {
    final isSelected = selectedIndex == index;
    final iconPath =
        isSelected ? '$iconBasePath-green.png' : '$iconBasePath-white.png';

    return Flexible(
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(10.0)),
        onTap: () {
          if (selectedIndex == index) return;
          ref.read(selectedIndexProvider.notifier).state = index;
          if (!pageController.hasClients) return;

          final currentPage = pageController.page?.round() ?? selectedIndex;
          final distance = (currentPage - index).abs();

          if (distance <= 1) {
            ref.read(programmaticNavTargetProvider.notifier).state = index;
            pageController
                .animateToPage(
                  index,
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeInOut,
                )
                .whenComplete(() {
              if (ref.read(programmaticNavTargetProvider) == index) {
                ref.read(programmaticNavTargetProvider.notifier).state = null;
              }
            });
          } else {
            // Lompat langsung (misalnya menu 1 -> menu 4) tanpa melewati animasi halaman tengah.
            ref.read(programmaticNavTargetProvider.notifier).state = null;
            pageController.jumpToPage(index);
          }
        },
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: const BorderRadius.all(Radius.circular(10.0)),
          ),
          child: Center(
            child: isSelected
                ? _OutlinedNavIcon(iconPath: iconPath)
                : Image.asset(
                    iconPath,
                    width: 28,
                    height: 28,
                  ),
          ),
        ),
      ),
    );
  }
}

class _OutlinedNavIcon extends StatelessWidget {
  final String iconPath;

  const _OutlinedNavIcon({required this.iconPath});

  static const _offsets = [
    Offset(-1.0, 0),
    Offset(1.0, 0),
    Offset(0, -1.0),
    Offset(0, 1.0),
    Offset(-0.75, -0.75),
    Offset(0.75, -0.75),
    Offset(-0.75, 0.75),
    Offset(0.75, 0.75),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 31,
      height: 31,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          for (final offset in _offsets)
            Transform.translate(
              offset: offset,
              child: Image.asset(
                iconPath,
                width: 28,
                height: 28,
                color: Colors.black,
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
          Image.asset(
            iconPath,
            width: 28,
            height: 28,
          ),
        ],
      ),
    );
  }
}
