import 'dart:async';
import 'package:flutter/material.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/models/city_model.dart';
import 'package:therayu_user/services/api_service.dart';
import 'package:therayu_user/utils/colors.dart';

/// A read-only field that opens a searchable, DB-backed city picker
/// (`/api/user/cities`). On selection it writes the city name into [controller]
/// and reports the full [CityModel] via [onSelected].
class CityPickerField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final ValueChanged<CityModel> onSelected;

  const CityPickerField({
    super.key,
    required this.controller,
    required this.onSelected,
    this.label = 'City',
  });

  Future<void> _open(BuildContext context) async {
    final selected = await showModalBottomSheet<CityModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _CitySearchSheet(),
    );
    if (selected != null) {
      controller.text = selected.name;
      onSelected(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: () => _open(context),
      style: const TextStyle(
        fontFamily: 'PoppinsRegular',
        fontSize: 14,
        color: Color(primaryColor),
      ),
      decoration: InputDecoration(
        hintText: AppLocalizations.of(context).cityPickerHint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
        prefixIcon: Icon(Icons.location_city_outlined,
            size: 18, color: Colors.grey.shade400),
        suffixIcon: const Icon(Icons.arrow_drop_down),
        filled: true,
        fillColor: const Color(0xFFF5F5F5),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(secondaryColor), width: 1.5),
        ),
      ),
    );
  }
}

class _CitySearchSheet extends StatefulWidget {
  const _CitySearchSheet();

  @override
  State<_CitySearchSheet> createState() => _CitySearchSheetState();
}

class _CitySearchSheetState extends State<_CitySearchSheet> {
  final _api = ApiService();
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  List<CityModel> _results = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _query('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _query(value));
  }

  Future<void> _query(String q) async {
    setState(() => _loading = true);
    try {
      final cities = await _api.getCities(q);
      if (mounted) setState(() { _results = cities; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _results = []; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                autofocus: true,
                onChanged: _onChanged,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).citySearchHint,
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: const Color(0xFFF5F5F5),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: Color(secondaryColor)))
                  : _results.isEmpty
                      ? Center(
                          child: Text(AppLocalizations.of(context).noCitiesFound,
                              style: const TextStyle(color: Colors.grey)))
                      : ListView.separated(
                          itemCount: _results.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1),
                          itemBuilder: (_, i) {
                            final c = _results[i];
                            final sub = [c.district, c.state]
                                .where((s) => s != null && s.isNotEmpty)
                                .join(', ');
                            return ListTile(
                              leading: const Icon(Icons.location_city_outlined,
                                  color: Color(secondaryColor)),
                              title: Text(c.name),
                              subtitle: sub.isEmpty ? null : Text(sub),
                              onTap: () => Navigator.pop(context, c),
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
