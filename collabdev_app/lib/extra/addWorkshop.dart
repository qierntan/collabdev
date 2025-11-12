import 'package:collabdev_app/entity/workshop.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import Firestore
import 'package:flutter/material.dart';
import 'package:collabdev_app/services/ai/cloudinary_service.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class AddWorkshopPage extends StatefulWidget {
  const AddWorkshopPage({Key? key}) : super(key: key);

  @override
  State<AddWorkshopPage> createState() => _AddWorkshopPageState();
}

class _AddWorkshopPageState extends State<AddWorkshopPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _costController = TextEditingController();
  String? _selectedImagePath; // Store the selected image path

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImagePath = pickedFile.path; // Store the selected image path
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No image selected')));
    }
  }

  void _addWorkshop() async {
    if (_formKey.currentState!.validate() && _selectedImagePath != null) {
      final newWorkshop = {
        "id": "workshop_${DateTime.now().millisecondsSinceEpoch}",
        "name": _nameController.text,
        "description": _descriptionController.text,
        "date": _dateController.text,
        "location": _locationController.text,
        "qrData": "QRData_${DateTime.now().millisecondsSinceEpoch}",
        "cost": int.parse(_costController.text),
      };

      try {
        // Upload image to Cloudinary and get the URL
        final imageFile = File(_selectedImagePath!);
        final imageUrl = await CloudinaryService().uploadWorkshopImage(
          newWorkshop['id'] as String, // Use workshop ID as public_id
          imageFile,
        );
        newWorkshop['imageUrl'] = imageUrl;

        // Add workshop to Firestore
        await Workshop.addWorkshop(newWorkshop);

        // Fetch all users from Firestore
        final usersSnapshot =
            await FirebaseFirestore.instance.collection('Users').get();

        // Create an `isRead` map for all users
        final isReadMap = {for (var user in usersSnapshot.docs) user.id: false};

        // Add notification to the shared Notifications collection
        await FirebaseFirestore.instance.collection('Notifications').add({
          "isRead": isReadMap,
          "workshopName": _nameController.text,
          "description": _descriptionController.text,
          "createTime": FieldValue.serverTimestamp(),
        });

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Workshop added successfully!')),
        );

        // Clear form
        _formKey.currentState!.reset();
        _nameController.clear();
        _descriptionController.clear();
        _dateController.clear();
        _locationController.clear();
        _costController.clear();
        setState(() {
          _selectedImagePath = null;
        });
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to add workshop: $e')));
      }
    } else if (_selectedImagePath == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select an image')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Workshop')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Workshop Name'),
                  validator:
                      (value) => value!.isEmpty ? 'Please enter a name' : null,
                ),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Workshop Description',
                  ),
                  validator:
                      (value) =>
                          value!.isEmpty ? 'Please enter a description' : null,
                ),
                TextFormField(
                  controller: _dateController,
                  decoration: const InputDecoration(labelText: 'Workshop Date'),
                  validator:
                      (value) => value!.isEmpty ? 'Please enter a date' : null,
                ),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Workshop Location',
                  ),
                  validator:
                      (value) =>
                          value!.isEmpty ? 'Please enter a location' : null,
                ),
                TextFormField(
                  controller: _costController,
                  decoration: const InputDecoration(labelText: 'Workshop Cost'),
                  validator:
                      (value) => value!.isEmpty ? 'Please enter a cost' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: _pickImage,
                      child: const Text('Select Image'),
                    ),
                    const SizedBox(width: 16),
                    if (_selectedImagePath != null)
                      Expanded(
                        child: Text(
                          _selectedImagePath!,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _addWorkshop,
                  child: const Text('Add Workshop'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
