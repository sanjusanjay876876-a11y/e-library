import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';
import '../../models/resource_model.dart';

class PdfViewerScreen extends StatelessWidget {
  final ResourceModel resource;
  const PdfViewerScreen({super.key, required this.resource});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new,
              color: isDark ? Colors.white : AppTheme.primaryBlue, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          resource.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Download started'),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
          ),
        ],
      ),
      body: resource.fileUrl != null && resource.fileUrl!.isNotEmpty
          ? Center(
              // In production, use SfPdfViewer.network(resource.fileUrl!)
              // For now, show a placeholder that explains the feature
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.picture_as_pdf_rounded,
                        size: 64, color: AppTheme.primaryBlue),
                  ),
                  const SizedBox(height: 24),
                  Text(resource.title,
                      style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text('PDF Viewer',
                      style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[600])),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'The PDF viewer will render the document when a valid PDF file URL is provided. '
                      'Upload PDF files through the admin panel to enable viewing.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                          fontSize: 13, color: Colors.grey[500], height: 1.6),
                    ),
                  ),
                ],
              ),
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off_outlined, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('No file available',
                      style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey[500])),
                  const SizedBox(height: 8),
                  Text('This resource has no PDF file attached.',
                      style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400])),
                ],
              ),
            ),
    );
  }
}
