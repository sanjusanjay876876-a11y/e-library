import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/theme.dart';
import '../../models/resource_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/library_provider.dart';
import '../../services/firestore_service.dart';
import '../reader/ebook_reader_screen.dart';
import '../reader/pdf_viewer_screen.dart';
import '../reader/video_player_screen.dart';

class ResourceDetailScreen extends StatefulWidget {
  final ResourceModel resource;
  const ResourceDetailScreen({super.key, required this.resource});

  @override
  State<ResourceDetailScreen> createState() => _ResourceDetailScreenState();
}

class _ResourceDetailScreenState extends State<ResourceDetailScreen> {
  final _noteController = TextEditingController();
  final _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    _firestoreService.incrementViewCount(widget.resource.id);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.user != null) {
      Provider.of<LibraryProvider>(context, listen: false)
          .addRecentlyViewed(auth.user!.uid, widget.resource.id);
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _openReader() async {
    final url = widget.resource.fileUrl;
    
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No URL provided for this ${widget.resource.contentTypeLabel.toLowerCase()}.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    var formattedUrl = url.trim();
    if (!formattedUrl.startsWith('http://') && !formattedUrl.startsWith('https://')) {
      formattedUrl = 'https://$formattedUrl';
    }

    final uri = Uri.tryParse(formattedUrl);
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Invalid URL format.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    switch (widget.resource.contentType) {
      case ContentType.video:
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => VideoPlayerScreen(resource: widget.resource)));
        break;
      case ContentType.ebook:
        if (url.toLowerCase().endsWith('.pdf')) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => PdfViewerScreen(resource: widget.resource)));
        } else {
          try {
            final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
            if (!launched && mounted) {
              Navigator.push(context,
                MaterialPageRoute(builder: (_) => EbookReaderScreen(resource: widget.resource)));
            }
          } catch (e) {
            if (mounted) {
              Navigator.push(context,
                MaterialPageRoute(builder: (_) => EbookReaderScreen(resource: widget.resource)));
            }
          }
        }
        break;
      case ContentType.journal:
      case ContentType.article:
        try {
          // Check if it looks like a DOI or external link
          final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
          if (!launched && mounted) {
             ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Could not open external link. Opening PDF viewer as fallback.'),
                behavior: SnackBarBehavior.floating,
              ),
            );
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => PdfViewerScreen(resource: widget.resource)));
          }
        } catch (e) {
          if (mounted) {
             ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: $e. Opening PDF viewer as fallback.'),
                behavior: SnackBarBehavior.floating,
              ),
            );
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => PdfViewerScreen(resource: widget.resource)));
          }
        }
        break;
      default:
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => PdfViewerScreen(resource: widget.resource)));
    }
  }

  void _showAddNoteDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add Note', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: _noteController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Write your note here...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_noteController.text.isEmpty) return;
                    final auth = Provider.of<AuthProvider>(context, listen: false);
                    final lib = Provider.of<LibraryProvider>(context, listen: false);
                    if (auth.user != null) {
                      await lib.addNote(
                        userId: auth.user!.uid,
                        resourceId: widget.resource.id,
                        content: _noteController.text,
                      );
                    }
                    _noteController.clear();
                    if (mounted) Navigator.pop(context);
                  },
                  child: Text('Save Note', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authProvider = context.watch<AuthProvider>();
    final libraryProvider = context.watch<LibraryProvider>();
    final isBookmarked = libraryProvider.isBookmarked(widget.resource.id);
    final notes = libraryProvider.getNotesForResource(widget.resource.id);

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ─── App Bar ───
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppTheme.primaryBlue,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    color: isBookmarked ? AppTheme.accentTeal : Colors.white,
                    size: 20,
                  ),
                ),
                onPressed: () {
                  if (authProvider.user != null) {
                    libraryProvider.toggleBookmark(authProvider.user!.uid, widget.resource.id);
                  }
                },
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: AppTheme.gradientHeader(context),
                child: Center(
                  child: Hero(
                    tag: 'resource_${widget.resource.id}',
                    child: Container(
                      width: 140,
                      height: 200,
                      margin: const EdgeInsets.only(top: 40),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: isDark ? AppTheme.darkSurface : const Color(0xFFEEF2FF),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                        image: widget.resource.coverUrl != null && widget.resource.coverUrl!.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(widget.resource.coverUrl!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: widget.resource.coverUrl == null || widget.resource.coverUrl!.isEmpty
                          ? Center(
                              child: Text(widget.resource.contentTypeIcon,
                                  style: const TextStyle(fontSize: 48)),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ─── Content ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Type Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.accentTeal.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.resource.contentTypeLabel,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.accentTeal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Title
                  Text(
                    widget.resource.title,
                    style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),

                  // Author
                  Text(
                    'by ${widget.resource.author}',
                    style: GoogleFonts.inter(fontSize: 16, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 20),

                  // Stats Row
                  Row(
                    children: [
                      _buildStat(Icons.visibility_outlined, '${widget.resource.viewCount} views'),
                      const SizedBox(width: 24),
                      _buildStat(Icons.download_outlined, '${widget.resource.downloadCount} downloads'),
                      const SizedBox(width: 24),
                      _buildStat(Icons.calendar_today_outlined, '${widget.resource.publicationYear}'),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: _openReader,
                          icon: Icon(
                            widget.resource.contentType == ContentType.video
                                ? Icons.play_circle_outline
                                : Icons.auto_stories_outlined,
                            size: 20,
                          ),
                          label: Text(
                            widget.resource.contentType == ContentType.video ? 'Watch' : 'Read',
                            style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            libraryProvider.addDownload(widget.resource);
                            _firestoreService.incrementDownloadCount(widget.resource.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Added to downloads'),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            );
                          },
                          icon: const Icon(Icons.download_outlined, size: 20),
                          label: Text('Save', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Document Information Section
                  Text('Document Information',
                      style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.darkCard : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                      ),
                    ),
                    child: Column(
                      children: [
                        if (widget.resource.isbn != null)
                          _buildDetailRow('ISBN', widget.resource.isbn!, Icons.qr_code_2, isDark),
                        if (widget.resource.issn != null)
                          _buildDetailRow('ISSN', widget.resource.issn!, Icons.qr_code_2_rounded, isDark),
                        if (widget.resource.volume != null)
                          _buildDetailRow('Volume', widget.resource.volume!, Icons.list_alt_rounded, isDark),
                        if (widget.resource.issue != null)
                          _buildDetailRow('Issue', widget.resource.issue!, Icons.numbers_rounded, isDark),
                        if (widget.resource.doi != null)
                          _buildDetailRow('DOI', widget.resource.doi!, Icons.link_rounded, isDark),
                        if (widget.resource.language != null)
                          _buildDetailRow('Language', widget.resource.language!, Icons.language, isDark),
                        if (widget.resource.pageCount != null)
                          _buildDetailRow('Pages', '${widget.resource.pageCount} pages', Icons.article_outlined, isDark),
                        if (widget.resource.format != null)
                          _buildDetailRow('Format', widget.resource.format!, Icons.insert_drive_file_outlined, isDark),
                        if (widget.resource.edition != null)
                          _buildDetailRow('Edition', widget.resource.edition!, Icons.auto_stories, isDark),
                        if (widget.resource.fileSize != null)
                          _buildDetailRow('File Size', widget.resource.fileSize!, Icons.storage, isDark),
                        if (widget.resource.accessType != null)
                          _buildDetailRow('Access', widget.resource.accessType!, Icons.lock_open, isDark),
                        _buildDetailRow('Publisher', widget.resource.publisher, Icons.business_outlined, isDark),
                        _buildDetailRow('Category', widget.resource.category, Icons.category_outlined, isDark),
                        if (widget.resource.subject != null)
                          _buildDetailRow('Subject', widget.resource.subject!, Icons.subject_outlined, isDark, isLast: true)
                        else
                          _buildDetailRow('Year', '${widget.resource.publicationYear}', Icons.calendar_today_outlined, isDark, isLast: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Description
                  Text('Description', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Text(
                    widget.resource.description.isNotEmpty
                        ? widget.resource.description
                        : 'No description available for this resource.',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: isDark ? Colors.grey[400] : Colors.grey[700],
                      height: 1.7,
                    ),
                  ),

                  // Tags
                  if (widget.resource.tags.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.resource.tags.map((tag) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkSurface : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('#$tag',
                            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.primaryBlue)),
                      )).toList(),
                    ),
                  ],

                  // Notes
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('My Notes', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700)),
                      IconButton(
                        onPressed: _showAddNoteDialog,
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppTheme.accentTeal.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.add, color: AppTheme.accentTeal, size: 20),
                        ),
                      ),
                    ],
                  ),
                  if (notes.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text('No notes yet. Tap + to add one.',
                          style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 14)),
                    )
                  else
                    ...notes.map((note) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark ? AppTheme.darkSurface : const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(note.content,
                                    style: GoogleFonts.inter(fontSize: 13, height: 1.5)),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete_outline, color: Colors.red[300], size: 18),
                                onPressed: () => libraryProvider.deleteNote(note.id),
                              ),
                            ],
                          ),
                        )),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[500]),
        const SizedBox(width: 6),
        Text(text, style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[500])),
      ],
    );
  }

  Widget _buildInfoSection(String label, String value, IconData icon, bool isDark) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.primaryBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[500])),
                Text(value, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon, bool isDark, {bool isLast = false}) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: AppTheme.primaryBlue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: Colors.grey[500],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(color: isDark ? Colors.grey[800] : Colors.grey[200], height: 1),
      ],
    );
  }
}
