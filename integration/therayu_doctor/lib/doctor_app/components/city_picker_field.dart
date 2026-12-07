import 'dart:async';
import 'package:flutter/material.dart';
import 'package:therayu_doctor/doctor_app/models/city_model.dart';
import 'package:therayu_doctor/services/city_service.dart';

/// A read-only field that opens a searchable, DB-backed city picker
/// (`/api/cities`). On selection it writes the city name into [controller]
/// and reports the full [CityModel] via [onSelected].
class CityPickerField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool isRequired;
  final ValueChanged<CityModel>? onSelected;

  const CityPickerField({
    super.key,
    required this.controller,
    this.label = 'City',
    this.isRequired = true,
    this.onSelected,
  });

  OutlineInputBorder _border() => OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFFACACAC)),
      );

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
      onSelected?.call(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: () => _open(context),
      validator: isRequired
          ? (v) => (v == null || v.trim().isEmpty) ? 'Please select a city' : null
          : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'Tap to search',
        suffixIcon: const Icon(Icons.arrow_drop_down),
        border: _border(),
        enabledBorder: _border(),
        focusedBorder: _border(),
        errorBorder: _border(),
        disabledBorder: _border(),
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
  final _service = CityService();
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
    final cities = await _service.getCities(q);
    if (mounted) setState(() { _results = cities; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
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
                  hintText: 'Search city, district or state',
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
                  ? const Center(child: CircularProgressIndicator())
                  : _results.isEmpty
                      ? const Center(
                          child: Text('No cities found',
                              style: TextStyle(color: Colors.grey)))
                      : ListView.separated(
                          itemCount: _results.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1),
                          itemBuilder: (_, i) {
                            final c = _results[i];
                            return ListTile(
                              leading: const Icon(Icons.location_city_outlined,
                                  color: Color(0xFF3FA5B1)),
                              title: Text(c.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              subtitle: (c.district != null || c.state != null)
                                  ? Text(
                                      [c.district, c.state]
                                          .where((s) => s != null && s.isNotEmpty)
                                          .join(', '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis)
                                  : null,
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
