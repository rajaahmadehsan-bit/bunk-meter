import 'package:flutter/material.dart';
import '../services/holiday_service.dart';
import '../services/settings_service.dart';
import '../widgets/course_loader.dart';

/// Upcoming public holidays (days with no classes) from a public REST API.
/// The chosen country is saved in SharedPreferences.
class HolidaysScreen extends StatefulWidget {
  const HolidaysScreen({super.key});

  @override
  State<HolidaysScreen> createState() => _HolidaysScreenState();
}

class _HolidaysScreenState extends State<HolidaysScreen> {
  final _api = HolidayService();
  late Future<List<Country>> _countries;
  Future<List<Holiday>>? _holidays;
  String? _country = SettingsService.holidayCountry.value;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _countries = _api.countries();
    if (_country != null) _holidays = _api.upcoming(_country!);
  }

  void _reloadCountries() => setState(() => _countries = _api.countries());

  void _reloadHolidays() =>
      setState(() => _holidays = _api.upcoming(_country!));

  void _pickCountry(String code) {
    SettingsService.setHolidayCountry(code);
    setState(() {
      _country = code;
      _holidays = _api.upcoming(code);
    });
  }

  String _inDays(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = date.difference(today).inDays;
    if (d == 0) return 'Today';
    if (d == 1) return 'Tomorrow';
    return 'In $d days';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Holidays')),
      body: FutureBuilder<List<Country>>(
        future: _countries,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return MessageView(
              icon: Icons.wifi_off_rounded,
              title: 'Could not reach the holiday service',
              message: 'Check your internet connection and try again.',
              action: FilledButton.icon(
                onPressed: _reloadCountries,
                icon: const Icon(Icons.refresh),
                label: const Text('Try again'),
              ),
            );
          }
          final countries = snap.data!;
          final known = countries.any((c) => c.code == _country);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: DropdownButtonFormField<String>(
                  initialValue: known ? _country : null,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Country',
                    prefixIcon: Icon(Icons.public),
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final c in countries)
                      DropdownMenuItem(value: c.code, child: Text(c.name)),
                  ],
                  onChanged: (code) {
                    if (code != null) _pickCountry(code);
                  },
                ),
              ),
              Expanded(child: _holidayList()),
            ],
          );
        },
      ),
    );
  }

  Widget _holidayList() {
    if (_holidays == null) {
      return const MessageView(
        icon: Icons.flag_outlined,
        title: 'Choose your country',
        message: 'See upcoming public holidays when classes are usually off.',
      );
    }
    return FutureBuilder<List<Holiday>>(
      future: _holidays,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.error is NoHolidayDataException) {
          return const MessageView(
            icon: Icons.event_busy,
            title: 'No holiday data',
            message: 'The holiday service has no data for this country yet.',
          );
        }
        if (snap.hasError) {
          return MessageView(
            icon: Icons.wifi_off_rounded,
            title: 'Could not load holidays',
            message: 'Check your internet connection and try again.',
            action: FilledButton.icon(
              onPressed: _reloadHolidays,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          );
        }
        final list = snap.data!;
        if (list.isEmpty) {
          return const MessageView(
            icon: Icons.event_available,
            title: 'No upcoming holidays',
            message: 'There are no public holidays in the next 12 months.',
          );
        }
        final scheme = Theme.of(context).colorScheme;
        return RefreshIndicator(
          onRefresh: () async {
            _reloadHolidays();
            await _holidays;
          },
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final h = list[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    foregroundColor: scheme.onPrimaryContainer,
                    child: Text('${h.date.day}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  title: Text(h.localName),
                  subtitle: Text(
                      '${h.name == h.localName ? '' : '${h.name}\n'}'
                      '${_days[h.date.weekday - 1]}, ${h.date.day} '
                      '${_months[h.date.month - 1]} ${h.date.year}'),
                  isThreeLine: h.name != h.localName,
                  trailing: Text(_inDays(h.date),
                      style: TextStyle(
                          color: scheme.primary, fontWeight: FontWeight.bold)),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
