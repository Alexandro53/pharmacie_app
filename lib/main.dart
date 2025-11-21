import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'pharmacy.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pharmacies',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: PharmacyListScreen(),
    );
  }
}

// Écran principal - Liste des pharmacies
class PharmacyListScreen extends StatefulWidget {
  @override
  _PharmacyListScreenState createState() => _PharmacyListScreenState();
}

class _PharmacyListScreenState extends State<PharmacyListScreen> {
  List<Pharmacy> pharmacies = [];

  @override
  void initState() {
    super.initState();
    _loadPharmacies();
  }

  Future<void> _loadPharmacies() async {
    final data = await DatabaseHelper.instance.readAllPharmacies();
    setState(() {
      pharmacies = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Liste des Pharmacies')),
      body: pharmacies.isEmpty
          ? Center(
              child: Text(
                'Aucune pharmacie.\nAppuyez sur + pour ajouter.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: pharmacies.length,
              itemBuilder: (context, index) {
                final pharmacy = pharmacies[index];
                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    leading: CircleAvatar(child: Icon(Icons.local_pharmacy)),
                    title: Text(pharmacy.name),
                    subtitle: Text(pharmacy.address),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deletePharmacy(pharmacy.id!),
                    ),
                    onTap: () => _openDetails(pharmacy),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addPharmacy,
        child: Icon(Icons.add),
      ),
    );
  }

  void _addPharmacy() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditPharmacyScreen()),
    );
    _loadPharmacies();
  }

  void _openDetails(Pharmacy pharmacy) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PharmacyDetailScreen(pharmacy: pharmacy),
      ),
    );
    _loadPharmacies();
  }

  void _deletePharmacy(int id) async {
    await DatabaseHelper.instance.deletePharmacy(id);
    _loadPharmacies();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Pharmacie supprimée')));
  }
}

// Écran pour ajouter/modifier
class AddEditPharmacyScreen extends StatefulWidget {
  final Pharmacy? pharmacy;

  AddEditPharmacyScreen({this.pharmacy});

  @override
  _AddEditPharmacyScreenState createState() => _AddEditPharmacyScreenState();
}

class _AddEditPharmacyScreenState extends State<AddEditPharmacyScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.pharmacy?.name ?? '');
    _addressController = TextEditingController(
      text: widget.pharmacy?.address ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.pharmacy?.phone ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pharmacy == null ? 'Ajouter' : 'Modifier'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nom de la pharmacie',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Entrez un nom';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: 'Adresse',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Entrez une adresse';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: 'Téléphone',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Entrez un téléphone';
                  }
                  return null;
                },
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: _savePharmacy,
                child: Text('Enregistrer'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _savePharmacy() async {
    if (_formKey.currentState!.validate()) {
      final pharmacy = Pharmacy(
        id: widget.pharmacy?.id,
        name: _nameController.text,
        address: _addressController.text,
        phone: _phoneController.text,
      );

      if (widget.pharmacy == null) {
        await DatabaseHelper.instance.createPharmacy(pharmacy);
      } else {
        await DatabaseHelper.instance.updatePharmacy(pharmacy);
      }

      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}

// Écran des détails
class PharmacyDetailScreen extends StatelessWidget {
  final Pharmacy pharmacy;

  PharmacyDetailScreen({required this.pharmacy});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Détails'),
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AddEditPharmacyScreen(pharmacy: pharmacy),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.local_pharmacy, size: 80, color: Colors.teal),
            SizedBox(height: 24),
            Text('Nom', style: TextStyle(fontSize: 14, color: Colors.grey)),
            Text(
              pharmacy.name,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text('Adresse', style: TextStyle(fontSize: 14, color: Colors.grey)),
            Text(pharmacy.address, style: TextStyle(fontSize: 18)),
            SizedBox(height: 16),
            Text(
              'Téléphone',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            Text(pharmacy.phone, style: TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
