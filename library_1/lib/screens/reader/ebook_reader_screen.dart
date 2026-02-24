import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';
import '../../models/resource_model.dart';

class EbookReaderScreen extends StatefulWidget {
  final ResourceModel resource;
  const EbookReaderScreen({super.key, required this.resource});

  @override
  State<EbookReaderScreen> createState() => _EbookReaderScreenState();
}

class _EbookReaderScreenState extends State<EbookReaderScreen> {
  double _fontSize = 16;
  bool _isDarkReaderMode = false;
  bool _showControls = true;
  int _currentPage = 1;
  final int _totalPages = 1;

  // Sample content - in production this would come from the actual ebook file
  String get _sampleContent => '''
${widget.resource.title}
by ${widget.resource.author}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

${widget.resource.description.isNotEmpty ? widget.resource.description : _getPlaceholderContent()}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Publisher: ${widget.resource.publisher}
Year: ${widget.resource.publicationYear}
Category: ${widget.resource.category}
''';

  String _getPlaceholderContent() {
    return '''
This is a preview of the eBook content. The full content would be loaded from the resource file stored in Firebase Storage.

In a production environment, this reader would:
• Parse and display the actual eBook content (EPUB, PDF, or plain text)
• Support text selection and highlighting
• Allow users to add notes at specific positions
• Maintain reading progress across sessions
• Support offline reading through local caching

The reader supports:
• Adjustable font size
• Dark/Light reading modes
• Bookmarking
• Note-taking
• Page navigation

This is a digital resource provided through E library, your institution's academic eLibrary platform. All content is subject to the institution's subscription and access policies.
''';
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _isDarkReaderMode ? const Color(0xFF1A1A2E) : const Color(0xFFFAF9F6);
    final textColor = _isDarkReaderMode ? const Color(0xFFE0E0E0) : const Color(0xFF2D2D2D);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: _showControls
          ? AppBar(
              backgroundColor: _isDarkReaderMode ? const Color(0xFF16213E) : Colors.white,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios_new,
                    color: _isDarkReaderMode ? Colors.white : AppTheme.primaryBlue, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                widget.resource.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _isDarkReaderMode ? Colors.white : AppTheme.primaryBlue,
                ),
              ),
              actions: [
                // Font Size
                IconButton(
                  icon: Icon(Icons.text_fields,
                      color: _isDarkReaderMode ? Colors.white70 : Colors.grey[700]),
                  onPressed: _showFontSizeSheet,
                ),
                // Dark/Light Toggle
                IconButton(
                  icon: Icon(
                    _isDarkReaderMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    color: _isDarkReaderMode ? Colors.white70 : Colors.grey[700],
                  ),
                  onPressed: () => setState(() => _isDarkReaderMode = !_isDarkReaderMode),
                ),
                // Bookmark
                IconButton(
                  icon: Icon(Icons.bookmark_border_rounded,
                      color: _isDarkReaderMode ? Colors.white70 : Colors.grey[700]),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Bookmarked page $_currentPage'),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  },
                ),
              ],
            )
          : null,
      body: GestureDetector(
        onTap: () => setState(() => _showControls = !_showControls),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: SelectableText(
                  _sampleContent,
                  style: GoogleFonts.merriweather(
                    fontSize: _fontSize,
                    color: textColor,
                    height: 1.8,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
            // Page indicator
            if (_showControls)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                color: _isDarkReaderMode ? const Color(0xFF16213E) : Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Page $_currentPage of $_totalPages',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: _isDarkReaderMode ? Colors.white54 : Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showFontSizeSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _isDarkReaderMode ? AppTheme.darkCard : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Font Size',
                      style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold,
                          color: _isDarkReaderMode ? Colors.white : Colors.black)),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text('A', style: GoogleFonts.inter(fontSize: 12,
                          color: _isDarkReaderMode ? Colors.white70 : Colors.grey)),
                      Expanded(
                        child: Slider(
                          value: _fontSize,
                          min: 12,
                          max: 28,
                          divisions: 8,
                          activeColor: AppTheme.primaryBlue,
                          onChanged: (v) {
                            setSheetState(() {});
                            setState(() => _fontSize = v);
                          },
                        ),
                      ),
                      Text('A', style: GoogleFonts.inter(fontSize: 24,
                          color: _isDarkReaderMode ? Colors.white70 : Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('${_fontSize.round()}pt',
                      style: GoogleFonts.inter(
                          color: _isDarkReaderMode ? Colors.white54 : Colors.grey)),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
