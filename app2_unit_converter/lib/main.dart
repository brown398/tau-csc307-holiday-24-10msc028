import 'package:flutter/material.dart';

void main() => runApp(
  MaterialApp(
    title: 'Unit & CGPA Calculator',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.indigo),
    home: const HomeScreen(),
  ),
);

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: _TopBar(),
        body: TabBarView(children: [ConverterTab(), CgpaTab()]),
      ),
    );
  }
}

class _TopBar extends StatelessWidget implements PreferredSizeWidget {
  const _TopBar();

  @override
  Size get preferredSize => const Size.fromHeight(104);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Student Toolkit'),
      bottom: const TabBar(
        tabs: [
          Tab(text: 'Converter'),
          Tab(text: 'CGPA'),
        ],
      ),
    );
  }
}

// ---------------- Unit converter ----------------

// Each unit's size compared with the first unit in its category.
const factors = {
  'Length': {'m': 1.0, 'ft': 0.3048, 'cm': 0.01},
  'Weight': {'kg': 1.0, 'lb': 0.45359237},
};

const units = {
  'Temperature': ['°C', '°F'],
  'Length': ['m', 'ft', 'cm'],
  'Weight': ['kg', 'lb'],
};

double convert(double value, String category, String from, String to) {
  if (from == to) return value;
  if (category == 'Temperature') {
    return from == '°C' ? value * 9 / 5 + 32 : (value - 32) * 5 / 9;
  }
  return value * factors[category]![from]! / factors[category]![to]!;
}

class ConverterTab extends StatefulWidget {
  const ConverterTab({super.key});

  @override
  State<ConverterTab> createState() => _ConverterTabState();
}

// KeepAlive stops the data being lost when switching tabs.
class _ConverterTabState extends State<ConverterTab>
    with AutomaticKeepAliveClientMixin {
  final input = TextEditingController();
  String category = 'Temperature';
  String from = '°C';
  String to = '°F';

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Widget picker(
    String value,
    Iterable<String> items,
    ValueChanged<String> set,
  ) {
    return DropdownButton<String>(
      value: value,
      isExpanded: true,
      items: [
        for (final item in items)
          DropdownMenuItem(value: item, child: Text(item)),
      ],
      onChanged: (v) => setState(() => set(v!)),
    );
  }

  String get result {
    if (input.text.isEmpty) return 'Enter a value';
    final value = double.tryParse(input.text);
    if (value == null || !value.isFinite) return 'Enter a valid number';
    if (category != 'Temperature' && value < 0) {
      return 'Value cannot be negative';
    }
    final answer = convert(value, category, from, to);
    return '${answer.toStringAsFixed(2)} $to';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        picker(category, units.keys, (v) {
          category = v;
          from = units[v]![0];
          to = units[v]![1];
        }),
        const SizedBox(height: 12),
        TextField(
          controller: input,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          decoration: const InputDecoration(
            labelText: 'Value',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: picker(from, units[category]!, (v) => from = v)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('to'),
            ),
            Expanded(child: picker(to, units[category]!, (v) => to = v)),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          result,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ],
    );
  }
}

// ---------------- CGPA calculator ----------------

// 5-point grading scale.
const gradePoints = {'A': 5, 'B': 4, 'C': 3, 'D': 2, 'E': 1, 'F': 0};

class Course {
  Course(this.name, this.units, this.grade);
  final String name;
  final int units;
  final String grade;
}

double calculateGpa(List<Course> courses) {
  var totalUnits = 0;
  var totalPoints = 0;
  for (final course in courses) {
    totalUnits += course.units;
    totalPoints += course.units * gradePoints[course.grade]!;
  }
  return totalUnits == 0 ? 0 : totalPoints / totalUnits;
}

class CgpaTab extends StatefulWidget {
  const CgpaTab({super.key});

  @override
  State<CgpaTab> createState() => _CgpaTabState();
}

class _CgpaTabState extends State<CgpaTab> with AutomaticKeepAliveClientMixin {
  final formKey = GlobalKey<FormState>();
  final nameInput = TextEditingController();
  final unitInput = TextEditingController();
  final courses = <Course>[];
  String grade = 'A';

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    nameInput.dispose();
    unitInput.dispose();
    super.dispose();
  }

  void addCourse() {
    if (!formKey.currentState!.validate()) return;
    setState(() {
      courses.add(
        Course(nameInput.text.trim(), int.parse(unitInput.text.trim()), grade),
      );
    });
    nameInput.clear();
    unitInput.clear();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'GPA: ${calculateGpa(courses).toStringAsFixed(2)}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        ),
        Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nameInput,
                decoration: const InputDecoration(labelText: 'Course code'),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Enter a course code'
                    : null,
              ),
              TextFormField(
                controller: unitInput,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Credit units'),
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  if (n == null || n < 1 || n > 10) {
                    return 'Enter a whole number from 1 to 10';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Grade: '),
                  DropdownButton<String>(
                    value: grade,
                    items: [
                      for (final g in gradePoints.keys)
                        DropdownMenuItem(value: g, child: Text(g)),
                    ],
                    onChanged: (v) => setState(() => grade = v!),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: addCourse,
                    child: const Text('Add course'),
                  ),
                ],
              ),
            ],
          ),
        ),
        for (final course in courses)
          ListTile(
            title: Text(course.name),
            subtitle: Text('${course.units} units, grade ${course.grade}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'Remove course',
              onPressed: () => setState(() => courses.remove(course)),
            ),
          ),
      ],
    );
  }
}
