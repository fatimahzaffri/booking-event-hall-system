import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../hall_provider.dart';

class AdminHallEditor extends StatefulWidget {
  final String hallTitle;
  const AdminHallEditor({super.key, required this.hallTitle});

  @override
  State<AdminHallEditor> createState() => _AdminHallEditorState();
}

class _AdminHallEditorState extends State<AdminHallEditor> {
  late TextEditingController _descController;
  late TextEditingController _capacityController;
  late TextEditingController _priceController;
  Hall? _targetHall;

  @override
  void initState() {
    super.initState();
    // 1. Get the hall data from the provider
    final provider = Provider.of<HallProvider>(context, listen: false);
    _targetHall = provider.getHallByTitle(widget.hallTitle);

    // 2. Initialize controllers with the existing data
    _descController = TextEditingController(text: _targetHall?.description ?? "");
    _capacityController = TextEditingController(text: _targetHall?.capacity ?? "");
    _priceController = TextEditingController(text: _targetHall?.price ?? "");
  }

  @override
  void dispose() {
    _descController.dispose();
    _capacityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    // 3. Update the data in the Provider
    Provider.of<HallProvider>(context, listen: false).updateHallDetails(
      widget.hallTitle,
      _descController.text,
      _capacityController.text,
      _priceController.text,
    );

    // 4. Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Changes Saved Successfully!")),
    );

    // 5. Return to the previous screen
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_targetHall == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text("Hall not found.")),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => context.pop(),
        ),
        title: Text(
          "Edit ${widget.hallTitle}",
          style: const TextStyle(color: Colors.black, fontFamily: 'Serif'),
        ),
        centerTitle: true,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(color: Colors.black, thickness: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Hall Name: ${widget.hallTitle}",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Serif'),
            ),
            const SizedBox(height: 30),

            _buildEditorField("Description", _descController, maxLines: 3),
            _buildEditorField("Capacity (e.g., '650 pax')", _capacityController),
            _buildEditorField("Base Price (e.g., 'RM3,000')", _priceController),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("Save Changes", style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditorField(String label, TextEditingController controller, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLines: maxLines,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}