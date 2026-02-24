import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';
import '../../models/resource_model.dart';
import '../../providers/resource_provider.dart';
import '../../widgets/resource_list_card.dart';
import '../../widgets/loading_shimmer.dart';
import 'resource_detail_screen.dart';

class ResourceTypeScreen extends StatefulWidget {
  final ContentType contentType;

  const ResourceTypeScreen({super.key, required this.contentType});

  @override
  State<ResourceTypeScreen> createState() => _ResourceTypeScreenState();
}

class _ResourceTypeScreenState extends State<ResourceTypeScreen> {
  @override
  void initState() {
    super.initState();
    // Reset filters when entering this screen, or handle externally
    // For this specific screen, we want to filter by the passed type
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResourceProvider>().setContentType(widget.contentType);
    });
  }

  @override
  void dispose() {
    // Ideally clear filters on exit, but ResourceProvider is global.
    // We might want to clear pertinent filters.
    // context.read<ResourceProvider>().clearFilters(); 
    // Keeping filters might be desired or not. Let's clear on dispose for now safely?
    // Actually, let's not clear on dispose to avoid flickering if we go back.
    // Instead relying on init to set it.
    super.dispose();
  }

  String get _title {
    switch (widget.contentType) {
      case ContentType.ebook:
        return 'E-Books';
      case ContentType.journal:
        return 'Journals';
      case ContentType.video:
        return 'Videos';
      case ContentType.article:
        return 'Articles';
    }
  }

  @override
  Widget build(BuildContext context) {
    final resourceProvider = context.watch<ResourceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Filter resources based on the selected type
    // We use the provider's filtered list effectively if we set the filter in initState
    // But to be safe and responsive, let's filter the allResources list directly here
    // or rely on provider.
    final resources = resourceProvider.allResources
        .where((r) => r.contentType == widget.contentType)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_title, style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
        backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: isDark ? Colors.white : Colors.black),
          onPressed: () {
             context.read<ResourceProvider>().clearFilters();
             Navigator.pop(context);
          },
        ),
      ),
      body: resourceProvider.isLoading
          ? const LoadingShimmer()
          : resources.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.library_books_outlined,
                          size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No ${_title} Found',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  physics: const BouncingScrollPhysics(),
                  itemCount: resources.length,
                  itemBuilder: (context, index) {
                    final resource = resources[index];
                    return ResourceListCard(
                      resource: resource,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ResourceDetailScreen(resource: resource),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
