import 'package:flutter/material.dart';
import 'package:medcin_app/core/i18n/app_dates.dart';
import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/core/i18n/locale_controller.dart';
// Nassreddin — empty state + add sheet.
import 'package:medcin_app/presentation/screens/children/vaccination_edit_sheet.dart';
import 'package:medcin_app/presentation/screens/children/vaccine_state_sheet.dart';
import 'package:medcin_app/presentation/widgets/empty_state.dart';
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/data/repositories/vaccination_repository.dart';
import 'package:medcin_app/domain/models/vaccination.dart';
import 'package:medcin_app/utils/formatters.dart';
import 'package:table_calendar/table_calendar.dart';

// Nassreddin — colours ported to the DrImane design tokens (app_tokens.dart);
// layout and logic unchanged.

class VaccinationsScreen extends StatefulWidget {
  final int childId;
  const VaccinationsScreen({super.key, required this.childId});

  @override
  State<VaccinationsScreen> createState() => _VaccinationsScreenState();
}

class _VaccinationsScreenState extends State<VaccinationsScreen> {
  List<Vaccination> _vaccinations = [];
  List<VaccineScheduleItem> _schedule = [];

  bool _loading = true;
  String? _error;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  bool _overdueExpanded = false;
  bool _doneExpanded = false;
  bool _doctorRecordsExpanded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await VaccinationRepository.childData(widget.childId);
      if (mounted) {
        setState(() {
          _vaccinations = data.vaccinations
              .where((v) => v.childId == widget.childId)
              .toList();
          _schedule = data.schedule;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  List<Vaccination> _eventsFor(DateTime day) {
    final d = _normalize(day);
    return _vaccinations.where((v) {
      final s = v.scheduledDateTime;
      final a = v.administeredDateTime;
      return (s != null && _normalize(s) == d) ||
          (a != null && _normalize(a) == d);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final buckets = groupVaccineSchedule(_schedule);
    final due = buckets.dueThisMonth;
    final overdue = buckets.overdue;
    final done = buckets.done;
    final isAr = LocaleController.instance.isArabic;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      // Nassreddin — owner: the add action must stay once entries exist (they
      // are added many times a year); the empty state keeps its own button.
      floatingActionButton: !_loading && (_schedule.isNotEmpty || _vaccinations.isNotEmpty)
          ? FloatingActionButton.extended(
              onPressed: () async {
                final saved = await showVaccinationSheet(context, childId: widget.childId);
                if (saved == true) _load();
              },
              backgroundColor: AppColors.amber,
              foregroundColor: AppColors.onAmber,
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
              icon: const Icon(Icons.add_rounded),
              label: Text(context.l10n.kidAddVaccine, style: const TextStyle(fontWeight: FontWeight.w800)),
            )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.sage))
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.sage,
              child: ListView(
                // Nassreddin — room for the add button over the last card.
                padding: const EdgeInsets.only(bottom: 90),
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(_error!,
                          style: const TextStyle(color: AppColors.danger)),
                    ),
                  Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                            color: AppColors.forest.withValues(alpha: 0.06),
                            blurRadius: 20,
                            offset: const Offset(0, 6)),
                      ],
                    ),
                    child: TableCalendar<Vaccination>(
                      firstDay: DateTime(DateTime.now().year - 1),
                      lastDay: DateTime(DateTime.now().year + 2),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (day) =>
                          _selectedDay != null && isSameDay(day, _selectedDay!),
                      onDaySelected: (selected, focused) {
                        setState(() {
                          _selectedDay = selected;
                          _focusedDay = focused;
                        });
                      },
                      onPageChanged: (focused) => _focusedDay = focused,
                      eventLoader: _eventsFor,
                      availableCalendarFormats: const {CalendarFormat.month: 'Mois'},
                      calendarFormat: CalendarFormat.month,
                      startingDayOfWeek: StartingDayOfWeek.monday,
                      // Nassreddin — palette colours for today/selected; the
                      // package default was a lavender disc.
                      calendarStyle: const CalendarStyle(
                        todayDecoration: BoxDecoration(color: AppColors.sage, shape: BoxShape.circle),
                        todayTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        selectedDecoration: BoxDecoration(color: AppColors.forest, shape: BoxShape.circle),
                        selectedTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                      // Nassreddin — Arabic month/day names without loading intl
                      // locale data; French keeps the package default.
                      headerStyle: HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                        titleTextFormatter: isAr
                            ? (date, _) => '${AppDates.month(date.month)} ${date.year}'
                            : null,
                      ),
                      daysOfWeekStyle: DaysOfWeekStyle(
                        dowTextFormatter: isAr
                            ? (date, _) => AppDates.weekday(date.weekday).replaceFirst('ال', '')
                            : null,
                      ),
                      calendarBuilders: CalendarBuilders(
                        markerBuilder: (context, day, events) {
                          if (events.isEmpty) return const SizedBox.shrink();
                          return Positioned(
                            bottom: 1,
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColors.sage,
                                shape: BoxShape.circle,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 2),
                    child: Text(context.l10n.kidRecommendedVaccines,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.sageText)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                    child: Text(context.l10n.kidTapVaccineState,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ),
                  // Nassreddin — empty state with the next step.
                  if (buckets.isEmpty)
                    EmptyState(
                      icon: Icons.vaccines_rounded,
                      title: context.l10n.kidNoVaccines,
                      body: context.l10n.kidNoVaccinesBody,
                      actionLabel: context.l10n.kidAddVaccine,
                      onAction: () async {
                        final saved = await showVaccinationSheet(context, childId: widget.childId);
                        if (saved == true) _load();
                      },
                    )
                  else ...[
                    _sectionHeader(
                      title: context.l10n.kidDueThisMonth,
                      count: due.length,
                      color: AppColors.amber,
                      icon: Icons.event_available_rounded,
                    ),
                    if (due.isEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
                        child: Text(
                          context.l10n.kidNothingDueThisMonth,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13),
                        ),
                      )
                    else
                      ...due.map((s) => _scheduleCard(
                            s,
                            displayLabel: context.l10n.kidScheduleDue,
                          )),
                    if (overdue.isNotEmpty) ...[
                      _sectionHeader(
                        title: context.l10n.kidScheduleOverdue,
                        count: overdue.length,
                        color: AppColors.danger,
                        icon: Icons.warning_amber_rounded,
                        expanded: _overdueExpanded,
                        onTap: () => setState(
                            () => _overdueExpanded = !_overdueExpanded),
                      ),
                      if (_overdueExpanded)
                        ...overdue.map((s) => _scheduleCard(
                              s,
                              displayLabel: context.l10n.kidScheduleOverdue,
                              forceOverdue: true,
                            )),
                    ],
                    if (done.isNotEmpty) ...[
                      _sectionHeader(
                        title: context.l10n.kidAlreadyGiven,
                        count: done.length,
                        color: AppColors.sage,
                        icon: Icons.check_circle_rounded,
                        expanded: _doneExpanded,
                        onTap: () =>
                            setState(() => _doneExpanded = !_doneExpanded),
                      ),
                      if (_doneExpanded)
                        ...done.map((s) => _scheduleCard(
                              s,
                              displayLabel: context.l10n.kidScheduleDone,
                            )),
                    ],
                  ],
                  if (_vaccinations.isNotEmpty) ...[
                    _sectionHeader(
                      title: context.l10n.kidDoctorRecord,
                      count: _vaccinations.length,
                      color: AppColors.sageText,
                      icon: Icons.description_rounded,
                      expanded: _doctorRecordsExpanded,
                      onTap: () => setState(() =>
                          _doctorRecordsExpanded = !_doctorRecordsExpanded),
                    ),
                    if (_doctorRecordsExpanded)
                      ..._vaccinations.map((v) => _vaccineCard(v)),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _sectionHeader({
    required String title,
    required int count,
    required Color color,
    required IconData icon,
    bool? expanded,
    VoidCallback? onTap,
  }) {
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.sageText,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (expanded != null) ...[
            const SizedBox(width: 6),
            Icon(
              expanded
                  ? Icons.expand_less_rounded
                  : Icons.expand_more_rounded,
              color: AppColors.textMuted,
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return row;
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, child: row),
    );
  }

  Widget _scheduleCard(
    VaccineScheduleItem s, {
    String? displayLabel,
    bool forceOverdue = false,
  }) {
    final isOverdue = forceOverdue || s.isOverdue;
    final color = s.isDone
        ? AppColors.sage
        : (isOverdue
            ? AppColors.danger
            : (s.isDue ? AppColors.amber : AppColors.textSecondary));
    final dueAt = s.dueDate;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: AppColors.forest.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () async {
            final saved = await showVaccineStateSheet(
              context,
              childId: widget.childId,
              item: s,
              vaccinations: _vaccinations,
            );
            if (saved == true) {
              await _load();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.l10n.kidVaccineStateSaved),
                  backgroundColor: AppColors.forest,
                ),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    s.isDone
                        ? Icons.check_circle_rounded
                        : Icons.vaccines_rounded,
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${s.vaccine} · ${s.dose}',
                          style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(
                        dueAt != null
                            ? context.l10n
                                .kidAgeDueOn(s.age, Formatters.date(dueAt))
                            : s.age,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(displayLabel ?? s.statusLabel,
                      style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right_rounded,
                    size: 18, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _vaccineCard(Vaccination v) {
    final date = v.isAdministered ? v.administeredDate : v.scheduledDate;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: AppColors.forest.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _statusColor(v).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(_statusIcon(v), color: _statusColor(v)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(v.vaccineName,
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 15)),
                const SizedBox(height: 2),
                Text('${v.statusLabel} · ${Formatters.date(date)}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _statusColor(v).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(v.statusLabel,
                style: TextStyle(
                    color: _statusColor(v), fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Color _statusColor(Vaccination v) {
    if (v.isAdministered) return AppColors.sage;
    if (v.isMissed) return AppColors.danger;
    return AppColors.amber;
  }

  IconData _statusIcon(Vaccination v) {
    if (v.isAdministered) return Icons.check_circle_rounded;
    if (v.isMissed) return Icons.cancel_rounded;
    return Icons.schedule_rounded;
  }
}