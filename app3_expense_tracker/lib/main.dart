import 'package:flutter/material.dart';

void main() => runApp(
  MaterialApp(
    title: 'Expense Tracker',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.green),
    home: const HomeScreen(),
  ),
);

const categories = ['Food', 'Transport', 'Data', 'Other'];

/// Model class for one income or expense entry.
class Transaction {
  Transaction({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome,
  });

  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool isIncome;
}

String money(double value) => '₦${value.toStringAsFixed(2)}';
String day(DateTime d) => '${d.day}/${d.month}/${d.year}';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final transactions = <Transaction>[];
  String typeFilter = 'All';
  String categoryFilter = 'All';

  double total(bool income) => transactions
      .where((t) => t.isIncome == income)
      .fold(0, (sum, t) => sum + t.amount);

  List<Transaction> get visible => transactions.where((t) {
    final type = t.isIncome ? 'Income' : 'Expense';
    return (typeFilter == 'All' || typeFilter == type) &&
        (categoryFilter == 'All' || categoryFilter == t.category);
  }).toList();

  Future<void> openAddScreen() async {
    // Wait for the new transaction sent back by Navigator.pop.
    final added = await Navigator.push<Transaction>(
      context,
      MaterialPageRoute(builder: (_) => const AddScreen()),
    );
    if (added != null) setState(() => transactions.insert(0, added));
  }

  void delete(Transaction t) {
    final index = transactions.indexOf(t);
    setState(() => transactions.removeAt(index));
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${t.title} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => setState(() {
            final at = index.clamp(0, transactions.length);
            transactions.insert(at, t);
          }),
        ),
      ),
    );
  }

  Widget summary(String label, double value) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(label),
              FittedBox(child: Text(money(value))),
            ],
          ),
        ),
      ),
    );
  }

  Widget filter(
    String label,
    String value,
    List<String> options,
    ValueChanged<String> onPick,
  ) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: [
            DropdownMenuItem(value: 'All', child: Text('All $label')),
            for (final o in options) DropdownMenuItem(value: o, child: Text(o)),
          ],
          onChanged: (v) => setState(() => onPick(v!)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final income = total(true);
    final expense = total(false);
    final list = visible;

    return Scaffold(
      appBar: AppBar(title: const Text('Expense Tracker')),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddScreen,
        tooltip: 'Add transaction',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                summary('Income', income),
                summary('Expenses', expense),
                summary('Balance', income - expense),
              ],
            ),
          ),
          Row(
            children: [
              filter('types', typeFilter, [
                'Income',
                'Expense',
              ], (v) => typeFilter = v),
              filter(
                'categories',
                categoryFilter,
                categories,
                (v) => categoryFilter = v,
              ),
            ],
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('No transactions to show'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final t = list[i];
                      return Dismissible(
                        key: ObjectKey(t),
                        onDismissed: (_) => delete(t),
                        background: Container(
                          color: Colors.red,
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: ListTile(
                          title: Text(t.title),
                          subtitle: Text('${t.category} • ${day(t.date)}'),
                          trailing: Text(
                            '${t.isIncome ? '+' : '-'}${money(t.amount)}',
                            style: TextStyle(
                              color: t.isIncome ? Colors.green : Colors.red,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final formKey = GlobalKey<FormState>();
  final titleInput = TextEditingController();
  final amountInput = TextEditingController();
  String category = categories.first;
  bool isIncome = false;
  DateTime date = DateTime.now();

  @override
  void dispose() {
    titleInput.dispose();
    amountInput.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => date = picked);
  }

  void save() {
    if (!formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Transaction(
        title: titleInput.text.trim(),
        amount: double.parse(amountInput.text.trim()),
        category: category,
        date: date,
        isIncome: isIncome,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Transaction')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: titleInput,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a title' : null,
            ),
            TextFormField(
              controller: amountInput,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Amount (₦)'),
              validator: (v) {
                final n = double.tryParse(v?.trim() ?? '');
                if (n == null || !n.isFinite || n <= 0) {
                  return 'Enter an amount above 0';
                }
                return null;
              },
            ),
            SwitchListTile(
              title: const Text('This is income'),
              value: isIncome,
              onChanged: (v) => setState(() => isIncome = v),
            ),
            DropdownButton<String>(
              value: category,
              isExpanded: true,
              items: [
                for (final c in categories)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => setState(() => category = v!),
            ),
            ListTile(
              title: Text('Date: ${day(date)}'),
              trailing: const Icon(Icons.calendar_today),
              onTap: pickDate,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
