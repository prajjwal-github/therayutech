import 'package:flutter/material.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/utils/colors.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  int selectedLevel = 2;
  int appRating = 0;

  final List<String> emojiImages = [
    'assets/images/worst.png',
    'assets/images/not_good.png',
    'assets/images/fine.png',
    'assets/images/look_good.png',
    'assets/images/very_good.png',
  ];

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final emojiNames = [
      t.emojiWorst,
      t.emojiNotGood,
      t.emojiFine,
      t.emojiLookGood,
      t.emojiVeryGood,
    ];
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 18),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          t.rowFeedback,
          style: const TextStyle(
            color: Color(0xFF1C4F65),
            fontWeight: FontWeight.w700,
            fontFamily: 'PoppinsRegular',
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Instructor Rating
              Text(
                t.fbYogaRating,
                style: const TextStyle(
                  color: Color(primaryColor),
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                t.fbYogaRatingSub,
                style: const TextStyle(
                  color: Color(primaryColor),
                  fontSize: 12,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(5, (index) {
                  bool isActive = index <= selectedLevel;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedLevel = index;
                      });
                    },
                    child: Opacity(
                      opacity: isActive ? 1.0 : 0.3,
                      child: SizedBox(
                        height: 80, // Height of both emoji and text
                        child: Column(
                          children: [
                            Image.asset(
                              emojiImages[index],
                              width: 40,
                              height: 40,
                              fit: BoxFit.contain,
                            ),
                            SizedBox(
                              width: 50,
                              child: Text(
                                textAlign: TextAlign.center,
                                emojiNames[index],
                                style: TextStyle(
                                  color: isActive
                                      ? const Color(primaryColor)
                                      : const Color(0xff3FA5B1),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 10),

              SliderTheme(
                data: SliderTheme.of(context).copyWith(trackHeight: 8.0),
                child: Slider(
                  value: selectedLevel.toDouble(),
                  padding: EdgeInsets.all(0),
                  min: 0,
                  max: 4,
                  divisions: 4,
                  activeColor: const Color(primaryColor),
                  thumbColor: const Color(0xff3FA5B1),
                  inactiveColor: const Color(0xffA5E0DD),
                  onChanged: (value) {
                    setState(() {
                      selectedLevel = value.round();
                    });
                  },
                ),
              ),

              const SizedBox(height: 16),

              /// Instructor Feedback
              Text(
                t.fbAdditional,
                style: const TextStyle(
                  color: Color(primaryColor),
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                minLines: 2,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: t.fbCommentsHint,
                  hintStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                    color: Color(0xFFAAAAAA),
                  ),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              /// App Rating
              Text(
                t.fbAppRating,
                style: const TextStyle(
                  color: Color(primaryColor),
                  fontSize: 16,
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                t.fbServiceRating,
                style: const TextStyle(
                  color: Color(primaryColor),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      Icons.star,
                      size: 35,
                      color: index < appRating ? Colors.amber : Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        appRating = index + 1;
                      });
                    },
                  );
                }),
              ),

              const SizedBox(height: 8),

              /// App Feedback
              Text(
                t.fbAdditional,
                style: const TextStyle(
                  color: Color(0xFF1C4F65),
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                minLines: 2,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: t.fbCommentsHint,
                  hintStyle: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                    color: Color(0xFFB0B0B0),
                  ),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              /// Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff3FA5B1),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    // submit logic
                  },
                  child: Text(
                    t.fbSubmit,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
