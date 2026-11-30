import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ubb/models/class_schedule.dart';
import 'package:ubb/services/schedule_service.dart';
import 'package:ubb/themes/colors_theme.dart';

class ScheduleScreen extends StatefulWidget {
  final Future<List<ClassSchedule>>? scheduleFuture;
  final ScheduleService? scheduleService;

  const ScheduleScreen({
    super.key,
    this.scheduleFuture,
    this.scheduleService,
  });

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final List<String> days = const ['Lun', 'Mar', 'Mié', 'Jue', 'Vie'];
  String selectedDay = 'Lun';
  late Future<List<ClassSchedule>> _schedule;

  @override
  void initState() {
    super.initState();
    _schedule = widget.scheduleFuture ??
        (widget.scheduleService ?? ScheduleService()).fetchForCurrentUser();
  }

  void _reload() {
    setState(() => _schedule =
        (widget.scheduleService ?? ScheduleService()).fetchForCurrentUser());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        title: const Text('Mi horario'),
        actions: [
          IconButton(
            tooltip: 'Actualizar horario',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<ClassSchedule>>(
        future: _schedule,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('No se pudo cargar tu horario: ${snapshot.error}'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final classes = snapshot.data!;
          if (classes.isEmpty) {
            return const Center(child: Text('Aún no tienes horario asignado'));
          }
          final dayClasses =
              classes.where((item) => item.day == selectedDay).toList();
          return Column(
            children: [
              _DaySelector(
                days: days,
                selectedDay: selectedDay,
                onSelected: (day) => setState(() => selectedDay = day),
              ),
              Expanded(
                child: dayClasses.isEmpty
                    ? const Center(child: Text('No tienes clases este día'))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: dayClasses.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, index) =>
                            _ClassCard(classItem: dayClasses[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DaySelector extends StatelessWidget {
  final List<String> days;
  final String selectedDay;
  final ValueChanged<String> onSelected;

  const _DaySelector({
    required this.days,
    required this.selectedDay,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      child: Row(
        children: days.map((day) {
          final selected = day == selectedDay;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => onSelected(day),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: selected ? AppColors.primary : Colors.white70,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  final ClassSchedule classItem;

  const _ClassCard({required this.classItem});

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }

  void _showClassAndProfessorDetails(
      BuildContext context, ClassSchedule classItem) {
    final hasProfessor =
        classItem.professor != null && classItem.professor!.isNotEmpty;
    final hasOffice = classItem.professorOffice != null &&
        classItem.professorOffice!.isNotEmpty;
    final hasEmail = classItem.professorEmail != null &&
        classItem.professorEmail!.isNotEmpty;
    final hasHours = classItem.professorHours != null &&
        classItem.professorHours!.isNotEmpty;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.only(
          top: 14,
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).padding.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: classItem.color.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: classItem.color.withValues(alpha: 0.6)),
                  ),
                  child: Text(
                    classItem.code,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        classItem.subject,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_formatTime(classItem.start)} - ${_formatTime(classItem.end)} · ${classItem.day}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.room, color: AppColors.primary, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sala de clases: ${classItem.room}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          classItem.building,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(modalContext).pop();
                      context.push(
                        classItem.mapRoute,
                        extra: {
                          'room': classItem.room,
                          'code': classItem.code,
                          'building': classItem.building,
                        },
                      );
                    },
                    icon: const Icon(Icons.map_outlined, size: 16),
                    label: const Text('Ver mapa'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Información del Profesor',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            if (hasProfessor) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor:
                              AppColors.primary.withValues(alpha: 0.1),
                          child: const Icon(Icons.person,
                              color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            classItem.professor!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    if (hasOffice) ...[
                      Row(
                        children: [
                          const Icon(Icons.meeting_room_outlined,
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                    color: Colors.black87, fontSize: 13),
                                children: [
                                  const TextSpan(
                                    text: 'Oficina / Sala: ',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                  TextSpan(
                                    text: classItem.professorOffice!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (hasHours) ...[
                      Row(
                        children: [
                          Icon(Icons.schedule,
                              size: 18, color: Colors.grey.shade700),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Horario de atención: ${classItem.professorHours!}',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (hasEmail) ...[
                      Row(
                        children: [
                          Icon(Icons.email_outlined,
                              size: 18, color: Colors.grey.shade700),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              classItem.professorEmail!,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.grey),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'No hay información de profesor asignada para esta clase.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showClassAndProfessorDetails(context, classItem),
        child: Container(
          decoration: BoxDecoration(
            color: classItem.color,
            borderRadius: BorderRadius.circular(12),
            border: Border(
              left: BorderSide(
                color: classItem.color.withValues(alpha: 0.8),
                width: 5,
              ),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(14, 13, 10, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 62,
                child: Text(
                  '${_formatTime(classItem.start)}\n${_formatTime(classItem.end)}',
                  style:
                      const TextStyle(fontWeight: FontWeight.w700, height: 1.5),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            classItem.subject,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.info_outline,
                                  size: 13, color: Colors.black54),
                              SizedBox(width: 3),
                              Text(
                                'Ver docente',
                                style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.black54,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      classItem.code,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.room_outlined, size: 17),
                        const SizedBox(width: 4),
                        Expanded(
                          child:
                              Text('${classItem.room} · ${classItem.building}'),
                        ),
                      ],
                    ),
                    if (classItem.professor != null &&
                        classItem.professor!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.person_outline, size: 17),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              classItem.professor!,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if ((classItem.professorOffice != null &&
                              classItem.professorOffice!.isNotEmpty) ||
                          (classItem.professorEmail != null &&
                              classItem.professorEmail!.isNotEmpty))
                        Padding(
                          padding: const EdgeInsets.only(left: 21, top: 2),
                          child: Text(
                            [
                              if (classItem.professorOffice != null &&
                                  classItem.professorOffice!.isNotEmpty)
                                classItem.professorOffice!,
                              if (classItem.professorEmail != null &&
                                  classItem.professorEmail!.isNotEmpty)
                                classItem.professorEmail!,
                            ].join(' · '),
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Ver sala en el mapa',
                onPressed: () => context.push(
                  classItem.mapRoute,
                  extra: {
                    'room': classItem.room,
                    'code': classItem.code,
                    'building': classItem.building,
                  },
                ),
                icon: const Icon(Icons.map_outlined, color: AppColors.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
