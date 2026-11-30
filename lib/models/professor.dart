class Professor {
  final String id;
  final String title;
  final String description;
  final String category;
  final String locationName;
  final List<double> center;
  final String faculty;
  final String department;
  final String officeRoom;
  final String email;
  final String officeHours;

  const Professor({
    required this.id,
    required this.title,
    this.description = '',
    this.category = 'profesores',
    this.locationName = '',
    this.center = const [],
    this.faculty = '',
    this.department = '',
    this.officeRoom = '',
    this.email = '',
    this.officeHours = '',
  });

  factory Professor.fromMap(Map<String, dynamic> map) {
    List<double> parseCenter(dynamic c) {
      if (c is List) {
        return c.map((e) => (e as num).toDouble()).toList();
      }
      return const [];
    }

    return Professor(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? map['nombre']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      category: map['category']?.toString() ?? 'profesores',
      locationName: map['locationName']?.toString() ?? '',
      center: parseCenter(map['center']),
      faculty: map['faculty']?.toString() ?? map['facultad']?.toString() ?? '',
      department: map['department']?.toString() ?? map['departamento']?.toString() ?? '',
      officeRoom: map['officeRoom']?.toString() ?? map['oficina']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      officeHours: map['officeHours']?.toString() ?? map['horarioAtencion']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'locationName': locationName,
      'center': center,
      'faculty': faculty,
      'department': department,
      'officeRoom': officeRoom,
      'email': email,
      'officeHours': officeHours,
    };
  }
}
