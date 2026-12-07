import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class MediaUpload extends StatelessWidget {
  const MediaUpload({super.key});

  void _showMediaOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.image),
                title: const Text("Upload Image"),
                onTap: () {
                  Navigator.pop(ctx);
                  // image picker
                },
              ),
              ListTile(
                leading: const Icon(Icons.videocam),
                title: const Text("Upload Video"),
                onTap: () {
                  Navigator.pop(ctx);
                  // video picker
                },
              ),
              ListTile(
                leading: const Icon(Icons.link),
                title: const Text("Add Link"),
                onTap: () {
                  Navigator.pop(ctx);
                  // link
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showMediaOptions(context),
      child: Container(
        height: 114,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Container(
          height: 105,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey.shade200,
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  "assets/icons/upload_filled.svg",
                  width: 40,
                  height: 40,
                ),
                SizedBox(height: 8),
                Text(
                  "Image / Video / Link",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Poppins',
                    color: Color(0xff939393),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}