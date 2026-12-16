import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const PocketCRMApp());
}

class PocketCRMApp extends StatelessWidget {
  const PocketCRMApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketCRM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PocketCRM'),
      ),
      body: const Center(
        child: Text(
          'Your business relationships, organized.',
        ),
      ),
    );
  }
}