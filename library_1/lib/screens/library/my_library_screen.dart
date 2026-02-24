import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/library_provider.dart';
import '../../providers/resource_provider.dart';
import '../../models/resource_model.dart';
import '../resource/resource_detail_screen.dart';

class MyLibraryScreen extends StatefulWidget {
  const MyLibraryScreen({super.key});

  @override
  State<MyLibraryScreen> createState() => _MyLibraryScreenState();
}

class _MyLibraryScreenState extends State<MyLibraryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openResource(ResourceModel resource) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ResourceDetailScreen(resource: resource)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final libraryProvider = context.watch<LibraryProvider>();
    final resourceProvider = context.watch<ResourceProvider>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Text(
                'My Library',
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : AppTheme.primaryBlue,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Your saved resources & reading history',
                style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[500]),
              ),
            ),
            const SizedBox(height: 16),

            // Tab Bar
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkCard : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppTheme.primaryBlue,
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: isDark ? Colors.grey[400] : Colors.grey[600],
                labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
                unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 13),
                tabs: [
                  Tab(text: 'Bookmarks (${libraryProvider.bookmarks.length})'),
                  Tab(text: 'Downloads (${libraryProvider.downloadedResources.length})'),
                  const Tab(text: 'Recent'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Bookmarks Tab
                  _buildBookmarksTab(libraryProvider, resourceProvider, isDark),
                  // Downloads Tab
                  _buildDownloadsTab(libraryProvider, isDark),
                  // Recently Viewed Tab
                  _buildRecentTab(libraryProvider, resourceProvider, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookmarksTab(LibraryProvider lib, ResourceProvider res, bool isDark) {
    if (lib.bookmarks.isEmpty) {
      return _buildEmptyState(Icons.bookmark_border_rounded, 'No Bookmarks Yet', 'Save resources to access them quickly.');
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: lib.bookmarks.length,
      itemBuilder: (context, index) {
        final bookmark = lib.bookmarks[index];
        final resource = res.getResourceById(bookmark.resourceId);
        if (resource == null) return const SizedBox.shrink();
        return _buildResourceTile(resource, isDark, trailing: IconButton(
          icon: Icon(Icons.bookmark_remove_outlined, color: Colors.red[300]),
          onPressed: () {
            final auth = context.read<AuthProvider>();
            if (auth.user != null) {
              lib.toggleBookmark(auth.user!.uid, resource.id);
            }
          },
        ));
      },
    );
  }

  Widget _buildDownloadsTab(LibraryProvider lib, bool isDark) {
    if (lib.downloadedResources.isEmpty) {
      return _buildEmptyState(Icons.download_outlined, 'No Downloads', 'Downloaded resources will appear here.');
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: lib.downloadedResources.length,
      itemBuilder: (context, index) {
        final resource = lib.downloadedResources[index];
        return _buildResourceTile(resource, isDark, trailing: IconButton(
          icon: Icon(Icons.delete_outline, color: Colors.red[300]),
          onPressed: () => lib.removeDownload(resource.id),
        ));
      },
    );
  }

  Widget _buildRecentTab(LibraryProvider lib, ResourceProvider res, bool isDark) {
    if (lib.recentlyViewedIds.isEmpty) {
      return _buildEmptyState(Icons.history_rounded, 'No Recent Activity', 'Resources you view will appear here.');
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: lib.recentlyViewedIds.length,
      itemBuilder: (context, index) {
        final resource = res.getResourceById(lib.recentlyViewedIds[index]);
        if (resource == null) return const SizedBox.shrink();
        return _buildResourceTile(resource, isDark);
      },
    );
  }

  Widget _buildResourceTile(ResourceModel resource, bool isDark, {Widget? trailing}) {
    return GestureDetector(
      onTap: () => _openResource(resource),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: AppTheme.cardDecoration(context),
        child: Row(
          children: [
            Container(
              width: 55,
              height: 75,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: isDark ? AppTheme.darkSurface : const Color(0xFFEEF2FF),
                image: resource.coverUrl != null && resource.coverUrl!.isNotEmpty
                    ? DecorationImage(image: NetworkImage(resource.coverUrl!), fit: BoxFit.cover)
                    : null,
              ),
              child: resource.coverUrl == null || resource.coverUrl!.isEmpty
                  ? Center(child: Text(resource.contentTypeIcon, style: const TextStyle(fontSize: 22)))
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(resource.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(resource.author, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500])),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.accentTeal.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(resource.contentTypeLabel,
                        style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.accentTeal)),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(IconData icon, String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(title, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey[500])),
          const SizedBox(height: 8),
          Text(subtitle, style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400])),
        ],
      ),
    );
  }
}
