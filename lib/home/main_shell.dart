import 'package:evently/home/tabs/add_event_tab.dart';
import 'package:evently/profile/profile_page.dart';
import 'package:evently/utils/app_colors.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'tabs/home_tab.dart';
import 'tabs/favourite_tab.dart';
import 'tabs/map_tab.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  List<Map<String, dynamic>> events = [];

  void _toggleFavouriteByEvent(Map<String, dynamic> event) {
    final index = events.indexOf(event);
    if (index == -1) return;
    setState(() {
      final current = events[index]["isFav"] == true;
      events[index]["isFav"] = !current;
    });
  }

  @override
  Widget build(BuildContext context) {
    final _pages = [
      HomePage(
        events: events,
        onToggleFavourite: _toggleFavouriteByEvent,
      ),
      const MapTab(),
      FavouriteTab(
        favourites: events.where((e) => e["isFav"] == true).toList(),
        onRemoveFavourite: (event) {
          _toggleFavouriteByEvent(event);
        },
      ),
      const ProfilePage(),
    ];

    Future<void> _goToAddEvent() async {
      final newEvent = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CreateEventPage()),
      );

      if (newEvent != null && mounted) {
        setState(() {
          events.add(newEvent);
        });
      }
    }

    final _ = AppLocalizations.of(context);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 10,
        color: Theme.of(context).brightness == Brightness.dark
            ? Theme.of(context).scaffoldBackgroundColor
            : AppColors.primary,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
            IconButton(
              padding: EdgeInsets.zero,
              icon: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.home, color: _index == 0 ? Colors.white : Colors.white70),
                  const SizedBox(height: 4),
                  const SizedBox(
                    width: 44,
                    child: Text(
                      'Home',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ],
              ),
              onPressed: () => setState(() => _index = 0),
            ),
            IconButton(
              padding: EdgeInsets.zero,
              icon: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_on_outlined, color: _index == 1 ? Colors.white : Colors.white70),
                  const SizedBox(height: 4),
                  const SizedBox(
                    width: 44,
                    child: Text(
                      'Map',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ],
              ),
              onPressed: () => setState(() => _index = 1),
            ),
            const SizedBox(width: 40),
            IconButton(
              padding: EdgeInsets.zero,
              icon: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border, color: _index == 2 ? Colors.white : Colors.white70),
                  const SizedBox(height: 4),
                  const SizedBox(
                    width: 44,
                    child: Text(
                      'Love',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ],
              ),
              onPressed: () => setState(() => _index = 2),
            ),
            IconButton(
              padding: EdgeInsets.zero,
              icon: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.person, color: _index == 3 ? Colors.white : Colors.white70),
                  const SizedBox(height: 4),
                  const SizedBox(
                    width: 44,
                    child: Text(
                      'Profile',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ],
              ),
              onPressed: () => setState(() => _index = 3),
            ),
          ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: _goToAddEvent,
        backgroundColor: isDark ? Theme.of(context).scaffoldBackgroundColor : AppColors.primary,
        foregroundColor: Colors.white,
        shape: CircleBorder(side: BorderSide(color: isDark ? AppColors.stroke : Colors.white, width: 4)),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}