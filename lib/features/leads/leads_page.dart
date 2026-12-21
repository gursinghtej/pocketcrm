import 'package:material_ui/material_ui.dart';
import 'package:drift/drift.dart' show DoNothing, Value;

import '../../core/database/app_database.dart' hide Customer, Lead;
import '../follow_ups/follow_up_utils.dart';
import 'lead.dart' as model;

class LeadsPage extends StatefulWidget {
  final AppDatabase database;
  final String filter;
  final String search;

  const LeadsPage({
    super.key,
    required this.database,
    this.filter = 'All',
    this.search = '',
  });

  @override
  State<LeadsPage> createState() => _LeadsPageState();
}

class _LeadsPageState extends State<LeadsPage> {
  List<model.Lead> _leads = [];
  bool _isLoading = true;
  String _search = '';
  String _statusFilter = 'All';
  late final TextEditingController _searchController;

  static const statuses = [
    'New',
    'Contacted',
    'Qualified',
    'Lost',
    'Converted',
  ];

  static const sources = [
    'Walk-in',
    'Referral',
    'Website',
    'Social Media',
    'Advertisement',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _statusFilter = widget.filter;
    _search = widget.search;
    _searchController = TextEditingController(text: _search);
    _loadLeads();
  }

  @override
  void didUpdateWidget(covariant LeadsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filter != widget.filter ||
        oldWidget.search != widget.search) {
      setState(() {
        _statusFilter = widget.filter;
        _search = widget.search;
        _searchController.text = widget.search;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLeads() async {
    final rows = await widget.database.select(widget.database.leads).get();

    if (!mounted) return;

    setState(() {
      _leads = rows
          .map(
            (row) => model.Lead(
              id: row.id,
              name: row.name,
              phone: row.phone,
              business: row.business,
              email: row.email,
              source: row.source,
              status: row.status,
              followUpDate: row.followUpDate,
              followUpNote: row.followUpNote,
              createdAt: row.createdAt,
            ),
          )
          .toList();
      _isLoading = false;
    });
  }

  List<model.Lead> get _filteredLeads {
    return _leads.where((lead) {
      final query = _search.toLowerCase();

      final matchesSearch =
          lead.name.toLowerCase().contains(query) ||
          lead.phone.toLowerCase().contains(query) ||
          lead.business.toLowerCase().contains(query);

      final matchesStatus =
          _statusFilter == 'All' ||
          _statusFilter == 'Active' ||
          _statusFilter == 'Due' ||
          lead.status == _statusFilter;
      final matchesDue =
          _statusFilter != 'Due' || isFollowUpDue(lead.followUpDate);
      final matchesActive =
          _statusFilter != 'Active' ||
          (lead.status != 'Lost' && lead.status != 'Converted');

      return matchesSearch && matchesStatus && matchesDue && matchesActive;
    }).toList();
  }

  Future<void> _openForm({model.Lead? lead}) async {
    final result = await showDialog<model.Lead>(
      context: context,
      builder: (_) => LeadFormDialog(lead: lead),
    );

    if (result == null) return;

    await widget.database
        .into(widget.database.leads)
        .insertOnConflictUpdate(
          LeadsCompanion.insert(
            id: result.id,
            name: result.name,
            phone: result.phone,
            business: result.business,
            email: result.email,
            source: result.source,
            status: result.status,
            followUpDate: Value(result.followUpDate),
            followUpNote: Value(result.followUpNote),
            createdAt: Value(result.createdAt),
          ),
        );

    await _loadLeads();
  }

  Future<void> _deleteLead(model.Lead lead) async {
    await (widget.database.delete(
      widget.database.leads,
    )..where((tbl) => tbl.id.equals(lead.id))).go();

    await _loadLeads();
  }

  Future<void> _changeStatus(model.Lead lead, String status) async {
    await (widget.database.update(widget.database.leads)
          ..where((tbl) => tbl.id.equals(lead.id)))
        .write(LeadsCompanion(status: Value(status)));

    await _loadLeads();
  }

  Future<void> _convertLead(model.Lead lead) async {
    if (lead.status == 'Converted') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This lead is already converted.')),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Convert to customer?'),
        content: Text('Create a customer record for ${lead.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Convert'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await widget.database.transaction(() async {
        await widget.database
            .into(widget.database.customers)
            .insert(
              CustomersCompanion.insert(
                id: lead.id,
                name: lead.name,
                phone: lead.phone,
                business: lead.business,
                email: lead.email,
              ),
              onConflict: DoNothing(target: [widget.database.customers.id]),
            );

        await (widget.database.update(widget.database.leads)
              ..where((tbl) => tbl.id.equals(lead.id)))
            .write(const LeadsCompanion(status: Value('Converted')));
      });

      await _loadLeads();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${lead.name} converted to customer.')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Conversion failed: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final leads = _filteredLeads;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leads'),
        actions: [
          IconButton(
            onPressed: () => _openForm(),
            icon: const Icon(Icons.add),
            tooltip: 'Add lead',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add lead'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search leads by name, phone or business',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              controller: _searchController,
              onChanged: (value) => setState(() => _search = value),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ['All', 'Active', 'Due', ...statuses].map((status) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(status),
                    selected: _statusFilter == status,
                    onSelected: (_) {
                      setState(() => _statusFilter = status);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: leads.isEmpty
                ? const Center(
                    child: Text('No leads found. Add your first lead!'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                    itemCount: leads.length,
                    itemBuilder: (context, index) {
                      final lead = leads[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      lead.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == 'edit') {
                                        _openForm(lead: lead);
                                      } else if (value == 'convert') {
                                        _convertLead(lead);
                                      } else if (value == 'delete') {
                                        _deleteLead(lead);
                                      }
                                    },
                                    itemBuilder: (_) => [
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Edit'),
                                      ),
                                      if (lead.status != 'Converted')
                                        const PopupMenuItem(
                                          value: 'convert',
                                          child: Text('Convert to Customer'),
                                        ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Delete'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              if (lead.business.isNotEmpty) Text(lead.business),
                              if (lead.phone.isNotEmpty)
                                Text('Phone: ${lead.phone}'),
                              if (lead.email.isNotEmpty)
                                Text('Email: ${lead.email}'),
                              if (lead.followUpDate != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'Follow-up: ${MaterialLocalizations.of(context).formatMediumDate(lead.followUpDate!)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (lead.followUpNote?.isNotEmpty ?? false)
                                  Text('Next action: ${lead.followUpNote}'),
                              ],
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Source: ${lead.source}',
                                      style: const TextStyle(
                                        color: Colors.black54,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  if (lead.status == 'Converted')
                                    const Chip(label: Text('Converted'))
                                  else
                                    DropdownButton<String>(
                                      value: lead.status,
                                      isDense: true,
                                      items: statuses
                                          .where(
                                            (status) => status != 'Converted',
                                          )
                                          .map((status) {
                                            return DropdownMenuItem(
                                              value: status,
                                              child: Text(status),
                                            );
                                          })
                                          .toList(),
                                      onChanged: (value) {
                                        if (value != null) {
                                          _changeStatus(lead, value);
                                        }
                                      },
                                    ),
                                ],
                              ),
                            ],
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

class LeadFormDialog extends StatefulWidget {
  final model.Lead? lead;

  const LeadFormDialog({super.key, this.lead});

  @override
  State<LeadFormDialog> createState() => _LeadFormDialogState();
}

class _LeadFormDialogState extends State<LeadFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _business;
  late final TextEditingController _email;
  late final TextEditingController _followUpNote;

  String _source = 'Walk-in';
  String _status = 'New';
  DateTime? _followUpDate;

  @override
  void initState() {
    super.initState();
    final lead = widget.lead;

    _name = TextEditingController(text: lead?.name ?? '');
    _phone = TextEditingController(text: lead?.phone ?? '');
    _business = TextEditingController(text: lead?.business ?? '');
    _email = TextEditingController(text: lead?.email ?? '');
    _followUpNote = TextEditingController(text: lead?.followUpNote ?? '');

    _source = lead?.source ?? 'Walk-in';
    _status = lead?.status ?? 'New';
    _followUpDate = lead?.followUpDate;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _business.dispose();
    _email.dispose();
    _followUpNote.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.lead == null ? 'Add lead' : 'Edit lead'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Name *'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Name is required'
                    : null,
              ),
              TextFormField(
                controller: _phone,
                decoration: const InputDecoration(labelText: 'Phone'),
                keyboardType: TextInputType.phone,
              ),
              TextFormField(
                controller: _business,
                decoration: const InputDecoration(labelText: 'Business'),
              ),
              TextFormField(
                controller: _email,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.event_outlined),
                      label: Text(
                        _followUpDate == null
                            ? 'Set follow-up date'
                            : MaterialLocalizations.of(context)
                                  .formatMediumDate(_followUpDate!),
                      ),
                      onPressed: () async {
                        final selected = await showDatePicker(
                          context: context,
                          firstDate: DateTime(2000),
                          initialDate: _followUpDate ?? DateTime.now(),
                          lastDate: DateTime(2100),
                        );
                        if (selected != null) {
                          setState(() => _followUpDate = selected);
                        }
                      },
                    ),
                  ),
                  if (_followUpDate != null)
                    IconButton(
                      tooltip: 'Clear follow-up date',
                      onPressed: () => setState(() => _followUpDate = null),
                      icon: const Icon(Icons.clear),
                    ),
                ],
              ),
              TextFormField(
                key: const Key('follow-up-note-field'),
                controller: _followUpNote,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: 'Next action',
                  hintText: 'e.g. Call to discuss proposal',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _source,
                decoration: const InputDecoration(labelText: 'Lead source'),
                items: _LeadsPageState.sources.map((source) {
                  return DropdownMenuItem(value: source, child: Text(source));
                }).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _source = value);
                },
              ),
              if (_status == 'Converted')
                TextFormField(
                  initialValue: 'Converted',
                  enabled: false,
                  decoration: InputDecoration(labelText: 'Status'),
                )
              else
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: _LeadsPageState.statuses
                      .where((status) => status != 'Converted')
                      .map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        );
                      })
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _status = value);
                  },
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;

            final oldLead = widget.lead;

            Navigator.pop(
              context,
              model.Lead(
                id:
                    oldLead?.id ??
                    DateTime.now().microsecondsSinceEpoch.toString(),
                name: _name.text.trim(),
                phone: _phone.text.trim(),
                business: _business.text.trim(),
                email: _email.text.trim(),
                source: _source,
                status: _status,
                followUpDate: _followUpDate,
                followUpNote: _followUpNote.text.trim().isEmpty
                    ? null
                    : _followUpNote.text.trim(),
                createdAt: oldLead?.createdAt ?? DateTime.now(),
              ),
            );
          },
          child: const Text('Save lead'),
        ),
      ],
    );
  }
}
