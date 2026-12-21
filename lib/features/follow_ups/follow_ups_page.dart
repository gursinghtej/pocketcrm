import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import 'follow_up_utils.dart';

class FollowUpsPage extends StatelessWidget {
  final AppDatabase database;
  final bool dueOnly;

  const FollowUpsPage({
    super.key,
    required this.database,
    this.dueOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Follow-ups')),
      body: StreamBuilder<List<Lead>>(
        stream: database.select(database.leads).watch(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final leads =
              snapshot.data!
                  .where(
                    (lead) =>
                        lead.followUpDate != null &&
                        (!dueOnly || isFollowUpDue(lead.followUpDate)),
                  )
                  .toList()
                ..sort((a, b) => a.followUpDate!.compareTo(b.followUpDate!));

          if (leads.isEmpty) {
            return Center(
              child: Text(
                dueOnly ? 'No follow-ups are due.' : 'No follow-ups scheduled.',
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: leads.length,
            itemBuilder: (context, index) {
              final lead = leads[index];
              final date = lead.followUpDate!;

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.event_note_outlined),
                  ),
                  title: Text(lead.name),
                  subtitle: Text(
                    lead.followUpNote?.isNotEmpty == true
                        ? lead.followUpNote!
                        : 'No next action noted',
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        MaterialLocalizations.of(context)
                            .formatMediumDate(date),
                      ),
                      if (isFollowUpDue(date))
                        const Text(
                          'Due',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
