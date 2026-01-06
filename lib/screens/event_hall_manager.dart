import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import '../services/database_service.dart';

class EventHallManager extends StatefulWidget {
  const EventHallManager({super.key});

  @override
  State<EventHallManager> createState() => _EventHallManagerState();
}

class _EventHallManagerState extends State<EventHallManager> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  int _capacity = 50;
  final DatabaseService _dbService = DatabaseService();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  // --- 1. ADD NEW HALL LOGIC ---
  void _addNewHall() async {
    if (_nameController.text.isEmpty || _descriptionController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill in all fields")));
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final hallsSnapshot = await FirebaseFirestore.instance.collection('halls').get();
      int nextPriority = hallsSnapshot.docs.length + 1;

      await _dbService.addHall({
        'title': _nameController.text.trim(),
        'capacity': "$_capacity pax",
        'description': _descriptionController.text.trim(),
        'price': "RM ${_priceController.text.trim()}",
        'mainImage': 'assets/images/hall_placeholder.jpg',
        'thumbnails': ['assets/images/thumb1.jpg', 'assets/images/thumb2.jpg'],
        'priority': nextPriority,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context);
        _nameController.clear();
        _descriptionController.clear();
        _priceController.clear();
        setState(() => _capacity = 50);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Hall Added Successfully!")));
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // --- 2. EDIT USER LOGIC ---
  void _showEditUserDialog(String userId, String currentName) {
    final TextEditingController editController = TextEditingController(text: currentName);
    final GlobalKey<FormState> dialogKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit User", style: TextStyle(fontFamily: 'Serif')),
        content: Form(
          key: dialogKey,
          child: TextFormField(
            controller: editController,
            decoration: const InputDecoration(labelText: "Name", border: OutlineInputBorder()),
            validator: (val) => val == null || val.isEmpty ? "Required" : null,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE1BEE7), foregroundColor: Colors.black),
            onPressed: () async {
              if (dialogKey.currentState!.validate()) {
                await FirebaseFirestore.instance.collection('users').doc(userId).update({'name': editController.text.trim()});
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("User Updated")));
                }
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // --- 3. DELETE USER LOGIC ---
  void _confirmDelete(String userId, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete User?", style: TextStyle(fontFamily: 'Serif')),
        content: Text("This will permanently remove $name."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('users').doc(userId).delete();
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("User Deleted")));
              }
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Event Hall Manager", style: TextStyle(fontSize: 22, fontFamily: 'Serif')),
            const SizedBox(height: 20),
            _buildHallForm(),
            const SizedBox(height: 30),
            const Text("Users Account", style: TextStyle(fontSize: 22, fontFamily: 'Serif')),
            const SizedBox(height: 15),
            _buildUserList(),
            const SizedBox(height: 30),
            _buildManageBookingsLink(),
          ],
        ),
      ),
    );
  }

  // --- UI COMPONENTS ---

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.black), onPressed: () => context.pop()),
      title: const Text("Event Space Manager", style: TextStyle(color: Colors.black, fontSize: 24, fontFamily: 'Serif')),
      bottom: const PreferredSize(preferredSize: Size.fromHeight(2), child: Divider(color: Colors.black, thickness: 2)),
    );
  }

  Widget _buildHallForm() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(border: Border.all(color: Colors.black), borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel("Hall Name"),
          _buildTextField(_nameController, "Enter Hall Name"),
          const SizedBox(height: 15),
          _fieldLabel("Capacity"),
          _buildCapacityPicker(),
          const SizedBox(height: 15),
          _fieldLabel("Description"),
          _buildTextField(_descriptionController, "Enter description"),
          const SizedBox(height: 15),
          _fieldLabel("Base Price (RM)"),
          _buildTextField(_priceController, "e.g. 3000", keyboardType: TextInputType.number),
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton(
              onPressed: _addNewHall,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE1BEE7), foregroundColor: Colors.black),
              child: const Text("Add New Hall"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserList() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(border: Border.all(color: Colors.black), borderRadius: BorderRadius.circular(8)),
      child: StreamBuilder<QuerySnapshot>(
        stream: _dbService.getUsersStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Text("Error loading users");
          if (snapshot.connectionState == ConnectionState.waiting) return const CircularProgressIndicator();

          final docs = snapshot.data?.docs ?? [];
          return Column(
            children: docs.map<Widget>((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return _userRow(doc.id, data['name'] ?? 'Guest');
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _userRow(String id, String name) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(name, style: const TextStyle(fontSize: 18, fontFamily: 'Serif'))),
          // Grouped Buttons
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue, size: 28),
                onPressed: () => _showEditUserDialog(id, name),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 28),
                onPressed: () => _confirmDelete(id, name),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildManageBookingsLink() {
    return Align(
      alignment: Alignment.centerRight,
      child: InkWell(
        onTap: () => context.push('/admin/bookings'),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text("Manage Bookings", style: TextStyle(color: Colors.blue, fontSize: 18, fontFamily: 'Serif')),
            SizedBox(width: 10),
            Icon(Icons.arrow_circle_right, color: Colors.grey, size: 45),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) => Text(text, style: const TextStyle(fontSize: 18, fontFamily: 'Serif'));

  Widget _buildTextField(TextEditingController controller, String hint, {TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(hintText: hint, border: const OutlineInputBorder()),
    );
  }

  Widget _buildCapacityPicker() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("$_capacity", style: const TextStyle(fontSize: 18)),
          Column(
            children: [
              IconButton(icon: const Icon(Icons.arrow_drop_up), onPressed: () => setState(() => _capacity += 10)),
              IconButton(icon: const Icon(Icons.arrow_drop_down), onPressed: () => setState(() => _capacity = _capacity > 10 ? _capacity - 10 : 10)),
            ],
          )
        ],
      ),
    );
  }
}