import 'package:material_ui/material_ui.dart';

import 'features/customers/customers_page.dart';
import 'core/database/app_database.dart';
import 'features/follow_ups/follow_up_utils.dart';
import 'features/follow_ups/follow_ups_page.dart';
import 'features/leads/leads_page.dart';

late final AppDatabase appDatabase;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();

  runApp(PocketCRMApp(database: database));
}

class PocketCRMApp extends StatelessWidget {
  final AppDatabase database;

  const PocketCRMApp({super.key, required this.database});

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
  String _leadFilter = 'All';
  String _leadSearch = '';
  bool _dueFollowUpsOnly = false;

  void _openCustomers() => setState(() => selectedIndex = 1);

  void _openActiveLeads() => setState(() {
    selectedIndex = 2;
    _leadFilter = 'Active';
    _leadSearch = '';
  });

  void _openLead(Lead lead) => setState(() {
    selectedIndex = 2;
    _leadFilter = 'All';
    _leadSearch = lead.name;
  });

  void _openDueFollowUps() => setState(() {
    selectedIndex = 3;
    _dueFollowUpsOnly = true;
  });

  List<Widget> get pages => [
    DashboardPage(
      database: widget.database,
      onCustomersTap: _openCustomers,
      onActiveLeadsTap: _openActiveLeads,
      onDueFollowUpsTap: _openDueFollowUps,
      onFollowUpTap: _openLead,
    ),
    CustomersPage(database: widget.database),
    LeadsPage(
      database: widget.database,
      filter: _leadFilter,
      search: _leadSearch,
    ),
    FollowUpsPage(database: widget.database, dueOnly: _dueFollowUpsOnly),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
            if (index == 2) {
              _leadFilter = 'All';
              _leadSearch = '';
            } else if (index == 3) {
              _dueFollowUpsOnly = false;
            }
          });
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
          NavigationDestination(icon: Icon(Icons.trending_up), label: 'Leads'),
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
  final AppDatabase database;
  final VoidCallback onCustomersTap;
  final VoidCallback onActiveLeadsTap;
  final VoidCallback onDueFollowUpsTap;
  final ValueChanged<Lead> onFollowUpTap;

  const DashboardPage({
    super.key,
    required this.database,
    required this.onCustomersTap,
    required this.onActiveLeadsTap,
    required this.onDueFollowUpsTap,
    required this.onFollowUpTap,
  });

  bool get _hasSalesData => false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Customer>>(
      stream: database.select(database.customers).watch(),
      builder: (context, customerSnapshot) {
        if (!customerSnapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return StreamBuilder<List<Lead>>(
          stream: database.select(database.leads).watch(),
          builder: (context, leadSnapshot) {
            if (!leadSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final leads = leadSnapshot.data!;
            final activeLeads = leads
                .where(
                  (lead) => lead.status != 'Converted' && lead.status != 'Lost',
                )
                .length;
            final dueFollowUps = leads
                .where((lead) => isFollowUpDue(lead.followUpDate))
                .length;

            return _dashboard(
              context,
              customerCount: customerSnapshot.data!.length,
              activeLeadCount: activeLeads,
              dueFollowUpCount: dueFollowUps,
              scheduledFollowUps:
                  leads.where((lead) => lead.followUpDate != null).toList()
                    ..sort(
                      (a, b) => a.followUpDate!.compareTo(b.followUpDate!),
                    ),
            );
          },
        );
      },
    );
  }

  Widget _dashboard(
    BuildContext context, {
    required int customerCount,
    required int activeLeadCount,
    required int dueFollowUpCount,
    required List<Lead> scheduledFollowUps,
  }) {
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
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 25),

        Text(
          'Business overview',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: MetricCard(
                key: const Key('home-customers-count'),
                title: 'Customers',
                value: '$customerCount',
                icon: Icons.people_alt_outlined,
                color: Color(0xFF4056A1),
                onTap: onCustomersTap,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: MetricCard(
                key: const Key('home-active-leads-count'),
                title: 'Active leads',
                value: '$activeLeadCount',
                icon: Icons.trending_up,
                color: Color(0xFF16866B),
                onTap: onActiveLeadsTap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        MetricCard(
          key: const Key('home-due-follow-ups-count'),
          title: 'Follow-ups',
          value: '$dueFollowUpCount',
          icon: Icons.event_available_outlined,
          color: const Color(0xFF8B5BB5),
          onTap: onDueFollowUpsTap,
        ),

        const SizedBox(height: 25),
        if (_hasSalesData)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF273B79),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sales overview', style: TextStyle(color: Colors.white70)),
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
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (scheduledFollowUps.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: Text('No follow-ups scheduled yet.')),
          )
        else
          ...scheduledFollowUps
              .take(3)
              .map(
                (lead) => FollowUpTile(
                  name: lead.name,
                  detail: lead.followUpNote?.isNotEmpty == true
                      ? lead.followUpNote!
                      : 'No next action noted',
                  time: MaterialLocalizations.of(context)
                      .formatMediumDate(lead.followUpDate!),
                  onTap: () => onFollowUpTap(lead),
                ),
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
  final VoidCallback? onTap;

  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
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
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FollowUpTile extends StatelessWidget {
  final String name;
  final String detail;
  final String time;
  final VoidCallback? onTap;

  const FollowUpTile({
    super.key,
    required this.name,
    required this.detail,
    required this.time,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person_outline)),
        title: Text(name),
        subtitle: Text(detail),
        trailing: Text(
          time,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        ),
        onTap: onTap,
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

  const SimplePage({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(subtitle)),
    );
  }
}
