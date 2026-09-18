import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/event_log.dart';

class EventRepository {
  static const _boxName = 'events';
  static const _prefsBoxName = 'prefs';

  Box<EventLog> get _box => Hive.box<EventLog>(_boxName);
  Box get _prefs => Hive.box(_prefsBoxName);

  Future<void> _log(String eventName, {String? osVersion}) async {
    await _box.add(EventLog(
      eventName: eventName,
      timestamp: DateTime.now(),
      osVersion: osVersion,
    ));
  }

  Future<void> logFirstOpen() async {
    if (_prefs.get('first_open_logged') == true) return;
    await _log('app_first_open', osVersion: Platform.operatingSystemVersion);
    await _prefs.put('first_open_logged', true);
  }

  Future<void> logFirstRecordSaved() async {
    if (_prefs.get('first_record_saved') == true) return;
    await _log('first_record_saved');
    await _prefs.put('first_record_saved', true);
  }

  Future<void> logRecordSaved() async {
    await _log('record_saved');
  }
}
