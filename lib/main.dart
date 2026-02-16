import 'dart:async';

import 'package:flutter/material.dart';

void main() {
  runApp(const TaskManagerApp());
}

enum AppLanguage { portuguese, italian }
enum TaskPriority { high, medium, low }

class TaskItem {
  TaskItem({
    required this.id,
    required this.title,
    required this.priority,
    this.done = false,
    this.dueAt,
    this.alarmEnabled = false,
  });

  final int id;
  final String title;
  final TaskPriority priority;
  bool done;
  final DateTime? dueAt;
  final bool alarmEnabled;
}

class TaskManagerApp extends StatefulWidget {
  const TaskManagerApp({super.key});

  @override
  State<TaskManagerApp> createState() => _TaskManagerAppState();
}

class _TaskManagerAppState extends State<TaskManagerApp> {
  static const int _maxTasks = 30;

  static const Color _cBlueDeep = Color(0xFF071739);
  static const Color _cBlue = Color(0xFF1D3D66);
  static const Color _cBlueSoft = Color(0xFF4B6382);
  static const Color _cWhiteGlow = Color(0xFFEAF2FF);
  static const Color _cGold = Color(0xFFE3C39D);
  static const Color _cGoldDeep = Color(0xFFA68868);
  static const Color _cSelectGlow = Color(0xFF47FF9A);

  final TextEditingController _taskController = TextEditingController();
  final List<TaskItem> _tasks = <TaskItem>[];
  final Map<int, Timer> _alarmTimers = <int, Timer>{};

  AppLanguage _language = AppLanguage.portuguese;
  int _nextTaskId = 1;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _selectedAlarm = false;
  TaskPriority _selectedPriority = TaskPriority.medium;

  Map<String, String> get _text {
    switch (_language) {
      case AppLanguage.portuguese:
        return const <String, String>{
          'appTitle': 'Gerenciador de Tarefas',
          'pt': 'Português',
          'it': 'Italiano',
          'taskHint': 'Digite uma nova tarefa',
          'add': 'ADD',
          'limit': 'Você atingiu o limite de 30 tarefas.',
          'emptyTask': 'Digite um texto para a tarefa.',
          'count': 'Tarefas',
          'emptyList': 'Nenhuma tarefa cadastrada.',
          'done': 'Concluídas',
          'pending': 'Pendentes',
          'date': 'Data',
          'time': 'Hora',
          'alarm': 'Alarme',
          'withoutDate': 'Sem data',
          'withoutTime': 'Sem hora',
          'clear': 'Limpar',
          'alarmHint': 'Lembrete no horário',
          'needDateTime': 'Para usar alarme, selecione data e hora.',
          'alarmMessage': 'Lembrete da tarefa',
          'tapDate': 'Escolha o dia',
          'tapTime': 'Escolha a hora',
          'noDate': 'Sem data',
          'noTime': 'Sem hora',
          'priority': 'Prioridade',
          'high': 'Alta',
          'medium': 'Média',
          'low': 'Baixa',
          'top3': '3 Principais',
          'others': 'Outras tarefas',
          'autoAlarm': 'Prioridade alta ativa alarme automático.',
        };
      case AppLanguage.italian:
        return const <String, String>{
          'appTitle': 'Gestore Attivita',
          'pt': 'Portoghese',
          'it': 'Italiano',
          'taskHint': 'Inserisci una nuova attivita',
          'add': 'ADD',
          'limit': 'Hai raggiunto il limite di 30 attivita.',
          'emptyTask': 'Inserisci un testo per l attivita.',
          'count': 'Attivita',
          'emptyList': 'Nessuna attivita registrata.',
          'done': 'Completate',
          'pending': 'In sospeso',
          'date': 'Data',
          'time': 'Ora',
          'alarm': 'Allarme',
          'withoutDate': 'Senza data',
          'withoutTime': 'Senza ora',
          'clear': 'Pulisci',
          'alarmHint': 'Promemoria all orario',
          'needDateTime': 'Per usare l allarme, seleziona data e ora.',
          'alarmMessage': 'Promemoria attivita',
          'tapDate': 'Scegli il giorno',
          'tapTime': 'Scegli l ora',
          'noDate': 'Senza data',
          'noTime': 'Senza ora',
          'priority': 'Priorita',
          'high': 'Alta',
          'medium': 'Media',
          'low': 'Bassa',
          'top3': 'Top 3',
          'others': 'Altre attivita',
          'autoAlarm': 'Alta priorita attiva allarme automatico.',
        };
    }
  }

  List<DateTime> get _dateChoices {
    final DateTime now = DateTime.now();
    return List<DateTime>.generate(14, (int index) {
      final DateTime d = now.add(Duration(days: index));
      return DateTime(d.year, d.month, d.day);
    });
  }

  List<TimeOfDay> get _timeChoices {
    return List<TimeOfDay>.generate(
      24,
      (int index) => TimeOfDay(hour: index, minute: 0),
    );
  }

  bool _sameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _sameTime(TimeOfDay? a, TimeOfDay? b) {
    if (a == null || b == null) return false;
    return a.hour == b.hour && a.minute == b.minute;
  }

  String _weekdayShort(DateTime date) {
    const List<String> pt = <String>['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SAB', 'DOM'];
    const List<String> it = <String>['LUN', 'MAR', 'MER', 'GIO', 'VEN', 'SAB', 'DOM'];
    final int index = date.weekday - 1;
    return _language == AppLanguage.portuguese ? pt[index] : it[index];
  }

  DateTime? _buildDueDateTime() {
    if (_selectedDate == null || _selectedTime == null) return null;

    return DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return _text['withoutDate']!;
    final String d = date.day.toString().padLeft(2, '0');
    final String m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  String _formatTime(DateTime? date) {
    if (date == null) return _text['withoutTime']!;
    final String h = date.hour.toString().padLeft(2, '0');
    final String m = date.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _priorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return _text['high']!;
      case TaskPriority.medium:
        return _text['medium']!;
      case TaskPriority.low:
        return _text['low']!;
    }
  }

  int _priorityWeight(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return 3;
      case TaskPriority.medium:
        return 2;
      case TaskPriority.low:
        return 1;
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _cBlueDeep,
        content: Text(message, style: const TextStyle(color: _cWhiteGlow)),
      ),
    );
  }

  void _scheduleAlarm(TaskItem task) {
    if (!task.alarmEnabled || task.dueAt == null) return;
    final Duration delay = task.dueAt!.difference(DateTime.now());
    if (delay.isNegative) return;

    _alarmTimers[task.id]?.cancel();
    _alarmTimers[task.id] = Timer(delay, () {
      if (!mounted) return;
      _showMessage('${_text['alarmMessage']}: ${task.title}');
    });
  }

  void _resetComposer() {
    _taskController.clear();
    _selectedDate = null;
    _selectedTime = null;
    _selectedAlarm = false;
    _selectedPriority = TaskPriority.medium;
  }

  void _addTask() {
    final String title = _taskController.text.trim();
    final DateTime? dueAt = _buildDueDateTime();

    if (title.isEmpty) {
      _showMessage(_text['emptyTask']!);
      return;
    }
    if (_selectedAlarm && dueAt == null) {
      _showMessage(_text['needDateTime']!);
      return;
    }
    if (_tasks.length >= _maxTasks) {
      _showMessage(_text['limit']!);
      return;
    }

    final bool alarmEnabled =
        _selectedAlarm || (_selectedPriority == TaskPriority.high && dueAt != null);

    setState(() {
      final TaskItem task = TaskItem(
        id: _nextTaskId++,
        title: title,
        priority: _selectedPriority,
        dueAt: dueAt,
        alarmEnabled: alarmEnabled,
      );
      _tasks.add(task);
      _scheduleAlarm(task);
      _resetComposer();
    });
  }

  void _toggleTask(int taskId, bool? value) {
    final int index = _tasks.indexWhere((TaskItem t) => t.id == taskId);
    if (index < 0) return;
    setState(() {
      _tasks[index].done = value ?? false;
    });
  }

  void _removeTask(int taskId) {
    final int index = _tasks.indexWhere((TaskItem t) => t.id == taskId);
    if (index < 0) return;
    setState(() {
      final TaskItem removed = _tasks.removeAt(index);
      _alarmTimers[removed.id]?.cancel();
      _alarmTimers.remove(removed.id);
    });
  }

  BoxDecoration _neoGlass({required bool selected, bool round = true}) {
    return BoxDecoration(
      borderRadius: round ? BorderRadius.circular(999) : BorderRadius.circular(20),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          _cWhiteGlow.withValues(alpha: 0.13),
          _cBlueSoft.withValues(alpha: 0.2),
        ],
      ),
      border: Border.all(
        color: selected ? _cSelectGlow.withValues(alpha: 0.75) : _cWhiteGlow.withValues(alpha: 0.25),
        width: selected ? 1.6 : 1,
      ),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.28),
          blurRadius: 14,
          offset: const Offset(6, 8),
        ),
        BoxShadow(
          color: _cWhiteGlow.withValues(alpha: 0.25),
          blurRadius: 10,
          offset: const Offset(-5, -5),
        ),
        if (selected)
          BoxShadow(
            color: _cSelectGlow.withValues(alpha: 0.42),
            blurRadius: 18,
            spreadRadius: 1,
          ),
      ],
    );
  }

  Widget _glassPanel({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            _cWhiteGlow.withValues(alpha: 0.1),
            _cBlueSoft.withValues(alpha: 0.16),
          ],
        ),
        border: Border.all(color: _cWhiteGlow.withValues(alpha: 0.22)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(8, 10),
          ),
          BoxShadow(
            color: _cWhiteGlow.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(-4, -4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildDateDisc(DateTime? date) {
    final bool selected =
        (date == null && _selectedDate == null) || _sameDay(date, _selectedDate);

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDate = date;
          if (date == null) _selectedTime = null;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 56,
        height: 56,
        decoration: _neoGlass(selected: selected),
        child: Center(
          child: date == null
              ? Text(
                  _text['noDate']!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? _cWhiteGlow : _cWhiteGlow.withValues(alpha: 0.9),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      date.day.toString().padLeft(2, '0'),
                      style: TextStyle(
                        color: _cWhiteGlow,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      _weekdayShort(date),
                      style: TextStyle(
                        color: _cGold,
                        fontWeight: FontWeight.w700,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildTimeDisc(TimeOfDay? time) {
    final bool selected =
        (time == null && _selectedTime == null) || _sameTime(time, _selectedTime);
    final String label = time == null
        ? _text['noTime']!
        : '${time.hour.toString().padLeft(2, '0')}:00';

    return GestureDetector(
      onTap: () {
        if (_selectedDate == null && time != null) return;
        setState(() {
          _selectedTime = time;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 62,
        height: 40,
        decoration: _neoGlass(selected: selected),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: _cWhiteGlow,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _priorityChip(TaskPriority value) {
    final bool selected = _selectedPriority == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPriority = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: _neoGlass(selected: selected),
        child: Text(
          _priorityLabel(value),
          style: const TextStyle(
            color: _cWhiteGlow,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _taskCard(TaskItem task, {bool highlighted = false}) {
    final bool selectedGlow = highlighted && !task.done;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            _cWhiteGlow.withValues(alpha: task.done ? 0.2 : 0.14),
            (highlighted ? _cGoldDeep : _cBlueSoft).withValues(alpha: 0.26),
          ],
        ),
        border: Border.all(
          color: selectedGlow ? _cSelectGlow.withValues(alpha: 0.65) : _cWhiteGlow.withValues(alpha: 0.26),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(6, 8),
          ),
          if (selectedGlow)
            BoxShadow(
              color: _cSelectGlow.withValues(alpha: 0.25),
              blurRadius: 16,
              spreadRadius: 1,
            ),
        ],
      ),
      child: ListTile(
        leading: Checkbox(
          activeColor: _cSelectGlow,
          checkColor: _cBlueDeep,
          value: task.done,
          onChanged: (bool? value) => _toggleTask(task.id, value),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            color: _cWhiteGlow,
            decoration: task.done ? TextDecoration.lineThrough : TextDecoration.none,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '${_text['priority']}: ${_priorityLabel(task.priority)}  |  ${_text['date']}: ${_formatDate(task.dueAt)}  |  ${_text['time']}: ${_formatTime(task.dueAt)}${task.alarmEnabled ? '  |  ${_text['alarm']}: ON' : ''}',
            style: TextStyle(
              color: _cGold.withValues(alpha: 0.95),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
        trailing: IconButton(
          color: _cWhiteGlow,
          icon: const Icon(Icons.delete_outline),
          onPressed: () => _removeTask(task.id),
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final Timer timer in _alarmTimers.values) {
      timer.cancel();
    }
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int completed = _tasks.where((TaskItem task) => task.done).length;
    final int pendingCount = _tasks.length - completed;

    final List<TaskItem> pending = _tasks.where((TaskItem task) => !task.done).toList()
      ..sort((TaskItem a, TaskItem b) {
        final int p = _priorityWeight(b.priority) - _priorityWeight(a.priority);
        if (p != 0) return p;
        if (a.dueAt == null && b.dueAt == null) return a.id.compareTo(b.id);
        if (a.dueAt == null) return 1;
        if (b.dueAt == null) return -1;
        return a.dueAt!.compareTo(b.dueAt!);
      });

    final List<TaskItem> top3 = pending.take(3).toList();
    final Set<int> top3Ids = top3.map((TaskItem t) => t.id).toSet();
    final List<TaskItem> others = _tasks.where((TaskItem t) => !top3Ids.contains(t.id)).toList();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: _text['appTitle']!,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _cBlueDeep,
      ),
      home: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            _text['appTitle']!,
            style: const TextStyle(color: _cWhiteGlow, fontWeight: FontWeight.w700),
          ),
          actions: <Widget>[
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: _neoGlass(selected: false),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<AppLanguage>(
                  value: _language,
                  dropdownColor: _cBlue,
                  iconEnabledColor: _cGold,
                  style: const TextStyle(color: _cWhiteGlow),
                  onChanged: (AppLanguage? value) {
                    if (value == null) return;
                    setState(() {
                      _language = value;
                    });
                  },
                  items: <DropdownMenuItem<AppLanguage>>[
                    DropdownMenuItem<AppLanguage>(
                      value: AppLanguage.portuguese,
                      child: Text(_text['pt']!),
                    ),
                    DropdownMenuItem<AppLanguage>(
                      value: AppLanguage.italian,
                      child: Text(_text['it']!),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[_cBlueDeep, _cBlue, _cBlueSoft],
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: _cGold.withValues(alpha: 0.08),
                blurRadius: 80,
                spreadRadius: 12,
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: <Widget>[
                  _glassPanel(
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              flex: 9,
                              child: Container(
                                decoration: _neoGlass(selected: false, round: false),
                                child: TextField(
                                  controller: _taskController,
                                  style: const TextStyle(color: _cWhiteGlow),
                                  decoration: InputDecoration(
                                    hintText: _text['taskHint'],
                                    hintStyle: TextStyle(
                                      color: _cWhiteGlow.withValues(alpha: 0.62),
                                      fontWeight: FontWeight.w500,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    border: InputBorder.none,
                                  ),
                                  onSubmitted: (_) => _addTask(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: SizedBox(
                                height: 44,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _cGoldDeep,
                                    foregroundColor: _cWhiteGlow,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  onPressed: _addTask,
                                  child: Text(_text['add']!),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _text['tapDate']!,
                            style: const TextStyle(color: _cWhiteGlow, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 58,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _dateChoices.length + 1,
                            separatorBuilder:
                                (BuildContext context, int index) =>
                                    const SizedBox(width: 8),
                            itemBuilder: (BuildContext context, int index) {
                              if (index == 0) return _buildDateDisc(null);
                              return _buildDateDisc(_dateChoices[index - 1]);
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _text['tapTime']!,
                            style: const TextStyle(color: _cWhiteGlow, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 42,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _timeChoices.length + 1,
                            separatorBuilder:
                                (BuildContext context, int index) =>
                                    const SizedBox(width: 8),
                            itemBuilder: (BuildContext context, int index) {
                              if (index == 0) return _buildTimeDisc(null);
                              return _buildTimeDisc(_timeChoices[index - 1]);
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            Text(
                              '${_text['priority']}: ',
                              style: const TextStyle(color: _cWhiteGlow),
                            ),
                            _priorityChip(TaskPriority.high),
                            _priorityChip(TaskPriority.medium),
                            _priorityChip(TaskPriority.low),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                _text['alarmHint']!,
                                style: TextStyle(color: _cWhiteGlow.withValues(alpha: 0.92)),
                              ),
                            ),
                            Switch(
                              value: _selectedAlarm,
                              activeThumbColor: _cSelectGlow,
                              activeTrackColor: _cBlueSoft,
                              onChanged: (bool value) {
                                setState(() {
                                  _selectedAlarm = value;
                                });
                              },
                            ),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _selectedDate = null;
                                  _selectedTime = null;
                                  _selectedAlarm = false;
                                });
                              },
                              child: Text(
                                _text['clear']!,
                                style: const TextStyle(color: _cGold),
                              ),
                            ),
                          ],
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _text['autoAlarm']!,
                            style: TextStyle(
                              color: _cGold.withValues(alpha: 0.92),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  _glassPanel(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          '${_text['count']}: ${_tasks.length}/$_maxTasks',
                          style: const TextStyle(color: _cWhiteGlow, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${_text['done']}: $completed',
                          style: const TextStyle(color: _cGold, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${_text['pending']}: $pendingCount',
                          style: const TextStyle(color: _cWhiteGlow, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: _tasks.isEmpty
                        ? Center(
                            child: Text(
                              _text['emptyList']!,
                              style: const TextStyle(color: _cWhiteGlow, fontWeight: FontWeight.w600),
                            ),
                          )
                        : ListView(
                            children: <Widget>[
                              if (top3.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text(
                                    _text['top3']!,
                                    style: const TextStyle(
                                      color: _cGold,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ...top3.map((TaskItem t) => _taskCard(t, highlighted: true)),
                              if (others.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8, bottom: 8),
                                  child: Text(
                                    _text['others']!,
                                    style: const TextStyle(
                                      color: _cWhiteGlow,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ...others.map((TaskItem t) => _taskCard(t)),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
