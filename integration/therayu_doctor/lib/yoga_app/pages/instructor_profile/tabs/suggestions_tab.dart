import 'package:flutter/material.dart';

class SuggestionsTab extends StatelessWidget {
  final List<Map<String, dynamic>> suggestions;

  const SuggestionsTab({super.key, required this.suggestions});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16.0),
      itemCount: suggestions.length,
      separatorBuilder: (context, index) => const Divider(),
      itemBuilder: (context, index) {
        final suggestion = suggestions[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                suggestion['text'],
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: List.generate(5, (starIndex) {
                  return Icon(
                    Icons.star,
                    size: 16,
                    color: starIndex < (suggestion['rating'] as int)
                        ? const Color(0xFFFFC107)
                        : Colors.grey[300],
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }
}
