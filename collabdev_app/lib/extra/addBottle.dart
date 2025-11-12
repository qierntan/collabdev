import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collabdev_app/services/ai/cloudinary_service.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class AddBottlePage extends StatefulWidget {
  const AddBottlePage({Key? key}) : super(key: key);

  @override
  State<AddBottlePage> createState() => _AddBottlePageState();
}

class _AddBottlePageState extends State<AddBottlePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _costController = TextEditingController();
  String? _selectedImagePath;
  String? _selectedIconPath;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImagePath = pickedFile.path;
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No image selected')));
    }
  }

  Future<void> _pickIcon() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedIconPath = pickedFile.path;
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No icon selected')));
    }
  }

  void _addBottle() async {
    if (_formKey.currentState!.validate() &&
        _selectedImagePath != null &&
        _selectedIconPath != null) {
      final newBottle = {
        "id": "bottle_${DateTime.now().millisecondsSinceEpoch}",
        "iconId": "icon_${DateTime.now().millisecondsSinceEpoch}",
        "name": _nameController.text,
        "cost": int.parse(_costController.text),
      };

      try {
        // Upload image to Cloudinary
        final imageFile = File(_selectedImagePath!);
        final iconFile = File(_selectedIconPath!);

        final imageUrl = await CloudinaryService().uploadBottleImage(
          newBottle['id']! as String,
          imageFile,
        );

        final iconUrl = await CloudinaryService().uploadBottleIcon(
          newBottle['iconId']! as String,
          iconFile,
        );

        // Add image and icon URLs to the bottle data
        newBottle['imageUrl'] = imageUrl;
        newBottle['iconUrl'] = iconUrl;

        // Add bottle to Firestore
        await FirebaseFirestore.instance
            .collection('Bottles')
            .doc(newBottle['id'] as String?)
            .set(newBottle);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bottle added successfully!')),
        );

        _formKey.currentState!.reset();
        _nameController.clear();
        _costController.clear();
        setState(() {
          _selectedImagePath = null;
          _selectedIconPath = null;
        });
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to add bottle: $e')));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an image and icon')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Bottle')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Bottle Name'),
                  validator:
                      (value) => value!.isEmpty ? 'Please enter a name' : null,
                ),
                TextFormField(
                  controller: _costController,
                  decoration: const InputDecoration(labelText: 'Bottle Cost'),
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
                const SizedBox(height: 16),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: _pickIcon,
                      child: const Text('Select Icon'),
                    ),
                    const SizedBox(width: 16),
                    if (_selectedIconPath != null)
                      Expanded(
                        child: Text(
                          _selectedIconPath!,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _addBottle,
                  child: const Text('Add Bottle'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
