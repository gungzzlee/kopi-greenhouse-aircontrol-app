import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iqacs/constants/api_constant.dart';
import 'package:iqacs/functions/diagnosa_label.dart';
import 'package:iqacs/models/model_data_predict.dart';
import 'package:iqacs/providers/diagnosa_provider.dart';
import 'package:iqacs/screens/detail_analytic_screen.dart';
import 'package:shimmer/shimmer.dart';

String _formatAccuracy(String raw) {
  final parsed = double.tryParse(raw.replaceAll('%', '').trim()) ?? 0.0;
  return '${parsed.toStringAsFixed(2)}%';
}

String _formatTitle(String raw) => diagnosaLabel(raw);

class AnalyticScreen extends ConsumerWidget {
  const AnalyticScreen({super.key});

  static const _tabs = [
    (label: 'Semua', filterKey: 'semua'),
    (label: 'Miner', filterKey: 'miner'),
    (label: 'Phoma', filterKey: 'phoma'),
    (label: 'Sehat', filterKey: 'health'),
    (label: 'Rust', filterKey: 'rust'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentAsync = ref.watch(getResultDataDiagnosaProvider('recent'));

    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.black,
            ),
          ),
          title: Text(
            'Riwayat Analisis',
            style: GoogleFonts.roboto(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),
        body: SafeArea(
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                          top: 12.0, left: 20.0, right: 20.0),
                      child: Text(
                        'Terbaru',
                        style: GoogleFonts.poppins(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 210,
                      child: recentAsync.when(
                        data: (data) {
                          if (data is SuccessListResponsePredict) {
                            final listData = data.data;
                            if (listData.isEmpty) {
                              return const Center(child: Text('Data Kosong!'));
                            }
                            return ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20.0, vertical: 14.0),
                              itemCount: listData.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 10.0),
                              itemBuilder: (context, index) {
                                final item = listData[index];
                                return _RecentDiagnosaCard(item: item);
                              },
                            );
                          } else if (data is ErrorResponsePredict) {
                            return _InlineRetry(
                              message: data.message,
                              onRetry: () => ref.invalidate(
                                  getResultDataDiagnosaProvider('recent')),
                            );
                          }
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                        error: (_, __) => _InlineRetry(
                          message: 'Gagal memuat diagnosa terbaru.',
                          onRetry: () => ref
                              .invalidate(getResultDataDiagnosaProvider('recent')),
                        ),
                        loading: () => ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20.0, vertical: 14.0),
                          itemCount: 4,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10.0),
                          itemBuilder: (_, __) => Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Container(
                              width: 132,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(15.0),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _PinnedTabBarDelegate(
                  TabBar(
                    indicatorColor: const Color(0xFFBFFA01),
                    isScrollable: true,
                    tabAlignment: TabAlignment.center,
                    labelColor: Colors.black,
                    indicatorWeight: 5,
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    unselectedLabelColor: const Color(0xFF9C9C9C),
                    tabs: [
                      for (final tab in _tabs)
                        Tab(
                          child: Text(
                            tab.label,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
            body: TabBarView(
              children: [
                for (final tab in _tabs)
                  _DiagnosaGridTab(filterKey: tab.filterKey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PinnedTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  const _PinnedTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedTabBarDelegate oldDelegate) {
    return oldDelegate.tabBar != tabBar;
  }
}

class _RecentDiagnosaCard extends StatelessWidget {
  final DataPredict item;

  const _RecentDiagnosaCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(15.0),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailAnalyticScreen(id: item.id.toString()),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15.0),
        child: SizedBox(
          width: 132,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                '${ApiConstants.fotoDiagnosaPath}${item.file}',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFFE8E8E8),
                  child: const Icon(
                    Icons.image_not_supported_outlined,
                    color: Color(0xFF7B889B),
                    size: 32,
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  height: 74,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.72),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTitle(item.diagnosa),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 15.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        _formatAccuracy(item.keakuratan),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiagnosaGridTab extends ConsumerWidget {
  final String filterKey;

  const _DiagnosaGridTab({required this.filterKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(getResultDataDiagnosaProvider(filterKey));
    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width >= 600 ? 3 : 2;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(getResultDataDiagnosaProvider(filterKey));
        ref.invalidate(getResultDataDiagnosaProvider('recent'));
      },
      child: asyncData.when(
        data: (data) {
          if (data is SuccessListResponsePredict) {
            final listData = data.data;
            if (listData.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 80),
                  Center(child: Text('Data Kosong!')),
                ],
              );
            }

            return MasonryGridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
              mainAxisSpacing: 12,
              crossAxisSpacing: 10,
              itemCount: listData.length,
              gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
              ),
              itemBuilder: (context, index) {
                final item = listData[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailAnalyticScreen(
                          id: item.id.toString(),
                        ),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15.0),
                        child: AspectRatio(
                          aspectRatio: index.isEven ? 0.9 : 1.1,
                          child: Image.network(
                            '${ApiConstants.fotoDiagnosaPath}${item.file}',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: const Color(0xFFE8E8E8),
                              child: const Icon(
                                Icons.image_not_supported_outlined,
                                color: Color(0xFF7B889B),
                                size: 32,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6.0),
                      Text(
                        '(${item.id}) ${_formatTitle(item.diagnosa)}, ${_formatAccuracy(item.keakuratan)} Accuracy',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          } else if (data is ErrorResponsePredict) {
            return _InlineRetry(
              message: data.message,
              onRetry: () =>
                  ref.invalidate(getResultDataDiagnosaProvider(filterKey)),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
        error: (_, __) => _InlineRetry(
          message: 'Gagal memuat riwayat diagnosa.',
          onRetry: () =>
              ref.invalidate(getResultDataDiagnosaProvider(filterKey)),
        ),
        loading: () => MasonryGridView.builder(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
          mainAxisSpacing: 12,
          crossAxisSpacing: 10,
          itemCount: 6,
          gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
          ),
          itemBuilder: (context, index) => Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              height: index.isEven ? 160 : 135,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(15.0),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InlineRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _InlineRetry({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.red,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: onRetry,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
