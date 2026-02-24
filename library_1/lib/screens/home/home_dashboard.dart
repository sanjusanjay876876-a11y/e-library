import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../config/theme.dart';
import '../../models/resource_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/resource_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/resource_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/loading_shimmer.dart';
import '../notifications/notifications_screen.dart';
import '../resource/resource_detail_screen.dart';

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openResource(ResourceModel resource) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResourceDetailScreen(resource: resource),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final resourceProvider = context.watch<ResourceProvider>();
    final notificationProvider = context.watch<NotificationProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userName = authProvider.user?.name ?? 'Reader';

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ─── Header ───
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => Scaffold.of(context).openDrawer(),
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  margin: const EdgeInsets.only(right: 14),
                                  decoration: BoxDecoration(
                                    color: isDark ? AppTheme.darkCard : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: isDark
                                        ? []
                                        : [
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha: 0.05),
                                              blurRadius: 12,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                  ),
                                  child: Icon(Icons.menu_rounded, 
                                    color: isDark ? Colors.white : AppTheme.primaryBlue, size: 22),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'Hello, $userName 👋',
                                  style: GoogleFonts.inter(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: isDark ? Colors.white : AppTheme.primaryBlue,
                                    letterSpacing: -0.5,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'What would you like to read today?',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.grey[400] : Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkCard : Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: isDark
                              ? []
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                        ),
                        child: Badge(
                          backgroundColor: AppTheme.accentTeal,
                          isLabelVisible: notificationProvider.unreadCount > 0,
                          label: Text('${notificationProvider.unreadCount}',
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          child: Icon(Icons.notifications_rounded,
                              color: isDark ? Colors.white : AppTheme.primaryBlue, size: 24),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ─── Search Bar ───
            SliverToBoxAdapter(
              child: GestureDetector(
                onTap: () {
                  // Navigate to search screen logic
                },
                child: Container(
                  margin: const EdgeInsets.fromLTRB(24, 28, 24, 12),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: isDark
                        ? []
                        : [
                            BoxShadow(
                              color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                              blurRadius: 24,
                              offset: const Offset(0, 12),
                            ),
                          ],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded,
                          color: isDark ? Colors.grey[400] : AppTheme.primaryBlue.withValues(alpha: 0.5), size: 24),
                      const SizedBox(width: 14),
                      Text(
                        'Search books, journals...',
                        style: GoogleFonts.inter(
                          color: isDark ? Colors.grey[500] : Colors.grey[400],
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.tune_rounded, 
                          color: isDark ? Colors.grey[400] : AppTheme.primaryBlue, size: 20),
                    ],
                  ),
                ),
              ),
            ),

            // ─── Category Chips ───
            SliverToBoxAdapter(
              child: SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: resourceProvider.categories.map((cat) {
                    final isSelected = resourceProvider.selectedCategory == cat;
                    return Container(
                      margin: const EdgeInsets.only(right: 10),
                      child: FilterChip(
                        label: Text(
                          cat,
                          style: GoogleFonts.inter(
                            color: isSelected ? Colors.white : (isDark ? Colors.grey[300] : AppTheme.primaryBlue),
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (_) => resourceProvider.setCategory(cat),
                        backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
                        selectedColor: AppTheme.primaryBlue,
                        checkmarkColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isSelected ? Colors.transparent : (isDark ? Colors.grey[700]! : const Color(0xFFE2E8F0)),
                          ),
                        ),
                        elevation: isSelected ? 2 : 0,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // ─── Content ───
            if (resourceProvider.isLoading && resourceProvider.allResources.isEmpty)
              const SliverToBoxAdapter(child: LoadingShimmer())
            else ...[
              // Recently Added
              if (resourceProvider.recentResources.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: SectionHeader(
                    title: 'Recently Added',
                    icon: Icons.new_releases_outlined,
                    onViewAll: () {},
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 260,
                    child: AnimationLimiter(
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: resourceProvider.recentResources.length,
                        itemBuilder: (context, index) {
                          return AnimationConfiguration.staggeredList(
                            position: index,
                            duration: const Duration(milliseconds: 400),
                            child: SlideAnimation(
                              horizontalOffset: 50,
                              child: FadeInAnimation(
                                child: ResourceCard(
                                  resource: resourceProvider.recentResources[index],
                                  onTap: () => _openResource(resourceProvider.recentResources[index]),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],

              // Recommended
              if (resourceProvider.allResources.length > 2) ...[
                SliverToBoxAdapter(
                  child: SectionHeader(
                    title: 'Recommended for You',
                    icon: Icons.auto_awesome_outlined,
                    onViewAll: () {},
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 260,
                    child: AnimationLimiter(
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: (resourceProvider.allResources.length / 2).ceil().clamp(0, 8),
                        itemBuilder: (context, index) {
                          final res = resourceProvider.allResources[index * 2 < resourceProvider.allResources.length ? index * 2 : 0];
                          return AnimationConfiguration.staggeredList(
                            position: index,
                            duration: const Duration(milliseconds: 400),
                            child: SlideAnimation(
                              horizontalOffset: 50,
                              child: FadeInAnimation(
                                child: ResourceCard(
                                  resource: res,
                                  onTap: () => _openResource(res),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],

              // Trending
              if (resourceProvider.trendingResources.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: SectionHeader(
                    title: 'Trending Resources',
                    icon: Icons.trending_up_rounded,
                    onViewAll: () {},
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 260,
                    child: AnimationLimiter(
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: resourceProvider.trendingResources.length,
                        itemBuilder: (context, index) {
                          return AnimationConfiguration.staggeredList(
                            position: index,
                            duration: const Duration(milliseconds: 400),
                            child: SlideAnimation(
                              horizontalOffset: 50,
                              child: FadeInAnimation(
                                child: ResourceCard(
                                  resource: resourceProvider.trendingResources[index],
                                  onTap: () => _openResource(resourceProvider.trendingResources[index]),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],

              // All Resources List
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'All Resources',
                  icon: Icons.library_books_outlined,
                  onViewAll: () {},
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final resources = resourceProvider.getFilteredResources();
                      if (index >= resources.length) return null;
                      final resource = resources[index];
                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 400),
                        child: SlideAnimation(
                          verticalOffset: 30,
                          child: FadeInAnimation(
                            child: _buildListCard(resource, isDark),
                          ),
                        ),
                      );
                    },
                    childCount: resourceProvider.getFilteredResources().length,
                  ),
                ),
              ),

              // Bottom spacing
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildListCard(ResourceModel resource, bool isDark) {
    return GestureDetector(
      onTap: () => _openResource(resource),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: AppTheme.cardDecoration(context),
        child: Row(
          children: [
            // Cover
            Container(
              width: 65,
              height: 90,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: isDark ? AppTheme.darkSurface : const Color(0xFFEEF2FF),
                image: resource.coverUrl != null && resource.coverUrl!.isNotEmpty
                    ? DecorationImage(image: NetworkImage(resource.coverUrl!), fit: BoxFit.cover)
                    : null,
              ),
              child: resource.coverUrl == null || resource.coverUrl!.isEmpty
                  ? Center(
                      child: Text(resource.contentTypeIcon, style: const TextStyle(fontSize: 28)),
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.accentTeal.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          resource.contentTypeLabel,
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.accentTeal,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.visibility_outlined, size: 14, color: Colors.grey[500]),
                      const SizedBox(width: 4),
                      Text(
                        '${resource.viewCount}',
                        style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    resource.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    resource.author,
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
