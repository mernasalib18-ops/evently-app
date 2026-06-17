import 'package:flutter/material.dart';
import '../../utils/image_assets.dart';
import '../../utils/app_colors.dart';
import 'add_event_tab.dart';

class EventDetailsPage extends StatefulWidget {
  final Map<String, dynamic> initialEvent;
  const EventDetailsPage({super.key, required this.initialEvent});

  @override
  State<EventDetailsPage> createState() => _EventDetailsPageState();
}

class _EventDetailsPageState extends State<EventDetailsPage> {
  late Map<String, dynamic> event;
  String _resolveImageForTheme(BuildContext context, String? imagePath) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (!isDark) return imagePath ?? ImageAssets.BookClub;
    if (imagePath == null) return ImageAssets.BookClubDark;
    if (imagePath.contains('addEvent/1.png')) return ImageAssets.BookClubDark;
    if (imagePath.contains('addEvent/Sport.png')) return ImageAssets.SportDark;
    if (imagePath.contains('addEvent/Birthday.png')) return ImageAssets.BirthdayDark;
    return imagePath;
  }

  @override
  void initState() {
    super.initState();
    event = Map<String, dynamic>.from(widget.initialEvent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final updated = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateEventPage(initialEvent: event),
                ),
              );
              if (updated != null) {
                setState(() {
                  event = Map<String, dynamic>.from(updated);
                });
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pop(context, event),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.check),
        label: const Text('Done'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              _resolveImageForTheme(context, event['image'] as String?),
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event['title'] ?? '',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.event, size: 18),
                      const SizedBox(width: 6),
                      Text('${event['date']} • ${event['time']}'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.place, size: 18),
                      const SizedBox(width: 6),
                      Expanded(child: Text(event['location'] ?? '')),
                    ],
                  ),
                  const Divider(height: 24),
                  const Text('Description', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text(event['desc'] ?? ''),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
