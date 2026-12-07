import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:therayu_user/l10n/app_localizations.dart';

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          foregroundColor: Colors.black,
          title: Text(
            t.helpCenter,
            style: const TextStyle(
              color: Color(0xFF1F3D3E),
              fontWeight: FontWeight.w600,
            ),
          ),
          bottom: TabBar(
            indicatorColor: const Color(0xff3FA5B1),
            labelColor: const Color(0xff3FA5B1),
            unselectedLabelColor: Colors.grey,
            labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            tabs: [
              Tab(text: t.tabFaqs),
              Tab(text: t.tabContactUs),
            ],
          ),
        ),
        body: const TabBarView(children: [_FaqTab(), _ContactUsTab()]),
      ),
    );
  }
}

//////////////////// FAQ TAB ////////////////////

class _FaqTab extends StatelessWidget {
  const _FaqTab();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _FaqTile(question: t.faq1Q, answer: t.faq1A),
        _FaqTile(question: t.faq2Q, answer: t.faq2A),
        _FaqTile(question: t.faq3Q, answer: t.faq3A),
        _FaqTile(question: t.faq4Q, answer: t.faq4A),
        _FaqTile(question: t.faq5Q, answer: t.faq5A),
      ],
    );
  }
}

class _FaqTile extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqTile({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF7FAFC),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
          childrenPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 7,
          ),
          title: Text(
            question,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F3D3E),
            ),
          ),

          children: [
            Text(
              answer,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFF4FB6C2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////// CONTACT US TAB ////////////////////

class _ContactUsTab extends StatelessWidget {
  const _ContactUsTab();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ContactDropdownTile(
          icon: const Icon(Icons.headset_mic, color: Color(0xff3FA5B1)),
          title: t.contactCustomerService,
          content: t.contactCustomerServiceInfo,
        ),
        ContactDropdownTile(
          icon: const Icon(Icons.chat, color: Color(0xff3FA5B1)),
          title: 'WhatsApp',
          content: '+91 0123456789',
        ),
        ContactDropdownTile(
          icon: const Icon(Icons.language, color: Color(0xff3FA5B1)),
          title: t.contactWebsite,
          content: 'www.therayu.com',
        ),
        ContactDropdownTile(
          icon: const FaIcon(FontAwesomeIcons.instagram, color: Color(0xff3FA5B1)),
          title: 'Instagram',
          content: '@therayu_official',
        ),
      ],
    );
  }
}

//////////////////// CONTACT DROPDOWN TILE ////////////////////

class ContactDropdownTile extends StatelessWidget {
  final Widget icon;
  final String title;
  final String content;

  const ContactDropdownTile({
    super.key,
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
          childrenPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: icon,
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F3D3E),
            ),
          ),

          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                content,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
