import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/image_assets.dart';

class CreateEventPage extends StatefulWidget {
  final Map<String, dynamic>? initialEvent;
  const CreateEventPage({super.key, this.initialEvent});

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  String selectedCategory = "📚 Book Club";
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  String? eventLocation;

  @override
  void initState() {
    super.initState();
    final e = widget.initialEvent;
    if (e != null) {
      _titleController.text = e["title"] ?? "";
      _descController.text = e["desc"] ?? "";
      selectedCategory = _normalizeCategory((e["category"] ?? "Book Club").toString());
      final dateStr = e["date"] as String?;
      if (dateStr != null && dateStr.contains('/')) {
        final parts = dateStr.split('/');
        if (parts.length == 3) {
          final d = int.tryParse(parts[0]);
          final m = int.tryParse(parts[1]);
          final y = int.tryParse(parts[2]);
          if (d != null && m != null && y != null) {
            selectedDate = DateTime(y, m, d);
          }
        }
      }
      final timeStr = e["time"] as String?;
      if (timeStr != null && timeStr.contains(':')) {
        final pm = timeStr.toLowerCase().contains('pm');
        final clean = timeStr.replaceAll(RegExp(r'[^0-9:]'), '');
        final tParts = clean.split(':');
        if (tParts.length >= 2) {
          final h = int.tryParse(tParts[0]);
          final min = int.tryParse(tParts[1]);
          if (h != null && min != null) {
            selectedTime = TimeOfDay(hour: pm && h < 12 ? h + 12 : h, minute: min);
          }
        }
      }
      eventLocation = e["location"] as String?;
    }
  }

  String get _selectedImagePath {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    switch (selectedCategory) {
      case "Sport":
        return isDark ? ImageAssets.SportDark : ImageAssets.Sport;
      case "Birthday":
        return isDark ? ImageAssets.BirthdayDark : ImageAssets.Birthday;
      case "Eating":
        return isDark ? ImageAssets.EatingDark : ImageAssets.Eating;
      case "Holiday":
        return isDark ? ImageAssets.HolidayDark : ImageAssets.Holiday;
      case "Workshop":
        return isDark ? ImageAssets.WorkshopDark : ImageAssets.Workshop;
      case "Exhibition":
        return isDark ? ImageAssets.ExhibitionDark : ImageAssets.Exhibition;
      case "Meeting":
        return isDark ? ImageAssets.MeetingDark : ImageAssets.Meeting;
      case "Gaming":
        return isDark ? ImageAssets.GamingDark : ImageAssets.Gaming;
      case "📚 Book Club":
      case "Book Club":
      default:
        return isDark ? ImageAssets.BookClubDark : ImageAssets.BookClub;
    }
  }

  String _normalizeCategory(String value) {
    if (value.contains('Sport')) return 'Sport';
    if (value.contains('Birthday')) return 'Birthday';
    if (value.contains('Book')) return 'Book Club';
    if (value.contains('Eating')) return 'Eating';
    if (value.contains('Holiday')) return 'Holiday';
    if (value.contains('Workshop')) return 'Workshop';
    if (value.contains('Exhibition')) return 'Exhibition';
    if (value.contains('Meeting')) return 'Meeting';
    if (value.contains('Gaming')) return 'Gaming';
    return value;
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      setState(() => selectedTime = time);
    }
  }

  Future<void> _pickLocation() async {
    final controller = TextEditingController(text: eventLocation);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Enter Event Location"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: "e.g. Cairo University",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text("Save"),
          ),
        ],
      ),
    );

    if (result != null && result.trim().isNotEmpty) {
      setState(() => eventLocation = result.trim());
    }
  }

  void _submitEvent() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Event title cannot be empty")),
      );
      return;
    }

    String formattedDate = selectedDate == null
        ? "No Date"
        : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}";

    String formattedTime =
    selectedTime == null ? "No Time" : selectedTime!.format(context);

    final eventData = {
      "title": _titleController.text,
      "desc": _descController.text,
      "category": _normalizeCategory(selectedCategory),
      "date": formattedDate,
      "time": formattedTime,
      "location": eventLocation ?? "No Location",
      "image": _selectedImagePath,
      "isFav": widget.initialEvent != null ? (widget.initialEvent!["isFav"] == true) : false,
    };

    Navigator.pop(context, eventData);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialEvent != null ? "Edit Event" : "Create Event"),
        centerTitle: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        foregroundColor: isDark ? Colors.white : Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                _selectedImagePath,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _CategoryChip(
                  icon: Icons.menu_book,
                  label: "Book Club",
                  selected: selectedCategory == "Book Club" || selectedCategory == "📚 Book Club",
                  onTap: () => setState(() => selectedCategory = "Book Club"),
                ),
                _CategoryChip(
                  icon: Icons.directions_bike,
                  label: "Sport",
                  selected: selectedCategory == "Sport",
                  onTap: () => setState(() => selectedCategory = "Sport"),
                ),
                _CategoryChip(
                  icon: Icons.cake_outlined,
                  label: "Birthday",
                  selected: selectedCategory == "Birthday",
                  onTap: () => setState(() => selectedCategory = "Birthday"),
                ),
                _CategoryChip(
                  icon: Icons.restaurant,
                  label: "Eating",
                  selected: selectedCategory == "Eating",
                  onTap: () => setState(() => selectedCategory = "Eating"),
                ),
                _CategoryChip(
                  icon: Icons.celebration,
                  label: "Holiday",
                  selected: selectedCategory == "Holiday",
                  onTap: () => setState(() => selectedCategory = "Holiday"),
                ),
                _CategoryChip(
                  icon: Icons.build,
                  label: "Workshop",
                  selected: selectedCategory == "Workshop",
                  onTap: () => setState(() => selectedCategory = "Workshop"),
                ),
                _CategoryChip(
                  icon: Icons.museum,
                  label: "Exhibition",
                  selected: selectedCategory == "Exhibition",
                  onTap: () => setState(() => selectedCategory = "Exhibition"),
                ),
                _CategoryChip(
                  icon: Icons.business,
                  label: "Meeting",
                  selected: selectedCategory == "Meeting",
                  onTap: () => setState(() => selectedCategory = "Meeting"),
                ),
                _CategoryChip(
                  icon: Icons.sports_esports,
                  label: "Gaming",
                  selected: selectedCategory == "Gaming",
                  onTap: () => setState(() => selectedCategory = "Gaming"),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text("Title", style: TextStyle(fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: "Event Title",
                prefixIcon: const Icon(Icons.edit_outlined),
                filled: true,
                fillColor: isDark ? Theme.of(context).scaffoldBackgroundColor : Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
            ),
            const SizedBox(height: 16),
            Text("Description",
                style: TextStyle(fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
            const SizedBox(height: 8),
            TextField(
              controller: _descController,
              decoration: InputDecoration(
                hintText: "Event Description",
                filled: true,
                fillColor: isDark ? Theme.of(context).scaffoldBackgroundColor : Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              maxLines: 3,
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
            ),
            const SizedBox(height: 20),
            _PickerRow(
              icon: Icons.calendar_today,
              label: "Event Date",
              actionText: selectedDate == null
                  ? "Choose Date"
                  : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
              onPressed: _pickDate,
            ),
            const SizedBox(height: 8),
            _PickerRow(
              icon: Icons.access_time,
              label: "Event Time",
              actionText:
                  selectedTime == null ? "Choose Time" : selectedTime!.format(context),
              onPressed: _pickTime,
            ),
            const SizedBox(height: 20),
            InkWell(
              onTap: _pickLocation,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  color: isDark ? Theme.of(context).scaffoldBackgroundColor : Colors.white,
                  border: Border.all(color: AppColors.primary),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF202233) : const Color(0xFFEFF2FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.location_on, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        eventLocation ?? "Choose Event Location",
                        style: const TextStyle(color: AppColors.primary),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.primary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitEvent,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  widget.initialEvent != null ? "Save Changes" : "Add Event",
                  style: const TextStyle(fontSize: 20, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: isDark ? Colors.white : null),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: isDark ? Colors.white : null)),
        ],
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(color: selected ? Colors.white : (isDark ? Colors.white : Colors.black)),
      avatarBorder: const CircleBorder(),
      shape: StadiumBorder(
        side: BorderSide(color: selected ? AppColors.primary : const Color(0xFFCAD3FF)),
      ),
      backgroundColor: isDark ? const Color(0xFF101127) : Colors.white,
    );
  }
}

class _PickerRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String actionText;
  final VoidCallback onPressed;

  const _PickerRow({
    required this.icon,
    required this.label,
    required this.actionText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(icon, color: isDark ? Colors.white : Colors.black87),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black),
          ),
        ),
        TextButton(
          onPressed: onPressed,
          child: Text(actionText, style: const TextStyle(color: AppColors.primary)),
        ),
      ],
    );
  }
}