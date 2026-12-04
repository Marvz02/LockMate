import 'package:flutter/foundation.dart';

import '../models/access_log_event.dart';
import '../services/mock_data.dart';

enum LogFilter { all, unlocked, doorAlerts, denied }

class LogsProvider extends ChangeNotifier {
  final List<AccessLogEvent> _events = List.of(MockData.accessLogs);
  LogFilter _filter = LogFilter.all;

  LogFilter get filter => _filter;

  List<AccessLogEvent> get filtered {
    switch (_filter) {
      case LogFilter.all:
        return _events;
      case LogFilter.unlocked:
        return _events.where((e) => e.type == LogEventType.unlocked).toList();
      case LogFilter.doorAlerts:
        return _events.where((e) => e.type == LogEventType.doorAlert).toList();
      case LogFilter.denied:
        return _events.where((e) => e.type == LogEventType.denied).toList();
    }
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
}
