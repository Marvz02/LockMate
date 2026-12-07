import 'package:flutter/foundation.dart';

import '../models/access_log_event.dart';
import '../services/mock_data.dart';

enum LogFilter { all, rfid, pin, alerts }

class LogsProvider extends ChangeNotifier {
  final List<AccessLogEvent> _events = List.of(MockData.accessLogs);
  LogFilter _filter = LogFilter.all;
  String? _lockerFilter;
  String _searchQuery = '';

  LogFilter get filter => _filter;
  String? get lockerFilter => _lockerFilter;
  String get searchQuery => _searchQuery;

  List<AccessLogEvent> get filtered {
    final q = _searchQuery.trim().toLowerCase();
    return _events.where((e) {
      final matchesType = switch (_filter) {
        LogFilter.all => true,
        LogFilter.rfid => e.method == LogMethod.rfid,
        LogFilter.pin => e.method == LogMethod.pin,
        LogFilter.alerts => e.type != LogEventType.unlocked,
      };
      final matchesLocker =
          _lockerFilter == null || e.lockerId == _lockerFilter;
      final matchesQuery = q.isEmpty ||
          e.lockerId.toLowerCase().contains(q) ||
          e.title.toLowerCase().contains(q) ||
          e.detail.toLowerCase().contains(q) ||
          e.facultyName.toLowerCase().contains(q) ||
          e.timestamp.toLowerCase().contains(q);
      return matchesType && matchesLocker && matchesQuery;
    }).toList();
  }

  int get total => _events.length;

  List<String> get dayGroups {
    final seen = <String>[];
    for (final e in filtered) {
      if (!seen.contains(e.dayGroup)) seen.add(e.dayGroup);
    }
    return seen;
  }

  List<AccessLogEvent> forGroup(String group) =>
      filtered.where((e) => e.dayGroup == group).toList();

  void setFilter(LogFilter f) {
    _filter = f;
    notifyListeners();
  }

  void setLockerFilter(String? lockerId) {
    _lockerFilter = lockerId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void resetFilters() {
    _filter = LogFilter.all;
    _lockerFilter = null;
    _searchQuery = '';
    notifyListeners();
  }

  void addEvent(AccessLogEvent event) {
    _events.insert(0, event);
    notifyListeners();
  }
}
