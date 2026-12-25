import 'package:flutter/material.dart';

// Change these to your own details.
const fullName = 'Akinrinlola Akintomide Brown';
const matricNo = '24/10MSC028';
const department = 'Computer Science';
const level = '300 Level';
const bio = 'Computer science student who enjoys building mobile apps.';
const email = 'akinrinlola.akintomide@st.tau.edu.ng';
const phone = '+234 807 974 9430';
const github = '@brown398';

void main() => runApp(const ProfileApp());

/// Stateful because it remembers which theme is selected.
class ProfileApp extends StatefulWidget {
  const ProfileApp({super.key});

  @override
  State<ProfileApp> createState() => _ProfileAppState();
}

class _ProfileAppState extends State<ProfileApp> {
  bool isDark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student ID',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: ProfileScreen(
        isDark: isDark,
        onThemeChanged: (value) => setState(() => isDark = value),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
  });

  final bool isDark;
  final ValueChanged<bool> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student ID'),
        actions: [
          Icon(isDark ? Icons.dark_mode : Icons.light_mode),
          Switch(value: isDark, onChanged: onThemeChanged),
          const SizedBox(width: 8),
        ],
      ),
      // Scrolling prevents overflow errors on small screens.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          // Stops the cards stretching too wide on tablets.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const CircleAvatar(
                          radius: 52,
                          child: Icon(Icons.person, size: 60),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          fullName,
                          style: theme.textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        Text(matricNo, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        const Text(
                          '$department, $level',
                          textAlign: TextAlign.center,
                        ),
                        const Divider(height: 32),
                        const Text(bio, textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.email),
                        title: Text('Email'),
                        subtitle: Text(email),
                      ),
                      ListTile(
                        leading: Icon(Icons.phone),
                        title: Text('Phone'),
                        subtitle: Text(phone),
                      ),
                      ListTile(
                        leading: Icon(Icons.code),
                        title: Text('GitHub'),
                        subtitle: Text(github),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
