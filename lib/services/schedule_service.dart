import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ubb/models/class_schedule.dart';
import 'package:ubb/services/api_service.dart';

class ScheduleService {
  ScheduleService({
    ApiService? apiService,
    String? userId,
    FlutterSecureStorage? storage,
  })  : _apiService = apiService ?? ApiService(),
        _userId = userId,
        _storage = storage ?? const FlutterSecureStorage();

  final ApiService _apiService;
  final String? _userId;
  final FlutterSecureStorage _storage;

  Future<List<ClassSchedule>> fetchForCurrentUser() async {
    final storedUserId = await _storage.read(key: 'userId');
    final storedEmail = await _storage.read(key: 'userEmail');

    User? firebaseUser;
    try {
      firebaseUser = FirebaseAuth.instance.currentUser;
    } catch (_) {}

    final userId = _userId ?? storedUserId ?? firebaseUser?.uid;
    final email = storedEmail ?? firebaseUser?.email;

    if ((userId == null || userId.isEmpty) &&
        (email == null || email.isEmpty)) {
      throw StateError(
          'La sesión no está disponible. Inicia sesión nuevamente.');
    }

    dynamic schedule;
    if (userId != null && userId.isNotEmpty) {
      try {
        schedule = await _apiService.get('/schedules/$userId');
      } catch (_) {
        schedule = null;
      }
    }

    var entries = _entries(schedule);
    // Si no encontró clases con el UID, intentar buscar por email (ej: Juan)
    if (entries.isEmpty && email != null && email.isNotEmpty) {
      try {
        final emailSchedule = await _apiService.get('/schedules/$email');
        final emailEntries = _entries(emailSchedule);
        if (emailEntries.isNotEmpty) {
          entries = emailEntries;
        }
      } catch (_) {}
    }

    return entries
        .map(_parseSchedule)
        .whereType<ClassSchedule>()
        .toList();
  }

  List<Map<String, dynamic>> _entries(Object? value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((entry) => Map<String, dynamic>.from(entry))
          .toList();
    }
    if (value is Map) {
      return value.values
          .whereType<Map>()
          .map((entry) => Map<String, dynamic>.from(entry))
          .toList();
    }
    return [];
  }

  ClassSchedule? _parseSchedule(Map<String, dynamic> data) {
    final start = _parseTime(
      data['start'] ?? data['inicio'],
      hour: data['startHour'],
      minute: data['startMinute'],
    );
    final end = _parseTime(
      data['end'] ?? data['fin'],
      hour: data['endHour'],
      minute: data['endMinute'],
    );
    if (start == null || end == null) {
      return null;
    }

    final campus = _text(data['campus'] ?? data['sede']);
    final subject = _text(data['subject'] ?? data['asignatura'] ?? data['ramo']);
    final code = _text(data['code'] ?? data['codigo']);

    var professor = _text(data['professor'] ?? data['profesor'] ?? data['docente'] ?? data['title'] ?? data['nombreProfesor']);
    var professorEmail = _text(data['professorEmail'] ?? data['emailProfesor'] ?? data['correoDocente'] ?? data['email']);
    var professorOffice = _text(data['professorOffice'] ?? data['officeRoom'] ?? data['oficinaProfesor'] ?? data['oficina'] ?? data['salaProfesor']);
    var professorHours = _text(data['professorHours'] ?? data['officeHours'] ?? data['horarioAtencion'] ?? data['horario_atencion']);

    // Si aún no tiene profesor asignado, resolver automáticamente por asignatura o código
    if (professor.isEmpty) {
      final s = subject.toLowerCase().trim();
      final c = code.toLowerCase().trim();
      if (s == 'ge' || s.contains('gestion') || s.contains('gestión') || c.contains('ad') || c.contains('s202')) {
        professor = 'Andrea Castillo Vera';
        professorOffice = professorOffice.isNotEmpty ? professorOffice : 'Oficina FACE-105';
        professorEmail = professorEmail.isNotEmpty ? professorEmail : 'acastillo@ubiobio.cl';
        professorHours = professorHours.isNotEmpty ? professorHours : 'Lunes y Jueves 10:00 - 12:00';
      } else if (s.contains('ing') || s.contains('computac') || s.contains('software') || c.contains('fg') || c.contains('s101')) {
        professor = 'Alicia Segura';
        professorOffice = professorOffice.isNotEmpty ? professorOffice : 'Oficina FACE-204';
        professorEmail = professorEmail.isNotEmpty ? professorEmail : 'asegura@ubiobio.cl';
        professorHours = professorHours.isNotEmpty ? professorHours : 'Martes y Jueves 15:00 - 17:00';
      } else if (s == 'ir' || s.contains('requerim') || s.contains('redes') || s.contains('sistemas') || c.contains('ac') || c.contains('a103')) {
        professor = 'Diego Salazar Jara';
        professorOffice = professorOffice.isNotEmpty ? professorOffice : 'Oficina FACE-208';
        professorEmail = professorEmail.isNotEmpty ? professorEmail : 'dsalazar@ubiobio.cl';
        professorHours = professorHours.isNotEmpty ? professorHours : 'Miércoles 14:30 - 16:30';
      }
    }

    return ClassSchedule(
      day: _dayName(data['day'] ?? data['dia']),
      subject: subject,
      code: code,
      room: _text(data['room'] ?? data['sala']),
      building: _text(data['building'] ?? data['edificio']),
      campus: campus,
      start: start,
      end: end,
      color: _color(data['color']),
      mapRoute: _text(data['mapRoute']).isEmpty
          ? _mapRoute(campus)
          : _text(data['mapRoute']),
      professor: professor.isNotEmpty ? professor : null,
      professorEmail: professorEmail.isNotEmpty ? professorEmail : null,
      professorOffice: professorOffice.isNotEmpty ? professorOffice : null,
      professorHours: professorHours.isNotEmpty ? professorHours : null,
    );
  }

  String _text(Object? value) => value?.toString() ?? '';

  String _dayName(Object? value) {
    final day = _text(value).toLowerCase();
    const names = {
      '1': 'Lun',
      '2': 'Mar',
      '3': 'Mié',
      '4': 'Jue',
      '5': 'Vie',
      'lunes': 'Lun',
      'martes': 'Mar',
      'miércoles': 'Mié',
      'miercoles': 'Mié',
      'jueves': 'Jue',
      'viernes': 'Vie',
    };
    return names[day] ?? _text(value);
  }

  TimeOfDay? _parseTime(Object? value, {Object? hour, Object? minute}) {
    if (hour is num && minute is num) {
      final parsedHour = hour.toInt();
      final parsedMinute = minute.toInt();
      if (parsedHour <= 23 && parsedMinute <= 59) {
        return TimeOfDay(hour: parsedHour, minute: parsedMinute);
      }
      return null;
    }
    if (value is num) {
      return TimeOfDay(hour: value.toInt() ~/ 60, minute: value.toInt() % 60);
    }
    final text = _text(value).trim();
    final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(text);
    if (match == null) {
      return null;
    }
    final parsedHour = int.parse(match.group(1)!);
    final parsedMinute = int.parse(match.group(2)!);
    if (parsedHour > 23 || parsedMinute > 59) {
      return null;
    }
    return TimeOfDay(hour: parsedHour, minute: parsedMinute);
  }

  Color _color(Object? value) {
    if (value is num) {
      return Color(value.toInt());
    }
    final parsed = int.tryParse(_text(value).replaceFirst('#', ''), radix: 16);
    return parsed == null
        ? const Color(0xFFE3F2FD)
        : Color(0xFF000000 | parsed);
  }

  String _mapRoute(String campus) {
    final normalized = campus.toLowerCase();
    if (normalized.contains('fernando') || normalized.contains('may')) {
      return '/map_screen_fm';
    }
    if (normalized.contains('castilla')) {
      return '/map_screen_lc';
    }
    return '/map_screen';
  }
}
