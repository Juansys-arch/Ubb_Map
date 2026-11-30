import 'package:ubb/models/campus_event.dart';
import 'package:ubb/models/campus_service.dart';
import 'package:ubb/models/professor.dart';
import 'package:ubb/services/api_service.dart';

class CampusInfoData {
  final List<CampusEvent> events;
  final List<CampusService> services;
  final List<Professor> professors;

  const CampusInfoData({
    required this.events,
    required this.services,
    this.professors = const [],
  });
}

class CampusInfoService {
  CampusInfoService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Future<CampusInfoData> fetch() async {
    List<CampusEvent> eventsList = [];
    try {
      final events = await _apiService.getEvents('ccp');
      eventsList = events
          .map((event) => CampusEvent.fromMap(
                event['id']?.toString() ?? '',
                event,
              ))
          .toList();
    } catch (_) {}

    List<CampusService> servicesList = [];
    try {
      final services = await _apiService.getServices('ccp');
      servicesList = services
          .map((service) => CampusService.fromMap(
                service['id']?.toString() ?? '',
                service,
              ))
          .toList();
    } catch (_) {}

    List<Professor> professorsList = [];
    try {
      final profs = await _apiService.getProfessors('ccp');
      professorsList = profs
          .map((p) => Professor.fromMap(p))
          .toList();
    } catch (_) {}

    if (professorsList.isEmpty) {
      professorsList = const [
        Professor(
          id: 'prof-alicia-segura-face',
          title: 'Alicia Segura',
          description:
              'Académica de la Facultad de Ciencias Empresariales (FACE). Atención de estudiantes y consultas de asignatura.',
          category: 'profesores',
          locationName:
              '2° Piso, Edificio Facultad de Ciencias Empresariales (FACE)',
          faculty: 'Facultad de Ciencias Empresariales',
          department:
              'Ciencias de la Computación y de la Información / FACE',
          officeRoom: 'Oficina FACE-204',
          email: 'asegura@ubiobio.cl',
          officeHours: 'Martes y Jueves 15:00 - 17:00',
        ),
        Professor(
          id: 'prof-diego-salazar-face',
          title: 'Diego Salazar Jara',
          description:
              'Académico de la Facultad de Ciencias Empresariales (FACE). Tutorías de proyectos de desarrollo y sistemas.',
          category: 'profesores',
          locationName:
              '2° Piso, Edificio Facultad de Ciencias Empresariales (FACE)',
          faculty: 'Facultad de Ciencias Empresariales',
          department: 'Sistemas de Información',
          officeRoom: 'Oficina FACE-208',
          email: 'dsalazar@ubiobio.cl',
          officeHours: 'Miércoles 14:30 - 16:30',
        ),
        Professor(
          id: 'prof-andrea-castillo-face',
          title: 'Andrea Castillo Vera',
          description:
              'Docente del área de Gestión Empresarial y Administración. Orientación académica y revisión de evaluaciones.',
          category: 'profesores',
          locationName:
              '1° Piso, Edificio Facultad de Ciencias Empresariales (FACE)',
          faculty: 'Facultad de Ciencias Empresariales',
          department: 'Gestión Empresarial',
          officeRoom: 'Oficina FACE-105',
          email: 'acastillo@ubiobio.cl',
          officeHours: 'Lunes y Jueves 10:00 - 12:00',
        ),
      ];
    }

    return CampusInfoData(
      events: eventsList,
      services: servicesList,
      professors: professorsList,
    );
  }
}
