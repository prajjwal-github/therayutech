import 'package:flutter/material.dart';

import '../../../components/custom_clipper.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4, // About, Schedule, Finance, Review
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                floating: false,
                snap: false,
                elevation: 0,
                backgroundColor: Colors.teal,
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.parallax,
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Background gradient
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.teal, Colors.cyan],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),

                      // Profile section
                      Positioned(
                        bottom: 20,
                        left: 20,
                        child: Column(
                          children: [
                            ClipPath(
                              clipper: SemiCircleClipper(),
                              child: Container(
                                // width: 529,
                                height: 189,
                                decoration: BoxDecoration(
                                  color: Color(0XFF52AFBD),
                                  // borderRadius: BorderRadius.circular(200),
                                ),
                              ),
                            ),
                            Column(
                              // mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(height: 60),
                                Container(
                                  width: 144,
                                  height: 144,
                                  decoration: BoxDecoration(
                                    // borderRadius: BorderRadius.circular(144),
                                    shape: BoxShape.circle,
                                    color: Color(0XFF3FA5B1),
                                  ),
                                  clipBehavior: Clip.hardEdge,
                                  child: Image.asset(
                                    'assets/images/dr_profile_image2.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Text(
                                  'Orthopedic',
                                  style: TextStyle(
                                    color: Color(0XFF3FA5B1),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      color: Color(0XFF3FA5B1),
                                    ),
                                    Text(
                                      'Pune',
                                      style: TextStyle(
                                        color: Color(0XFF3FA5B1),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'email@email.com',
                                  style: TextStyle(
                                    color: Color(0XFF3FA5B1),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Top-right icons (only visible when expanded)
                      Positioned(
                        top: 40,
                        right: 16,
                        child: Row(
                          children: [
                            Icon(Icons.share, color: Colors.white),
                            SizedBox(width: 16),
                            Icon(Icons.more_vert, color: Colors.white),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                bottom: TabBar(
                  tabs: [
                    Tab(text: "About"),
                    Tab(text: "Schedule"),
                    Tab(text: "Finance"),
                    Tab(text: "Review"),
                  ],
                ),
              ),
            ];
          },
          body: TabBarView(
            children: [
              Center(child: Text("About Section")),
              Center(child: Text("Schedule Section")),
              Center(child: Text("Finance Section")),
              Center(child: Text("Review Section")),
            ],
          ),
        ),
      ),
    );
  }
}
