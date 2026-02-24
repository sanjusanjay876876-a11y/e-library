import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';
import '../../models/resource_model.dart';
import '../../providers/resource_provider.dart';
import '../../services/firestore_service.dart';
import '../../screens/resource/resource_detail_screen.dart';
import 'admin_user_list_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _firestoreService = FirestoreService();

  // Common controllers
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final _yearController = TextEditingController();
  final _fileUrlController = TextEditingController(); // Added for Ebooks/Journals
  final _coverUrlController = TextEditingController();
  final _subjectController = TextEditingController();
  final _tagsController = TextEditingController();

  // Ebook-specific
  final _publisherController = TextEditingController();
  final _isbnController = TextEditingController();
  final _pagesController = TextEditingController();
  
  // New metadata fields
  final _languageController = TextEditingController();
  final _formatController = TextEditingController();
  final _editionController = TextEditingController();
  final _fileSizeController = TextEditingController();
  final _accessTypeController = TextEditingController();

  // Journal-specific
  final _issnController = TextEditingController();
  final _journalNameController = TextEditingController();
  final _volumeController = TextEditingController();
  final _issueController = TextEditingController();
  final _doiController = TextEditingController();

  // Video-specific
  final _durationController = TextEditingController();
  final _videoUrlController = TextEditingController();
  final _platformController = TextEditingController();

  // Article-specific
  final _sourceController = TextEditingController();
  final _articleDoiController = TextEditingController();
  final _articlePagesController = TextEditingController();
  ContentType _selectedType = ContentType.ebook;
  ContentType? _filterType; // null means 'All'

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _yearController.dispose();
    _fileUrlController.dispose();
    _coverUrlController.dispose();
    _subjectController.dispose();
    _tagsController.dispose();
    _publisherController.dispose();
    _isbnController.dispose();
    _pagesController.dispose();
    _languageController.dispose();
    _formatController.dispose();
    _editionController.dispose();
    _fileSizeController.dispose();
    _accessTypeController.dispose();
    _journalNameController.dispose();
    _volumeController.dispose();
    _issueController.dispose();
    _doiController.dispose();
    _durationController.dispose();
    _videoUrlController.dispose();
    _platformController.dispose();
    _sourceController.dispose();
    _articleDoiController.dispose();
    _articlePagesController.dispose();
    super.dispose();
  }

  void _clearAllControllers() {
    _titleController.clear();
    _authorController.clear();
    _descriptionController.clear();
    _categoryController.clear();
    _yearController.clear();
    _fileUrlController.clear();
    _coverUrlController.clear();
    _subjectController.clear();
    _tagsController.clear();
    
    // Ebook-specific
    _publisherController.clear();
    _isbnController.clear();
    _pagesController.clear();
    _languageController.clear();
    _formatController.clear();
    _editionController.clear();
    _fileSizeController.clear();
    _accessTypeController.clear();
    
    // Journal-specific
    _journalNameController.clear();
    _volumeController.clear();
    _issueController.clear();
    _doiController.clear();
    
    // Video-specific
    _durationController.clear();
    _videoUrlController.clear();
    _platformController.clear();
    
    // Article-specific
    _sourceController.clear();
    _articleDoiController.clear();
    _articlePagesController.clear();
  }

  void _populateControllers(ResourceModel resource) {
    _titleController.text = resource.title;
    _authorController.text = resource.author;
    _descriptionController.text = resource.description;
    _categoryController.text = resource.category;
    _yearController.text = resource.publicationYear.toString();
    _fileUrlController.text = resource.fileUrl ?? '';
    _coverUrlController.text = resource.coverUrl ?? '';
    _subjectController.text = resource.subject ?? '';
    _tagsController.text = resource.tags.join(', ');
    
    // Populate type-specific fields based on resource type
    if (resource.contentType == ContentType.ebook) {
      _publisherController.text = resource.publisher;
      _isbnController.text = resource.isbn ?? '';
      _pagesController.text = resource.pageCount?.toString() ?? '';
      _languageController.text = resource.language ?? '';
      _formatController.text = resource.format ?? '';
      _editionController.text = resource.edition ?? '';
      _fileSizeController.text = resource.fileSize ?? '';
      _accessTypeController.text = resource.accessType ?? '';
    } else if (resource.contentType == ContentType.journal) {
      _journalNameController.text = resource.publisher;
      _volumeController.text = resource.volume ?? '';
      _issueController.text = resource.issue ?? '';
      _doiController.text = resource.doi ?? '';
      _issnController.text = resource.issn ?? '';
      _pagesController.text = resource.pageCount?.toString() ?? '';
      _yearController.text = resource.publicationYear.toString();
      _formatController.text = resource.format ?? '';
      _accessTypeController.text = resource.accessType ?? '';
      _subjectController.text = resource.subject ?? '';
    } else if (resource.contentType == ContentType.video) {
        _videoUrlController.text = resource.fileUrl ?? '';
        _platformController.text = resource.publisher;
    } else if (resource.contentType == ContentType.article) {
        _sourceController.text = resource.publisher;
    }
  }

  bool _showUserManagement = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resourceProvider = context.watch<ResourceProvider>();
    
    // Filter resources
    final filteredResources = _filterType == null 
        ? resourceProvider.allResources 
        : resourceProvider.allResources.where((r) => r.contentType == _filterType).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _showUserManagement 
              ? 'User Management' 
              : (_filterType == null ? 'Admin Dashboard' : '${_filterType!.name.toUpperCase()} Manager'),
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        centerTitle: true,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
             UserAccountsDrawerHeader(
              accountName: Text('Admin', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
              accountEmail: Text('admin@library.com', style: GoogleFonts.inter()),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.admin_panel_settings, size: 36, color: AppTheme.primaryBlue),
              ),
              decoration: BoxDecoration(color: AppTheme.primaryBlue),
            ),
            _buildDrawerItem(
              icon: Icons.dashboard_rounded,
              text: 'Dashboard',
              isSelected: !_showUserManagement && _filterType == null,
              onTap: () {
                setState(() {
                  _showUserManagement = false;
                  _filterType = null;
                });
                Navigator.pop(context);
              },
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
              child: Text('Resources', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
            ),
            _buildDrawerItem(
              icon: Icons.menu_book_rounded,
              text: 'eBooks',
              isSelected: !_showUserManagement && _filterType == ContentType.ebook,
              onTap: () {
                setState(() {
                  _showUserManagement = false;
                  _filterType = ContentType.ebook;
                });
                Navigator.pop(context);
              },
            ),
            _buildDrawerItem(
              icon: Icons.article_rounded,
              text: 'Journals',
              isSelected: !_showUserManagement && _filterType == ContentType.journal,
              onTap: () {
                setState(() {
                  _showUserManagement = false;
                  _filterType = ContentType.journal;
                });
                Navigator.pop(context);
              },
            ),
             _buildDrawerItem(
              icon: Icons.videocam_rounded,
              text: 'Videos',
              isSelected: !_showUserManagement && _filterType == ContentType.video,
              onTap: () {
                setState(() {
                  _showUserManagement = false;
                  _filterType = ContentType.video;
                });
                Navigator.pop(context);
              },
            ),
             _buildDrawerItem(
              icon: Icons.description_rounded,
              text: 'Articles',
              isSelected: !_showUserManagement && _filterType == ContentType.article,
              onTap: () {
                setState(() {
                  _showUserManagement = false;
                  _filterType = ContentType.article;
                });
                Navigator.pop(context);
              },
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
              child: Text('Users', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
            ),
            _buildDrawerItem(
              icon: Icons.people_rounded,
              text: 'User Management',
              isSelected: _showUserManagement,
              onTap: () {
                setState(() {
                  _showUserManagement = true;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      body: _showUserManagement 
          ? const AdminUserListScreen()
          : SafeArea(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                   // Show stats only on Dashboard (All) view
                  if (_filterType == null) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                          child: Row(
                            children: [
                              _buildStatCard('Total Resources', '${resourceProvider.allResources.length}',
                                  Icons.library_books_rounded, AppTheme.primaryBlue, isDark),
                              const SizedBox(width: 12),
                              _buildStatCard(
                                  'eBooks',
                                  '${resourceProvider.allResources.where((r) => r.contentType == ContentType.ebook).length}',
                                  Icons.menu_book_rounded, AppTheme.accentTeal, isDark),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                          child: Row(
                            children: [
                              _buildStatCard(
                                  'Journals',
                                  '${resourceProvider.allResources.where((r) => r.contentType == ContentType.journal).length}',
                                  Icons.article_rounded, Colors.orange, isDark),
                              const SizedBox(width: 12),
                              _buildStatCard(
                                  'Videos',
                                  '${resourceProvider.allResources.where((r) => r.contentType == ContentType.video).length}',
                                  Icons.videocam_rounded, Colors.purple, isDark),
                            ],
                          ),
                        ),
                      ),
                  ],

                  // Action Buttons
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _showAddResourceDialog,
                              icon: const Icon(Icons.add_rounded, size: 20),
                              label: Text('Add Resource',
                                  style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await _firestoreService.seedResources();
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text('Sample data seeded!'),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(Icons.format_paint_outlined, size: 20),
                              label: Text('Seed Data',
                                  style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Resource List Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                      child: Text(
                          _filterType == null ? 'All Resources' : '${_filterType!.name.toUpperCase()} List',
                          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700)),
                    ),
                  ),

                  // Resource List
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index >= filteredResources.length) return null;
                          final resource = filteredResources[index];
                          return _buildAdminResourceCard(resource, isDark);
                        },
                        childCount: filteredResources.length,
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: isSelected ? AppTheme.primaryBlue : Colors.grey[600]),
      title: Text(
        text,
        style: GoogleFonts.inter(
          color: isSelected ? AppTheme.primaryBlue : Colors.grey[800],
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      selected: isSelected,
      selectedTileColor: AppTheme.primaryBlue.withOpacity(0.1),
      onTap: onTap,
    );
  }

  // ... (keep _buildStatCard unchanged)
  Widget _buildStatCard(String label, String value, IconData icon, Color color, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isDark
              ? []
              : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 12),
            Text(value, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500])),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminResourceCard(ResourceModel resource, bool isDark) {
    return GestureDetector(
      onTap: () {
          // Navigate to details on tap
          Navigator.push(context, MaterialPageRoute(builder: (_) => 
             ResourceDetailScreen(resource: resource)
          ));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12), // Reduced horizontal padding
        decoration: AppTheme.cardDecoration(context),
        child: Row(
          children: [
            Container(
              width: 40, // Reduced width
              height: 55, // Reduced height
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: isDark ? AppTheme.darkSurface : const Color(0xFFEEF2FF),
              ),
              child: Center(child: Text(resource.contentTypeIcon, style: const TextStyle(fontSize: 20))),
            ),
            const SizedBox(width: 10), // Reduced spacing
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(resource.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)), // Slightly smaller font
                  const SizedBox(height: 2),
                  Text(resource.author, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[500])),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        Icon(Icons.visibility, size: 10, color: Colors.grey[400]),
                        Text(' ${resource.viewCount} ',
                            style: GoogleFonts.inter(fontSize: 10, color: Colors.grey[400])),
                        const SizedBox(width: 8),
                        Icon(Icons.download, size: 10, color: Colors.grey[400]),
                        Text(' ${resource.downloadCount}',
                            style: GoogleFonts.inter(fontSize: 10, color: Colors.grey[400])),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // ACTIONS
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded, color: Colors.grey[500]),
              onSelected: (value) {
                switch (value) {
                  case 'view':
                    Navigator.push(context, MaterialPageRoute(builder: (_) => ResourceDetailScreen(resource: resource)));
                    break;
                  case 'edit':
                    _showAddResourceDialog(resourceToEdit: resource);
                    break;
                  case 'delete':
                    _showDeleteDialog(resource);
                    break;
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'view',
                  child: Row(
                    children: [
                      Icon(Icons.visibility_outlined, size: 20, color: AppTheme.primaryBlue),
                      const SizedBox(width: 12),
                      Text('View Details', style: GoogleFonts.inter()),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'edit',
                  child: Row(
                    children: [
                      const Icon(Icons.edit_outlined, size: 20, color: Colors.orange),
                      const SizedBox(width: 12),
                      Text('Edit Resource', style: GoogleFonts.inter()),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, size: 20, color: Colors.red[400]),
                      const SizedBox(width: 12),
                      Text('Delete', style: GoogleFonts.inter(color: Colors.red[400])),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(ResourceModel resource) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Resource', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete "${resource.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.inter(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _firestoreService.deleteResource(resource.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Resource deleted'),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Delete', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTypeSpecificFields() {
    switch (_selectedType) {
      case ContentType.ebook:
        return [
          _buildField(_titleController, 'Book Title', Icons.menu_book_rounded),
          _buildField(_authorController, 'Author', Icons.person_outline),
          _buildField(_categoryController, 'Category', Icons.category_outlined),
          _buildField(_fileUrlController, 'PDF / E-book URL', Icons.link),
          _buildField(_descriptionController, 'Description / Abstract', Icons.description_outlined, null, 3),
          
          const SizedBox(height: 8),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              title: Text('Additional Information (Optional)', 
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.primaryBlue)),
              leading: Icon(Icons.add_circle_outline_rounded, color: AppTheme.primaryBlue, size: 20),
              childrenPadding: const EdgeInsets.symmetric(vertical: 0),
              tilePadding: EdgeInsets.zero,
              children: [
                _buildField(_isbnController, 'ISBN', Icons.qr_code),
                _buildField(_subjectController, 'Subject (e.g. Science, Fiction)', Icons.subject_rounded),
                _buildField(_coverUrlController, 'Cover Image URL', Icons.image_outlined),
                const Divider(height: 24),
                Text('Publication Details', 
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey[600])),
                const SizedBox(height: 12),
                _buildField(_publisherController, 'Publisher', Icons.business_outlined),
                Row(
                  children: [
                    Expanded(child: _buildField(_languageController, 'Language', Icons.language)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildField(_formatController, 'Format (e.g. PDF)', Icons.insert_drive_file_outlined)),
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: _buildField(_pagesController, 'Pages', Icons.format_list_numbered, TextInputType.number)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildField(_yearController, 'Publication Year', Icons.calendar_today, TextInputType.number)),
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: _buildField(_editionController, 'Edition', Icons.auto_stories)),
                  ],
                ),
                _buildField(_accessTypeController, 'Access Type (e.g. Open)', Icons.lock_open),
              ],
            ),
          ),
        ];

      case ContentType.journal:
        return [
          _buildField(_titleController, 'Article / Journal Title', Icons.title_rounded),
          _buildField(_authorController, 'Author(s)', Icons.person_outline),
          _buildField(_journalNameController, 'Journal Name', Icons.menu_book_rounded),
          Row(
            children: [
              Expanded(child: _buildField(_volumeController, 'Volume', Icons.list_alt_rounded, TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: _buildField(_issueController, 'Issue', Icons.numbers_rounded, TextInputType.number)),
            ],
          ),
          _buildField(_doiController, 'DOI (Digital Object Identifier)', Icons.link),
          _buildField(_fileUrlController, 'PDF / Full Text URL', Icons.link_rounded),
          _buildField(_descriptionController, 'Abstract / Summary', Icons.description_outlined, null, 3),

          const SizedBox(height: 8),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              title: Text('Additional Information (Optional)', 
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.primaryBlue)),
              leading: Icon(Icons.add_circle_outline_rounded, color: AppTheme.primaryBlue, size: 20),
              childrenPadding: const EdgeInsets.symmetric(vertical: 0),
              tilePadding: EdgeInsets.zero,
              children: [
                _buildField(_issnController, 'ISSN', Icons.qr_code_2_rounded),
                _buildField(_subjectController, 'Subject Area', Icons.subject_rounded),
                _buildField(_tagsController, 'Tags (comma separated)', Icons.tag_rounded),
                _buildField(_coverUrlController, 'Cover Image URL', Icons.image_outlined),
                Row(
                  children: [
                    Expanded(child: _buildField(_pagesController, 'Pages', Icons.format_list_numbered, TextInputType.number)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildField(_yearController, 'Publication Year', Icons.calendar_today, TextInputType.number)),
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: _buildField(_formatController, 'Format', Icons.insert_drive_file_outlined)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildField(_accessTypeController, 'Access Type', Icons.lock_open)),
                  ],
                ),
              ],
            ),
          ),
        ];

      case ContentType.video:
        return [
          _buildField(_titleController, 'Video Title', Icons.videocam_rounded),
          _buildField(_authorController, 'Creator / Instructor', Icons.person_outline),
          _buildField(_platformController, 'Platform', Icons.smart_display_outlined),
          _buildField(_videoUrlController, 'Video URL', Icons.link),
          _buildField(_coverUrlController, 'Cover Image URL', Icons.image_outlined),
          Row(
            children: [
              Expanded(child: _buildField(_durationController, 'Duration (min)', Icons.timer_outlined, TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: _buildField(_yearController, 'Year', Icons.calendar_today, TextInputType.number)),
            ],
          ),
          _buildField(_categoryController, 'Topic / Category', Icons.category_outlined),
          _buildField(_descriptionController, 'Description', Icons.description_outlined, null, 3),
        ];

      case ContentType.article:
        return [
          _buildField(_titleController, 'Article Title', Icons.description_rounded),
          _buildField(_authorController, 'Author(s)', Icons.people_outline),
          _buildField(_sourceController, 'Source / Publication', Icons.source_outlined),
          _buildField(_articleDoiController, 'DOI / URL', Icons.link),
          _buildField(_coverUrlController, 'Cover Image URL', Icons.image_outlined),
          Row(
            children: [
              Expanded(child: _buildField(_categoryController, 'Category', Icons.category_outlined)),
              const SizedBox(width: 12),
              Expanded(child: _buildField(_articlePagesController, 'Pages', Icons.format_list_numbered, TextInputType.number)),
            ],
          ),
          _buildField(_yearController, 'Publication Year', Icons.calendar_today, TextInputType.number),
          _buildField(_descriptionController, 'Summary', Icons.description_outlined, null, 3),
        ];
    }
  }

  /// Returns the type-specific label for the submit button
  String _getButtonLabel(bool isEditing) {
      if (isEditing) return 'Update Resource';
    switch (_selectedType) {
      case ContentType.ebook:
        return 'Add Ebook';
      case ContentType.journal:
        return 'Add Journal';
      case ContentType.video:
        return 'Add Video';
      case ContentType.article:
        return 'Add Article';
    }
  }

  void _showAddResourceDialog({ResourceModel? resourceToEdit}) {
    _clearAllControllers();
    final isEditing = resourceToEdit != null;
    
    if (isEditing) {
        _selectedType = resourceToEdit.contentType;
        _populateControllers(resourceToEdit);
    } else {
        _selectedType = ContentType.ebook;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                left: 24, right: 24, top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkCard : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40, height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(isEditing ? 'Edit Resource' : 'Add New Resource',
                        style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),

                    // Content Type Selector (Only show if NOT editing)
                    if (!isEditing) ...[
                        Text('Content Type', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Wrap(
                        spacing: 8,
                        children: ContentType.values.map((type) {
                            final isSelected = _selectedType == type;
                            return GestureDetector(
                            onTap: () => setModalState(() => _selectedType = type),
                            child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                color: isSelected ? AppTheme.primaryBlue : (isDark ? AppTheme.darkSurface : const Color(0xFFF1F5F9)),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
                                    width: 1.5,
                                ),
                                ),
                                child: Text(
                                type.name[0].toUpperCase() + type.name.substring(1),
                                style: GoogleFonts.inter(
                                    color: isSelected ? Colors.white : (isDark ? Colors.grey[300] : Colors.grey[700]),
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                ),
                                ),
                            ),
                            );
                        }).toList(),
                        ),
                    ] else ...[
                        Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                                color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text('Editing: ${_selectedType.name.toUpperCase()}', 
                                style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                        ),
                    ],
                    const SizedBox(height: 16),

                    // Type-specific fields
                    ..._buildTypeSpecificFields(),

                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (_titleController.text.isEmpty || _authorController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Title and Author are required'),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            );
                            return;
                          }

                          final resource = ResourceModel(
                            id: isEditing ? resourceToEdit.id : DateTime.now().millisecondsSinceEpoch.toString(),
                            title: _titleController.text,
                            author: _authorController.text,

                            description: _descriptionController.text,
                            contentType: _selectedType,
                            category: _categoryController.text.isNotEmpty ? _categoryController.text : 'General',
                            publicationYear: int.tryParse(_yearController.text) ?? DateTime.now().year,
                            createdAt: isEditing ? resourceToEdit.createdAt : DateTime.now(),
                            viewCount: isEditing ? resourceToEdit.viewCount : 0,
                            downloadCount: isEditing ? resourceToEdit.downloadCount : 0,
                            // Corrected File URL saving logic
                            fileUrl: _selectedType == ContentType.video 
                                ? _videoUrlController.text 
                                : (_selectedType == ContentType.article 
                                    ? _articleDoiController.text 
                                    : _fileUrlController.text), 
                            publisher: _selectedType == ContentType.ebook 
                                ? _publisherController.text 
                                : (_selectedType == ContentType.journal 
                                    ? _journalNameController.text 
                                    : (_selectedType == ContentType.video 
                                        ? _platformController.text 
                                        : (_selectedType == ContentType.article ? _sourceController.text : 'Unknown'))),
                            // New metadata fields
                            isbn: _isbnController.text.isNotEmpty ? _isbnController.text : null,
                            language: _languageController.text.isNotEmpty ? _languageController.text : (_selectedType == ContentType.ebook ? 'English' : null),
                            pageCount: _pagesController.text.isNotEmpty ? int.tryParse(_pagesController.text) : null,
                            format: _formatController.text.isNotEmpty ? _formatController.text : (_selectedType == ContentType.ebook ? 'PDF' : (_selectedType == ContentType.journal ? 'Digital' : null)),
                            edition: _editionController.text.isNotEmpty ? _editionController.text : null,
                            fileSize: _fileSizeController.text.isNotEmpty ? _fileSizeController.text : null,
                            accessType: _accessTypeController.text.isNotEmpty ? _accessTypeController.text : (_selectedType == ContentType.ebook ? 'Open' : (_selectedType == ContentType.journal ? 'Open Access' : null)),
                            coverUrl: _coverUrlController.text.isNotEmpty ? _coverUrlController.text : null,
                            subject: _subjectController.text.isNotEmpty ? _subjectController.text : (_selectedType == ContentType.ebook ? 'General' : null),
                            tags: _tagsController.text.isNotEmpty 
                                ? _tagsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList() 
                                : [],
                            issn: _issnController.text.isNotEmpty ? _issnController.text : null,
                            volume: _volumeController.text.isNotEmpty ? _volumeController.text : null,
                            issue: _issueController.text.isNotEmpty ? _issueController.text : null,
                            doi: _doiController.text.isNotEmpty ? _doiController.text : null,
                          );

                          if (isEditing) {
                              await _firestoreService.updateResource(resource);
                          } else {
                              await _firestoreService.addResource(resource);
                          }
                          
                          if (mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isEditing ? 'Resource updated successfully!' : 'Resource added successfully!'),
                                backgroundColor: Colors.green,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            );
                          }
                        },
                        child: Text(_getButtonLabel(isEditing), style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildField(TextEditingController controller, String label, IconData icon,
      [TextInputType? type, int maxLines = 1]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: type,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
        ),
      ),
    );
  }
}
