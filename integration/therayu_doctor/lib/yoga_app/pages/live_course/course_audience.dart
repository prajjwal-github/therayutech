import 'package:flutter/material.dart';
import 'package:therayu_doctor/utils/images.dart';

class CourseAudience extends StatefulWidget {
  const CourseAudience({super.key, required this.audienceNames});

  final List<String> audienceNames;

  @override
  State<CourseAudience> createState() => _CourseAudienceState();
}

class _CourseAudienceState extends State<CourseAudience> {
  final TextEditingController _searchController = TextEditingController();

  // this list will be filtered based on search
  List<String> filteredAudience = [];

  @override
  void initState() {
    super.initState();
    filteredAudience = List.from(widget.audienceNames);
    _searchController.addListener(_filterSearchResults);
  }

  void _filterSearchResults() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredAudience = widget.audienceNames
          .where((name) => name.toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
          iconSize: 24,
        ),
        title: const Text(
          'Audience',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
            fontSize: 16,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.grey.shade300, height: 1.0),
        ),
      ),
      body: SafeArea(
        top: false,
        minimum: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search for people',
                  prefixIcon: const Icon(Icons.search_rounded),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.red),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.shade400),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF3FA5B1),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Audience list
            Expanded(
              child: ListView.separated(
                itemCount: filteredAudience.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  final name = filteredAudience[index];
                  final isHost = name.contains('(You)');
                  return ListTile(
                    leading: const CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.grey,
                      child: CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.grey,
                        backgroundImage: AssetImage(Profile.profile1),
                      ),
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        color: Color(0xfb093547),
                      ),
                    ),
                    subtitle: isHost
                        ? const Text(
                            'Meeting Host',
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          )
                        : null,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.mic_off, color: Color(0xfb4A4A4A)),
                        SizedBox(width: 12),
                        Icon(Icons.push_pin_outlined, color: Color(0xfb4A4A4A)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
