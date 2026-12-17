
import 'package:material_ui/material_ui.dart';
import 'customer.dart';
import '../../core/database/app_database.dart' hide Customer;

class CustomersPage extends StatefulWidget {
  final AppDatabase database;

  const CustomersPage({super.key, required this.database});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  List<Customer> _customers = [];
  bool _isLoading = true;
  final TextEditingController _searchController =
      TextEditingController();

  String get _query => _searchController.text.toLowerCase();

  List<Customer> get _filteredCustomers {
    return _customers.where((customer) {
      return customer.name.toLowerCase().contains(_query) ||
          customer.phone.toLowerCase().contains(_query) ||
          customer.business.toLowerCase().contains(_query);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  

  @override
void initState() {
  super.initState();
  _loadCustomers();
}

Future<void> _loadCustomers() async {
  final rows = await widget.database.select(
    widget.database.customers,
  ).get();

  if (!mounted) return;

  setState(() {
    _customers = rows.map((row) {
      return Customer(
        id: row.id,
        name: row.name,
        phone: row.phone,
        business: row.business,
        email: row.email,
      );
    }).toList();

    _isLoading = false;
  });
}







Future<void> _openCustomerForm({Customer? customer}) async {
  final result = await showDialog<Customer>(
    context: context,
    builder: (_) => CustomerFormDialog(customer: customer),
  );

  if (!mounted || result == null) return;

  await widget.database.into(widget.database.customers).insertOnConflictUpdate(
    CustomersCompanion.insert(
      id: result.id,
      name: result.name,
      phone: result.phone,
      business: result.business,
      email: result.email,
    ),
  );

  await _loadCustomers();
}

Future<void> _deleteCustomer(Customer customer) async {
  await (widget.database.delete(widget.database.customers)
        ..where((tbl) => tbl.id.equals(customer.id)))
      .go();

  await _loadCustomers();

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('${customer.name} deleted')),
  );
}

  @override
  Widget build(BuildContext context) {
    final customers = _filteredCustomers;
    if (_isLoading) {
  return const Scaffold(
    body: Center(child: CircularProgressIndicator()),
  );
}

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
        actions: [
          IconButton(
            onPressed: () => _openCustomerForm(),
            icon: const Icon(Icons.person_add_alt_1),
            tooltip: 'Add customer',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCustomerForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add customer'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search name, phone or business',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.close),
                ),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Text(
                  '${_customers.length} customers',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: customers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.people_outline,
                          size: 55,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _customers.isEmpty
                              ? 'No customers yet'
                              : 'No matching customers',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        const Text('Add your first customer to get started.'),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
                    itemCount: customers.length,
                    itemBuilder: (context, index) {
                      final customer = customers[index];

                      return Card(
                        color: Colors.white,
                        elevation: 0,
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(
                              customer.name[0].toUpperCase(),
                            ),
                          ),
                          title: Text(
                            customer.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            [
                              customer.business,
                              customer.phone,
                            ].where((item) => item.isNotEmpty).join(' • '),
                          ),
                          onTap: () =>
                              _openCustomerForm(customer: customer),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                _openCustomerForm(customer: customer);
                              } else if (value == 'delete') {
                                _deleteCustomer(customer);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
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


class CustomerFormDialog extends StatefulWidget {
  final Customer? customer;

  const CustomerFormDialog({
    super.key,
    this.customer,
  });

  @override
  State<CustomerFormDialog> createState() =>
      _CustomerFormDialogState();
}

class _CustomerFormDialogState extends State<CustomerFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _businessController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();

    final customer = widget.customer;

    _nameController = TextEditingController(
      text: customer?.name ?? '',
    );
    _phoneController = TextEditingController(
      text: customer?.phone ?? '',
    );
    _businessController = TextEditingController(
      text: customer?.business ?? '',
    );
    _emailController = TextEditingController(
      text: customer?.email ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _businessController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final customer = widget.customer;

    Navigator.of(context).pop(
      Customer(
        id: customer?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        business: _businessController.text.trim(),
        email: _emailController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.customer == null ? 'Add customer' : 'Edit customer',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Customer name *',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Enter customer name'
                        : null,
              ),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone number *',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Enter phone number'
                        : null,
              ),
              TextFormField(
                controller: _businessController,
                decoration: const InputDecoration(
                  labelText: 'Business name',
                  prefixIcon: Icon(Icons.business_outlined),
                ),
              ),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(widget.customer == null ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}