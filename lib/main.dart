
import 'package:material_ui/material_ui.dart';
import 'features/customers/customers_page.dart';
import 'core/database/app_database.dart';


late final AppDatabase appDatabase;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();

  runApp(PocketCRMApp(database: database));
}

class PocketCRMApp extends StatelessWidget {
  final AppDatabase database;

  const PocketCRMApp({
    super.key,
    required this.database,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketCRM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4056A1),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
      ),
      home: MainShell(database: database),
    );
  }
}


class MainShell extends StatefulWidget {
  final AppDatabase database;

  const MainShell({super.key, required this.database});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedIndex = 0;

List<Widget> get pages => [
  const DashboardPage(),
  CustomersPage(database: widget.database),
  const SimplePage(
    title: 'Leads',
    subtitle: 'Manage your potential customers.',
  ),
  const SimplePage(
    title: 'Follow-ups',
    subtitle: 'Never miss an important follow-up.',
  ),
];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Customers',
          ),
          NavigationDestination(
            icon: Icon(Icons.trending_up),
            label: 'Leads',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            label: 'Follow-ups',
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'POCKETCRM',
                  style: TextStyle(
                    color: Colors.indigo.shade700,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Good day!',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const CircleAvatar(
              radius: 23,
              child: Icon(Icons.person_outline),
            ),
          ],
        ),
        const SizedBox(height: 25),

        Text(
          'Business overview',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),

        const Row(
          children: [
            Expanded(
              child: MetricCard(
                title: 'Customers',
                value: '128',
                icon: Icons.people_alt_outlined,
                color: Color(0xFF4056A1),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: MetricCard(
                title: 'Active leads',
                value: '24',
                icon: Icons.trending_up,
                color: Color(0xFF16866B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(
              child: MetricCard(
                title: 'Open deals',
                value: '12',
                icon: Icons.handshake_outlined,
                color: Color(0xFFB7791F),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: MetricCard(
                title: 'Follow-ups',
                value: '5',
                icon: Icons.event_available_outlined,
                color: Color(0xFF8B5BB5),
              ),
            ),
          ],
        ),

        const SizedBox(height: 25),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF273B79),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sales overview',
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 8),
              Text(
                '₹2,45,000',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Illustrative monthly sales',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),
        Text(
          'Upcoming follow-ups',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        const FollowUpTile(
          name: 'Rahul Sharma',
          detail: 'Discuss product requirements',
          time: '10:30 AM',
        ),
        const FollowUpTile(
          name: 'Amit Traders',
          detail: 'Payment reminder',
          time: '2:00 PM',
        ),
        const FollowUpTile(
          name: 'Priya Enterprise',
          detail: 'Sales enquiry',
          time: '4:30 PM',
        ),

        const SizedBox(height: 25),
        Text(
          'Recent activity',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        const ActivityTile(
          icon: Icons.person_add_alt_1,
          title: 'New customer added',
          subtitle: 'Rahul Sharma',
        ),
        const ActivityTile(
          icon: Icons.call_outlined,
          title: 'Customer contacted',
          subtitle: 'Amit Traders',
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            'PocketCRM • Your business, organized.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 25),
            const SizedBox(height: 14),
            Text(
              value,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FollowUpTile extends StatelessWidget {
  final String name;
  final String detail;
  final String time;

  const FollowUpTile({
    super.key,
    required this.name,
    required this.detail,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.person_outline),
        ),
        title: Text(name),
        subtitle: Text(detail),
        trailing: Text(
          time,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class ActivityTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const ActivityTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.indigo.withValues(alpha: 0.1),
        child: Icon(icon, color: Colors.indigo),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
}



class SimplePage extends StatelessWidget {
  final String title;
  final String subtitle;

  const SimplePage({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(subtitle)),
    );
  }
}
