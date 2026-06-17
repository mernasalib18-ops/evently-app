import 'package:evently/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../UserProvider.dart';
import '../../localization/locale_provider.dart';
import '../../theme/theme_provider.dart';
import '../tabs/event_details_page.dart';

class HomePage extends StatefulWidget {
  final List<Map<String, dynamic>> events;
  final void Function(Map<String, dynamic> event) onToggleFavourite;
  const HomePage({super.key, required this.events, required this.onToggleFavourite});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _resolveEventImageForTheme(BuildContext context, String? imagePath) {
    if (imagePath == null) return '';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (!isDark) return imagePath;
    
    if (imagePath.contains('addEvent/1.png')) return 'assets/DarkMod/bookClub.png';
    if (imagePath.contains('addEvent/Sport.png')) return 'assets/DarkMod/Sport.png';
    if (imagePath.contains('addEvent/Birthday.png')) return 'assets/DarkMod/birthday.png';
    if (imagePath.contains('addEvent/Eating.png')) return 'assets/DarkMod/eating.png';
    if (imagePath.contains('addEvent/Holiday.png')) return 'assets/DarkMod/holiday.png';
    if (imagePath.contains('addEvent/WorkShop.png')) return 'assets/DarkMod/workshop.png';
    if (imagePath.contains('addEvent/Exhibition.png')) return 'assets/DarkMod/exhibition.png';
    if (imagePath.contains('addEvent/Meeting.png')) return 'assets/DarkMod/meeting.png';
    if (imagePath.contains('addEvent/Gaming.png')) return 'assets/DarkMod/gaming.png';
    
    return imagePath;
  }
  String selectedCategory = 'All';
  String _monthAbbrev(int month) {
    const names = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"];
    if (month < 1 || month > 12) return "";
    return names[month - 1];
  }

  bool _hasValidDate(String? dateStr) {
    if (dateStr == null) return false;
    final trimmed = dateStr.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'no date') return false;
    if (!trimmed.contains('/')) return false;
    final parts = trimmed.split('/');
    if (parts.length < 2) return false;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    return (day != null && day > 0) && (month != null && month >= 1 && month <= 12);
  }

  Widget _buildDateBadge(String? dateStr) {
    int day = 0; int month = 0;
    if (dateStr != null && dateStr.contains('/')) {
      final parts = dateStr.split('/');
      if (parts.length >= 2) {
        day = int.tryParse(parts[0]) ?? 0;
        month = int.tryParse(parts[1]) ?? 0;
      }
    }
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCAD3FF)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            day == 0 ? '' : day.toString(),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF5669FF)),
          ),
          Text(
            _monthAbbrev(month),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF5669FF)),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final events = widget.events;
    final user = context.watch<UserProvider?>();
    final localeProvider = context.watch<LocaleProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    String normalize(String v) {
      if (v.contains('Sport')) return 'Sport';
      if (v.contains('Birthday')) return 'Birthday';
      if (v.contains('Book')) return 'Book Club';
      if (v.contains('Eating')) return 'Eating';
      if (v.contains('Holiday')) return 'Holiday';
      if (v.contains('Workshop') || v.contains('Work Shop')) return 'Workshop';
      if (v.contains('Exhibition')) return 'Exhibition';
      if (v.contains('Meeting')) return 'Meeting';
      if (v.contains('Gaming')) return 'Gaming';
      return v;
    }
    final filtered = selectedCategory == 'All'
        ? events
        : events.where((e) => normalize((e['category'] ?? '').toString()) == selectedCategory).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: 1 + filtered.length,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _HomeHeader(
              userName: (user != null && user.name.isNotEmpty) ? user.name : 'No Name',
              locationText: 'Cairo , Egypt',
              selected: selectedCategory,
              onSelect: (v) => setState(() => selectedCategory = v),
              isDark: themeProvider.themeMode == ThemeMode.dark,
              onToggleTheme: (v) => themeProvider.toggleTheme(v),
              currentLang: localeProvider.locale.languageCode.toUpperCase(),
              onToggleLang: () {
                final next = localeProvider.locale.languageCode == 'en' ? const Locale('ar') : const Locale('en');
                localeProvider.setLocale(next);
              },
            );
          }
          final event = filtered[index - 1];
          return GestureDetector(
            onTap: () async {
              final updated = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EventDetailsPage(
                    initialEvent: Map<String, dynamic>.from(event),
                  ),
                ),
              );
              if (updated != null) {
                setState(() {
                  final originalIdx = widget.events.indexOf(event);
                  if (originalIdx != -1) {
                    widget.events[originalIdx] = updated;
                  }
                });
              }
            },
            child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary),
              boxShadow: [
                BoxShadow(
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  Image.asset(
                    _resolveEventImageForTheme(context, event["image"] as String?),
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  if (_hasValidDate(event["date"] as String?))
                    Positioned(
                      top: 10,
                      left: 10,
                      child: _buildDateBadge(event["date"] as String?),
                    ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Theme.of(context).scaffoldBackgroundColor
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF2A2B35)
                              : const Color(0xFFE6E6E6),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              (event["desc"] as String?)?.isNotEmpty == true
                                  ? event["desc"]
                                  : (event["title"] ?? ""),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black87,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => widget.onToggleFavourite(event),
                            child: Icon(
                              event["isFav"] == true ? Icons.favorite : Icons.favorite_border,
                              color: const Color(0xFF5669FF),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ),
          );
        },
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  final String userName;
  final String locationText;
  final String selected;
  final ValueChanged<String> onSelect;
  final bool isDark;
  final ValueChanged<bool> onToggleTheme;
  final String currentLang;
  final VoidCallback onToggleLang;

  const _HomeHeader({
    required this.userName,
    required this.locationText,
    required this.selected,
    required this.onSelect,
    required this.isDark,
    required this.onToggleTheme,
    required this.currentLang,
    required this.onToggleLang,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Theme.of(context).scaffoldBackgroundColor
            : const Color(0xFF5669FF),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome Back ✨',
                      style: TextStyle(color: AppColors.stroke, fontSize: 14),
                    ),
                    Text(
                      userName,
                      style: const TextStyle(color: AppColors.stroke, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: AppColors.stroke, size: 16),
                        const SizedBox(width: 6),
                        Text(locationText, style: const TextStyle(color: AppColors.stroke, fontSize: 14)),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  InkWell(
                    onTap: () => onToggleTheme(!isDark),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 36,
                      width: 36,
                      decoration: BoxDecoration(color: AppColors.stroke.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                      child: Icon(isDark ? Icons.nightlight_round : Icons.wb_sunny, color: AppColors.stroke),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: onToggleLang,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.stroke, borderRadius: BorderRadius.circular(12)),
                      child: Text(currentLang, style: const TextStyle(color: Color(0xFF5669FF), fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                const SizedBox(width: 4),
                _FilterChipItem(label: 'All', icon: Icons.explore_outlined, selected: selected == 'All', onTap: () => onSelect('All')),
                const SizedBox(width: 10),
                _FilterChipItem(label: 'Sport', icon: Icons.directions_bike, selected: selected == 'Sport', onTap: () => onSelect('Sport')),
                const SizedBox(width: 10),
                _FilterChipItem(label: 'Birthday', icon: Icons.cake_outlined, selected: selected == 'Birthday', onTap: () => onSelect('Birthday')),
                const SizedBox(width: 10),
                _FilterChipItem(label: 'Book Club', icon: Icons.menu_book, selected: selected == 'Book Club', onTap: () => onSelect('Book Club')),
                const SizedBox(width: 10),
                _FilterChipItem(label: 'Eating', icon: Icons.restaurant, selected: selected == 'Eating', onTap: () => onSelect('Eating')),
                const SizedBox(width: 10),
                _FilterChipItem(label: 'Holiday', icon: Icons.celebration, selected: selected == 'Holiday', onTap: () => onSelect('Holiday')),
                const SizedBox(width: 10),
                _FilterChipItem(label: 'Workshop', icon: Icons.build, selected: selected == 'Workshop', onTap: () => onSelect('Workshop')),
                const SizedBox(width: 10),
                _FilterChipItem(label: 'Exhibition', icon: Icons.museum, selected: selected == 'Exhibition', onTap: () => onSelect('Exhibition')),
                const SizedBox(width: 10),
                _FilterChipItem(label: 'Meeting', icon: Icons.business, selected: selected == 'Meeting', onTap: () => onSelect('Meeting')),
                const SizedBox(width: 10),
                _FilterChipItem(label: 'Gaming', icon: Icons.sports_esports, selected: selected == 'Gaming', onTap: () => onSelect('Gaming')),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? (isDark ? AppColors.primary : AppColors.background) : Colors.transparent,
          border: Border.all(color: AppColors.primary),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: selected ? (isDark ? AppColors.stroke : AppColors.primary) : Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(color: selected ? (isDark ? AppColors.stroke : AppColors.primary) : Colors.white, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}