import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:therayu_doctor/doctor_app/pages/screens/live_camera_screen.dart';
import 'package:therayu_doctor/utils/images.dart';
import 'package:therayu_doctor/yoga_app/pages/live_course/course_audience.dart';
import 'package:therayu_doctor/yoga_app/pages/live_course/course_chat.dart';

class YogaLiveConsultation extends StatefulWidget {
  const YogaLiveConsultation({super.key, required this.audienceData});

  final List<String> audienceData;

  @override
  State<YogaLiveConsultation> createState() => _YogaLiveConsultationState();
}

class _YogaLiveConsultationState extends State<YogaLiveConsultation> {
  bool _isCameraEnabled = true;
  bool _isMicEnabled = true;
  bool _isHandRaised = true;
  int _chatUnread = 3;

  void _toggleCamera() => setState(() => _isCameraEnabled = !_isCameraEnabled);
  void _toggleMic() => setState(() => _isMicEnabled = !_isMicEnabled);
  void _toggleHandRaise() => setState(() => _isHandRaised = !_isHandRaised);
  void _endCall() {
    setState(() {
      Navigator.pop(context);
    });
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.audienceData.length;
    final visibleCount = total > 5 ? 5 : total;
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bluetooth, color: Colors.black54),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black54),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        minimum: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            // host camera view
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  SizedBox(
                    height: 300,
                    child: LiveCameraScreen(
                      isCameraEnabled: _isCameraEnabled,
                      isMicrophoneEnabled: _isMicEnabled,
                    ),
                  ),
                  // host label
                  Positioned(
                    top: 8,
                    left: 8,
                    child: const Text(
                      'Jack Doe (HOST)',
                      style: TextStyle(
                        color: Color(0xfb0A3547),
                        fontSize: 15,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // camera switch button
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton(
                      onPressed: () {},
                      icon: SvgPicture.asset(
                        LiveCourse.cameraSwitchButtonIcon,
                        width: 20,
                        height: 20,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                  // comment overlay
                  Positioned(
                    bottom: 12,
                    right: 5, // keep a small gutter
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        // keep it compact; tweak 0.65..0.7 to taste
                        maxWidth: MediaQuery.of(context).size.width * 0.68,
                      ),
                      child: Stack(
                        children: [
                          // Bubble
                          Container(
                            padding: const EdgeInsets.fromLTRB(
                              48,
                              10,
                              12,
                              10,
                            ), // space for avatar on the left
                            decoration: BoxDecoration(
                              color: const Color(0xCC0C3C54),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                // Title line
                                Text(
                                  'John Doe commented',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    height: 1.2,
                                  ),
                                ),
                                SizedBox(height: 2),
                                // Message
                                Text(
                                  'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    height: 1.2,
                                  ),
                                  softWrap: true,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),

                          // Avatar overlapping the bubble
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: const CircleAvatar(
                              radius: 18,
                              backgroundImage: AssetImage(Profile.profile1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // audience grid
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Audience',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        const cols = 3;
                        const rows = 2;
                        const hSpace = 10.0;
                        const vSpace = 10.0;
                        final tileWidth =
                            (constraints.maxWidth - hSpace * (cols - 1)) / cols;
                        final tileHeight =
                            (constraints.maxHeight - vSpace * (rows - 1)) /
                            rows;
                        final aspect = tileWidth / tileHeight;
                        final tiles = <Widget>[];
                        for (int i = 0; i < visibleCount; i++) {
                          tiles.add(_audienceTile(widget.audienceData[i]));
                        }
                        if (total > 5) {
                          final remaining = total - 5;
                          tiles.add(
                            // Make the last tile clickable -> navigates to audience list page
                            InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CourseAudience(
                                      audienceNames: widget.audienceData,
                                    ),
                                  ),
                                );
                              },
                              child: _audienceTile(
                                '+$remaining more',
                                isMore: true,
                              ),
                            ),
                          );
                        }
                        return GridView.count(
                          physics: const NeverScrollableScrollPhysics(),
                          primary: false,
                          padding: EdgeInsets.zero,
                          crossAxisCount: cols,
                          childAspectRatio: aspect,
                          crossAxisSpacing: hSpace,
                          mainAxisSpacing: vSpace,
                          children: tiles,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 6),
            // buttons bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _controlButton(
                  LiveCourse.chatBubbleIcon,
                  badgeCount: _chatUnread,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const InCallMessagesScreen(),
                      ),
                    );
                  },
                ),
                _controlButton(
                  _isCameraEnabled
                      ? LiveCourse.cameraOnIcon
                      : LiveCourse.cameraOffIcon,
                  onPressed: _toggleCamera,
                  buttonBgColor: _isCameraEnabled
                      ? Colors.white
                      : Color(0xfbFF2727),
                  borderColor: _isCameraEnabled
                      ? Colors.grey
                      : const Color(0xfbFF2727),
                  iconColor: _isCameraEnabled
                      ? const Color(0xfb0A3547)
                      : Colors.white,
                ),
                _controlButton(
                  _isMicEnabled
                      ? LiveCourse.micOnIcon
                      : LiveCourse.audienceMuteIcon,
                  onPressed: _toggleMic,
                  buttonBgColor: _isMicEnabled
                      ? Colors.white
                      : Color(0xfbFF2727),
                  borderColor: _isMicEnabled
                      ? Colors.grey
                      : const Color(0xFFE02424),
                ),
                _controlButton(
                  _isHandRaised
                      ? LiveCourse.handRaiseIcon
                      : LiveCourse.handRaiseIcon,
                  onPressed: _toggleHandRaise,
                  buttonBgColor: _isHandRaised
                      ? Colors.white
                      : Color(0xfb3FA5B1),
                  borderColor: _isHandRaised
                      ? Colors.grey
                      : const Color(0xfb3FA5B1),
                  iconColor: _isHandRaised
                      ? const Color(0xfb0A3547)
                      : Colors.white,
                ),
                _controlButton(
                  LiveCourse.hangUpCallIcon,
                  onPressed: () {
                    _endCall();
                  },
                  buttonBgColor: Color(0xfbFF2727),
                  borderColor: const Color(0xfbFF2727),
                  iconColor: Colors.white,
                ),
              ],
            ),
            SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  Widget _audienceTile(String name, {bool isMore = false}) {
    return Container(
      height: 12,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!isMore)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.grey,
                  backgroundImage: AssetImage(Profile.profile1),
                ),
                const SizedBox(height: 6),
                Text(name, style: const TextStyle(fontSize: 12)),
              ],
            )
          else
            Text(
              name,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          if (!isMore)
            Positioned(
              top: 6,
              right: 6,
              child: SvgPicture.asset(
                LiveCourse.audienceMuteIcon,
                height: 19,
                width: 19,
              ),
            ),
        ],
      ),
    );
  }

  Widget _controlButton(
    String icon, {
    VoidCallback? onPressed,
    double diameter = 48,
    Color borderColor = Colors.grey,
    Color buttonBgColor = Colors.white,
    int? badgeCount,
    Color? iconColor,
  }) {
    final String? badgeText = (badgeCount != null && badgeCount > 0)
        ? (badgeCount > 99 ? '99+' : '$badgeCount')
        : null;
    return SizedBox(
      width: diameter,
      height: diameter,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: OutlinedButton(
              onPressed: onPressed ?? () {},
              style: OutlinedButton.styleFrom(
                backgroundColor: buttonBgColor,
                shape: const CircleBorder(),
                side: BorderSide(color: borderColor, width: 2),
                padding: const EdgeInsets.all(12),
              ),
              child: SvgPicture.asset(icon, color: iconColor),
            ),
          ),
          if (badgeText != null)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                decoration: BoxDecoration(
                  color: const Color(0xfb0AB41E),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  badgeText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
