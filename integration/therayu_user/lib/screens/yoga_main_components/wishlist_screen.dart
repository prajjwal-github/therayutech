import 'package:flutter/material.dart';
import 'package:therayu_user/utils/colors.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  final List<_WishlistItem> _items = [
    _WishlistItem(
      id: 1,
      title: 'Bhramari Pranayama',
      instructor: 'Priya Sharma',
      level: 'Beginner',
      duration: '30 min',
      price: 1800,
    ),
    _WishlistItem(
      id: 2,
      title: 'Yoga for Back Relief',
      instructor: 'Arjun Mehta',
      level: 'Intermediate',
      duration: '45 min',
      price: 2200,
    ),
    _WishlistItem(
      id: 3,
      title: 'Mindful Vinyasa Flow',
      instructor: 'Sneha Patel',
      level: 'Advanced',
      duration: '60 min',
      price: 2600,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: const Text(
          'Wishlist',
          style: TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_items.isNotEmpty)
            TextButton(
              onPressed: () => setState(() => _items.clear()),
              child: const Text(
                'Clear All',
                style: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontSize: 13,
                  color: Colors.red,
                ),
              ),
            ),
        ],
      ),
      body: _items.isEmpty
          ? _buildEmptyState()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) =>
                  _WishlistCard(
                    item: _items[index],
                    onRemove: () => setState(() => _items.removeAt(index)),
                    onEnroll: () => Navigator.pushNamed(
                      context,
                      'course_details',
                      arguments: {'sessionId': _items[index].id},
                    ),
                  ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.favorite_border_rounded,
              size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text(
            'Your wishlist is empty',
            style: TextStyle(
              fontFamily: 'PoppinsRegular',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(primaryColor),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Save courses you love to come back to them later.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'PoppinsRegular',
              fontSize: 13,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(secondaryColor),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            ),
            child: const Text(
              'Browse Courses',
              style: TextStyle(
                  fontFamily: 'PoppinsRegular', fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _WishlistItem {
  final int id;
  final String title;
  final String instructor;
  final String level;
  final String duration;
  final double price;

  const _WishlistItem({
    required this.id,
    required this.title,
    required this.instructor,
    required this.level,
    required this.duration,
    required this.price,
  });
}

class _WishlistCard extends StatelessWidget {
  final _WishlistItem item;
  final VoidCallback onRemove;
  final VoidCallback onEnroll;

  const _WishlistCard({
    required this.item,
    required this.onRemove,
    required this.onEnroll,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top banner strip
          Container(
            height: 6,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(secondaryColor), Color(activeColor)],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 50,
                      width: 50,
                      decoration: BoxDecoration(
                        color: const Color(secondaryColor)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.self_improvement_rounded,
                          color: Color(secondaryColor), size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontFamily: 'PoppinsRegular',
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: Color(primaryColor),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'By ${item.instructor}',
                            style: TextStyle(
                                fontFamily: 'PoppinsRegular',
                                fontSize: 12,
                                color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: onRemove,
                      child: const Icon(Icons.favorite_rounded,
                          color: Colors.red, size: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _Chip(item.level),
                    const SizedBox(width: 8),
                    _Chip(item.duration),
                    const Spacer(),
                    Text(
                      '₹${item.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: Color(primaryColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: FilledButton(
                    onPressed: onEnroll,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(secondaryColor),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text(
                      'Enroll Now',
                      style: TextStyle(
                          fontFamily: 'PoppinsRegular',
                          fontSize: 13,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7F9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'PoppinsRegular',
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: Color(primaryColor),
        ),
      ),
    );
  }
}
