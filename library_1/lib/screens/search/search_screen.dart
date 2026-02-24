import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';
import '../../models/resource_model.dart';
import '../../providers/resource_provider.dart';
import '../../widgets/loading_shimmer.dart';
import '../resource/resource_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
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
    final resourceProvider = context.watch<ResourceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ─── Search Header ───
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Search',
                    style: GoogleFonts.inter(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : AppTheme.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: isDark
                          ? []
                          : [
                              BoxShadow(
                                color: AppTheme.primaryBlue.withValues(alpha: 0.06),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      focusNode: _focusNode,
                      onChanged: (query) => resourceProvider.search(query),
                      style: GoogleFonts.inter(fontSize: 15),
                      decoration: InputDecoration(
                        hintText: 'Search eBooks, journals, videos...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 22),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 20),
                                onPressed: () {
                                  _searchController.clear();
                                  resourceProvider.search('');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Filter Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('All Types', resourceProvider.selectedContentType == null, () {
                          resourceProvider.setContentType(null);
                        }, isDark),
                        _buildFilterChip('📚 eBooks', resourceProvider.selectedContentType == ContentType.ebook, () {
                          resourceProvider.setContentType(ContentType.ebook);
                        }, isDark),
                        _buildFilterChip('📰 Journals', resourceProvider.selectedContentType == ContentType.journal, () {
                          resourceProvider.setContentType(ContentType.journal);
                        }, isDark),
                        _buildFilterChip('🎬 Videos', resourceProvider.selectedContentType == ContentType.video, () {
                          resourceProvider.setContentType(ContentType.video);
                        }, isDark),
                        _buildFilterChip('📄 Articles', resourceProvider.selectedContentType == ContentType.article, () {
                          resourceProvider.setContentType(ContentType.article);
                        }, isDark),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Sort & View Toggle
                  Row(
                    children: [
                      // Sort Dropdown
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkCard : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: resourceProvider.sortBy,
                            isDense: true,
                            style: GoogleFonts.inter(fontSize: 13, color: isDark ? Colors.grey[300] : Colors.grey[700]),
                            items: const [
                              DropdownMenuItem(value: 'relevance', child: Text('Relevance')),
                              DropdownMenuItem(value: 'newest', child: Text('Newest First')),
                              DropdownMenuItem(value: 'popular', child: Text('Most Popular')),
                            ],
                            onChanged: (v) {
                              if (v != null) resourceProvider.setSortBy(v);
                            },
                          ),
                        ),
                      ),
                      const Spacer(),
                      // View Toggle
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkCard : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            _viewToggle(Icons.grid_view_rounded, resourceProvider.isGridView, () {
                              if (!resourceProvider.isGridView) resourceProvider.toggleViewMode();
                            }),
                            _viewToggle(Icons.view_list_rounded, !resourceProvider.isGridView, () {
                              if (resourceProvider.isGridView) resourceProvider.toggleViewMode();
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ─── Results ───
            Expanded(
              child: _buildResultsContent(resourceProvider, isDark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsContent(ResourceProvider provider, bool isDark) {
    if (provider.isLoading) {
      return const LoadingShimmer();
    }

    final results = _searchController.text.isNotEmpty
        ? provider.searchResults
        : provider.allResources;

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _searchController.text.isNotEmpty ? Icons.search_off_rounded : Icons.search_rounded,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _searchController.text.isNotEmpty ? 'No results found' : 'Start searching',
              style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey[500]),
            ),
            const SizedBox(height: 8),
            Text(
              _searchController.text.isNotEmpty
                  ? 'Try different keywords or filters'
                  : 'Find eBooks, journals, videos & more',
              style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400]),
            ),
          ],
        ),
      );
    }

    if (provider.isGridView) {
      return GridView.builder(
        padding: const EdgeInsets.all(24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.65,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: results.length,
        itemBuilder: (context, index) => _buildGridItem(results[index], isDark),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: results.length,
      itemBuilder: (context, index) => _buildListItem(results[index], isDark),
    );
  }

  Widget _buildGridItem(ResourceModel resource, bool isDark) {
    return GestureDetector(
      onTap: () => _openResource(resource),
      child: Container(
        decoration: AppTheme.cardDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  color: isDark ? AppTheme.darkSurface : const Color(0xFFEEF2FF),
                  image: resource.coverUrl != null && resource.coverUrl!.isNotEmpty
                      ? DecorationImage(image: NetworkImage(resource.coverUrl!), fit: BoxFit.cover)
                      : null,
                ),
                child: resource.coverUrl == null || resource.coverUrl!.isEmpty
                    ? Center(child: Text(resource.contentTypeIcon, style: const TextStyle(fontSize: 36)))
                    : null,
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.accentTeal.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        resource.contentTypeLabel,
                        style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w600, color: AppTheme.accentTeal),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(resource.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
                    const Spacer(),
                    Text(resource.author, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[500])),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListItem(ResourceModel resource, bool isDark) {
    return GestureDetector(
      onTap: () => _openResource(resource),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: AppTheme.cardDecoration(context),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 85,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: isDark ? AppTheme.darkSurface : const Color(0xFFEEF2FF),
                image: resource.coverUrl != null && resource.coverUrl!.isNotEmpty
                    ? DecorationImage(image: NetworkImage(resource.coverUrl!), fit: BoxFit.cover)
                    : null,
              ),
              child: resource.coverUrl == null || resource.coverUrl!.isEmpty
                  ? Center(child: Text(resource.contentTypeIcon, style: const TextStyle(fontSize: 24)))
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.accentTeal.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(resource.contentTypeLabel,
                        style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.accentTeal)),
                  ),
                  const SizedBox(height: 6),
                  Text(resource.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(resource.author, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500])),
                  const SizedBox(height: 4),
                  Text('${resource.publicationYear} • ${resource.viewCount} views',
                      style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[400])),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryBlue : (isDark ? AppTheme.darkCard : const Color(0xFFF1F5F9)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? Colors.white : (isDark ? Colors.grey[300] : Colors.grey[700]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _viewToggle(IconData icon, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 20, color: isSelected ? Colors.white : Colors.grey),
      ),
    );
  }
}
