import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/notification_provider.dart';
import '../../providers/auth_provider.dart';
import 'home_dashboard.dart';
import '../search/search_screen.dart';
import '../library/my_library_screen.dart';
import '../notifications/notifications_screen.dart';
import '../profile/profile_screen.dart';
import '../resource/resource_type_screen.dart';
import '../../models/resource_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeDashboard(),
    SearchScreen(),
    MyLibraryScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();

    return Scaffold(
      drawer: Builder(
        builder: (context) {
          final authProvider = context.watch<AuthProvider>();
          final user = authProvider.user;
          
          return Drawer(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                UserAccountsDrawerHeader(
                  accountName: Text(
                    user?.name ?? 'Library User',
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                  ),
                  accountEmail: Text(
                    user?.email ?? 'reader@library.com',
                    style: GoogleFonts.inter(),
                  ),
                  currentAccountPicture: CircleAvatar(
                    backgroundColor: Colors.white,
                    backgroundImage: user?.profileUrl != null && user!.profileUrl!.isNotEmpty
                        ? NetworkImage(user.profileUrl!)
                        : null,
                    child: user?.profileUrl == null || user?.profileUrl?.isEmpty == true
                        ? Text(
                            user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'L',
                            style: GoogleFonts.inter(
                                fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                          )
                        : null,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                  ),
                ),
            ListTile(
              leading: const Icon(Icons.menu_book_rounded),
              title: Text('E-Books', style: GoogleFonts.inter()),
              onTap: () {
                Navigator.pop(context); // Close drawer
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ResourceTypeScreen(contentType: ContentType.ebook),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.article_rounded),
              title: Text('Journals', style: GoogleFonts.inter()),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ResourceTypeScreen(contentType: ContentType.journal),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam_rounded),
              title: Text('Videos', style: GoogleFonts.inter()),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ResourceTypeScreen(contentType: ContentType.video),
                  ),
                );
              },
            ),
             ListTile(
              leading: const Icon(Icons.description_rounded),
              title: Text('Articles', style: GoogleFonts.inter()),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ResourceTypeScreen(contentType: ContentType.article),
                  ),
                );
              },
            ),
          ],
        ),
      );
        },
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.search_rounded),
              activeIcon: Icon(Icons.search_rounded),
              label: 'Search',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.library_books_outlined),
              activeIcon: Icon(Icons.library_books_rounded),
              label: 'My Library',
            ),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: notificationProvider.unreadCount > 0,
                label: Text(
                  '${notificationProvider.unreadCount}',
                  style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold),
                ),
                child: const Icon(Icons.notifications_outlined),
              ),
              activeIcon: Badge(
                isLabelVisible: notificationProvider.unreadCount > 0,
                label: Text(
                  '${notificationProvider.unreadCount}',
                  style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold),
                ),
                child: const Icon(Icons.notifications_rounded),
              ),
              label: 'Notifications',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
