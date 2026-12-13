import 'dart:convert';
import 'package:http/http.dart' as http;

class Holiday {
  final DateTime date;
  final String localName;
  final String name;

  const Holiday({
    required this.date,
    required this.localName,
    required this.name,
  });

  factory Holiday.fromMap(Map<String, dynamic> map) => Holiday(
        date: DateTime.parse(map['date'] as String),
        localName: (map['localName'] ?? '') as String,
        name: (map['name'] ?? '') as String,
      );
}

class Country {
  final String code;
  final String name;

  const Country(this.code, this.name);
}

/// Thrown when the API has no holiday data for a country.
class NoHolidayDataException implements Exception {}

/// Public holidays from the free Nager.Date REST API (no key needed).
class HolidayService {
  static const _base = 'https://date.nager.at/api/v3';
  static const _timeout = Duration(seconds: 12);

  Future<List<Country>> countries() async {
    final res =
        await http.get(Uri.parse('$_base/AvailableCountries')).timeout(_timeout);
    if (res.statusCode != 200) {
      throw Exception('Server returned ${res.statusCode}');
    }
    final list = jsonDecode(res.body) as List;
    return list
        .map((c) => Country(c['countryCode'] as String, c['name'] as String))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<List<Holiday>> _year(int year, String country) async {
    final res = await http
        .get(Uri.parse('$_base/PublicHolidays/$year/$country'))
        .timeout(_timeout);
    // The API answers 204 / 404 when it has no data for the country.
    if (res.statusCode == 204 || res.statusCode == 404 || res.body.isEmpty) {
      throw NoHolidayDataException();
    }
    if (res.statusCode != 200) {
      throw Exception('Server returned ${res.statusCode}');
    }
    final list = jsonDecode(res.body) as List;
    return list
        .map((m) => Holiday.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  /// Holidays from today through the next 12 months.
  Future<List<Holiday>> upcoming(String country) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year + 1, now.month, now.day);
    final results = await Future.wait([
      _year(now.year, country),
      _year(now.year + 1, country),
    ]);
    final seen = <String>{};
    return results
        .expand((l) => l)
        .where((h) => !h.date.isBefore(today) && h.date.isBefore(end))
        .where((h) => seen.add('${h.date}-${h.name}')) // drop duplicates
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }
}
