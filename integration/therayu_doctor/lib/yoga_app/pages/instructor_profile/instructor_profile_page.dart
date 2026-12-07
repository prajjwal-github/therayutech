import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:therayu_doctor/yoga_app/blocs/instructor_profile/instructor_profile_bloc.dart';
import 'package:therayu_doctor/yoga_app/blocs/instructor_profile/instructor_profile_events.dart';
import 'package:therayu_doctor/yoga_app/blocs/instructor_profile/instructor_profile_states.dart';
import 'package:therayu_doctor/yoga_app/pages/instructor_profile/tabs/about_tab.dart';
import 'package:therayu_doctor/yoga_app/pages/instructor_profile/tabs/finance_tab.dart';
import 'package:therayu_doctor/yoga_app/pages/instructor_profile/tabs/suggestions_tab.dart';

class InstructorProfilePage extends StatelessWidget {
  const InstructorProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          InstructorProfileBloc()..add(LoadInstructorProfile()),
      child: const _InstructorProfileView(),
    );
  }
}

class _InstructorProfileView extends StatelessWidget {
  const _InstructorProfileView();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Color(0xFF6BBBCD),
        statusBarBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: BlocBuilder<InstructorProfileBloc, InstructorProfileState>(
          builder: (context, state) {
            if (state is InstructorProfileLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is InstructorProfileError) {
              return const Center(child: Text("Couldn't load instructor profile. Please try again."));
            } else if (state is InstructorProfileLoaded) {
              return SafeArea(
                child: DefaultTabController(
                  length: 3,
                  child: NestedScrollView(
                    headerSliverBuilder: (context, innerBoxIsScrolled) {
                      return [
                        SliverToBoxAdapter(
                          child: _buildProfileHeader(
                            context,
                            state.profileData,
                          ),
                        ),
                        SliverPersistentHeader(
                          delegate: _SliverTabBarDelegate(
                            const TabBar(
                              labelColor: Color(0xFF3FA5B1),
                              unselectedLabelColor: Colors.grey,
                              indicatorColor: Color(0xFF3FA5B1),
                              tabs: [
                                Tab(text: 'About'),
                                Tab(text: 'Finance'),
                                Tab(text: 'Suggestions'),
                              ],
                            ),
                          ),
                          pinned: true,
                        ),
                      ];
                    },
                    body: TabBarView(
                      children: [
                        AboutTab(profileData: state.profileData),
                        FinanceTab(financeData: state.financeData),
                        SuggestionsTab(suggestions: state.suggestions),
                      ],
                    ),
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, Map<String, dynamic> data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 20, right: 34, left: 34),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF6BBBCD), Color(0xFF3FA5B1)],
          begin: AlignmentGeometry.topCenter,
          end: AlignmentGeometry.bottomCenter,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        spacing: 15,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Instructor profile',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
            ),
          ),

          Container(
            width: double.maxFinite,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(300),
                topRight: Radius.circular(300),
              ),
              color: Colors.white,
            ),
            child: Column(
              children: [
                // Avatar
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: CircleAvatar(
                    radius: 46,
                    backgroundImage: data['image'] != null &&
                            (data['image'] as String).isNotEmpty
                        ? NetworkImage(data['image'] as String)
                        : const AssetImage(
                                'assets/images/dr_profile_image2.png')
                            as ImageProvider,
                  ),
                ),

                Text.rich(
                  textAlign: TextAlign.center,
                  TextSpan(
                    style: TextStyle(
                      fontSize: 16,
                      height: 19 / 16,
                      letterSpacing: -0.32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0A3547),
                    ),
                    text: "${data['name']}\n",
                    children: [
                      TextSpan(
                        style: TextStyle(
                          fontSize: 16,
                          height: 19 / 16,
                          letterSpacing: -0.32,
                          fontWeight: FontWeight.normal,
                          color: Color(0xFF939393),
                        ),
                        text:
                            "${data['title']}\nAge: ${data['age']}\n${data['location']}",
                      ),
                    ],
                  ),
                ),

                // Edit Profile Button
                GestureDetector(
                  onTap: () {},
                  child: const Text(
                    'Edit Profile',
                    style: TextStyle(
                      color: Color(0xFF3FA5B1),
                      fontSize: 14,
                      height: 21 / 14,
                      letterSpacing: -0.32,
                      fontWeight: FontWeight.w600,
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

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverTabBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: Colors.white, child: _tabBar);
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return false;
  }
}
