import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class FavouriteTab extends StatefulWidget {
  final List<Map<String, dynamic>> favourites;
  final void Function(Map<String, dynamic> event) onRemoveFavourite;
  const FavouriteTab({super.key, required this.favourites, required this.onRemoveFavourite});

  @override
  State<FavouriteTab> createState() => _FavouriteTabState();
}

class _FavouriteTabState extends State<FavouriteTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    String _resolveFavImageForTheme(BuildContext context, String? imagePath) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      if (!isDark) return imagePath ?? 'assets/addEvent/1.png';
      if (imagePath == null) return 'assets/DarkMod/bookClub.png';
      if (imagePath.contains('addEvent/1.png')) return 'assets/DarkMod/bookClub.png';
      if (imagePath.contains('addEvent/Sport.png')) return 'assets/DarkMod/Sport.png';
      if (imagePath.contains('addEvent/Birthday.png')) return 'assets/DarkMod/birthday.png';
      return imagePath;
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
    String _monthAbbrev(int month) {
      const names = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"];
      if (month < 1 || month > 12) return "";
      return names[month - 1];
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
            const SizedBox(height: 1),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? const Color(0xFF2A2B35) : const Color(0xFFCAD3FF);
    final all = widget.favourites;
    final q = _searchController.text.trim().toLowerCase();
    final filtered = q.isEmpty
        ? all
        : all.where((e) {
            final title = (e['title'] ?? '').toString().toLowerCase();
            final desc = (e['desc'] ?? '').toString().toLowerCase();
            return title.contains(q) || desc.contains(q);
          }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Favourite')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
              decoration: InputDecoration(
                hintText: 'Search for Event',
                hintStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black45),
                prefixIcon: Icon(Icons.search, color: isDark ? Colors.white70 : AppColors.primary),
                filled: true,
                fillColor: isDark ? Theme.of(context).scaffoldBackgroundColor : Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No favourites yet'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final event = filtered[index];
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.primary),
                          boxShadow: const [
                            BoxShadow(),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Stack(
                            children: [
                              Image.asset(
                                _resolveFavImageForTheme(context, event['image'] as String?),
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                              if (_hasValidDate(event['date'] as String?))
                                Positioned(
                                  top: 10,
                                  left: 10,
                                  child: _buildDateBadge(event['date'] as String?),
                                ),
                              Positioned(
                                left: 12,
                                right: 12,
                                bottom: 12,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isDark ? Theme.of(context).scaffoldBackgroundColor : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: isDark ? const Color(0xFF2A2B35) : const Color(0xFFE6E6E6)),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          (event['desc'] as String?)?.isNotEmpty == true ? event['desc'] : (event['title'] ?? ''),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: isDark ? Colors.white : Colors.black87,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: const Icon(Icons.favorite, color: Color(0xFF5669FF)),
                                        onPressed: () => widget.onRemoveFavourite(event),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
