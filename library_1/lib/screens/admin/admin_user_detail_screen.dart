import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../models/user_model.dart';
import '../../models/resource_model.dart';
import '../../services/firestore_service.dart';
import '../resource/resource_detail_screen.dart';

class AdminUserDetailScreen extends StatefulWidget {
  final UserModel user;
  const AdminUserDetailScreen({super.key, required this.user});

  @override
  State<AdminUserDetailScreen> createState() => _AdminUserDetailScreenState();
}

class _AdminUserDetailScreenState extends State<AdminUserDetailScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoadingHistory = true;
  List<Map<String, dynamic>> _historyData = [];
  List<ResourceModel> _recentlyViewedResources = [];

  @override
  void initState() {
    super.initState();
    _fetchUserHistory();
  }

  Future<void> _fetchUserHistory() async {
    try {
      final historyList = await _firestoreService.getRecentlyViewed(widget.user.uid);
      if (historyList.isNotEmpty) {
        final ids = historyList.map((e) => e['resourceId'] as String).toList();
        final resources = await _firestoreService.getResourcesByIds(ids);
        
        // Map resources back to history data to keep order and timestamp
        // getResourcesByIds might not return in same order or might miss some if deleted
        
        if (mounted) {
          setState(() {
            _historyData = historyList;
            _recentlyViewedResources = resources;
            _isLoadingHistory = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoadingHistory = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingHistory = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading history: $e')),
        );
      }
    }
  }

  ResourceModel? _getResourceById(String id) {
    try {
      return _recentlyViewedResources.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.user.name, style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Profile Card
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Theme.of(context).primaryColor,
                    child: Text(
                      widget.user.name.isNotEmpty ? widget.user.name[0].toUpperCase() : '?',
                      style: GoogleFonts.inter(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(widget.user.name, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold)),
                  Text(widget.user.email, style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[600])),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: widget.user.role == 'admin' ? Colors.red.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.user.role.toUpperCase(),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: widget.user.role == 'admin' ? Colors.red : Colors.blue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Details Section
            _buildSectionHeader('Profile Details'),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.email_outlined, 'Email', widget.user.email),
            _buildInfoRow(Icons.business_outlined, 'Department', widget.user.department ?? 'N/A'),
            _buildInfoRow(Icons.calendar_today_outlined, 'Joined', DateFormat.yMMMMd().format(widget.user.createdAt)),
            if (widget.user.lastLoginAt != null)
               _buildInfoRow(Icons.access_time_rounded, 'Last Login', DateFormat('MMM d, yyyy h:mm a').format(widget.user.lastLoginAt!)),
            
            const SizedBox(height: 32),

            // Reading History Section
            _buildSectionHeader('Recently Viewed Resources'),
            const SizedBox(height: 12),
            if (_isLoadingHistory)
              const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
            else if (_historyData.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('No reading history available.', style: GoogleFonts.inter(color: Colors.grey)),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _historyData.length,
                itemBuilder: (context, index) {
                  final data = _historyData[index];
                  final resource = _getResourceById(data['resourceId']);
                  final viewedAt = data['viewedAt'] as DateTime;
                  
                  if (resource == null) return const SizedBox.shrink();

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(resource.contentTypeIcon, style: const TextStyle(fontSize: 20)),
                      ),
                      title: Text(resource.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(resource.author, style: GoogleFonts.inter(fontSize: 12)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.history, size: 12, color: Colors.grey[500]),
                              const SizedBox(width: 4),
                              Text('Viewed ${timeago.format(viewedAt)}',
                                  style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[500], fontStyle: FontStyle.italic)),
                            ],
                          ),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right, size: 20),
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => ResourceDetailScreen(resource: resource)));
                      },
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500])),
              Text(value, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}
