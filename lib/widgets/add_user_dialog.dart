import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../models/user_model.dart';
import '../viewmodels/user_viewmodel.dart';

class AddUserDialog extends StatefulWidget {
  const AddUserDialog({super.key});

  @override
  State<AddUserDialog> createState() =>
      _AddUserDialogState();
}

class _AddUserDialogState extends State<AddUserDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _ageController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  Uint8List? _selectedImage;

  // Select image from gallery
  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 300,
        maxHeight: 300,
        imageQuality: 60,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      if (bytes.length > 150 * 1024) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please select a smaller image',
            ),
          ),
        );
        return;
      }

      setState(() {
        _selectedImage = bytes;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to select image'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  // Save user to Firestore
  Future<void> _saveUser() async {
    if (!_formKey.currentState!.validate()) return;

    final user = UserModel(
      id: '',
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      image: _selectedImage != null
          ? base64Encode(_selectedImage!)
          : '',
    );

    final viewModel = context.read<UserViewModel>();

    final success = await viewModel.addUser(user);

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            viewModel.errorMessage ??
                'Failed to add user',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<UserViewModel>();

    return AlertDialog(
      backgroundColor: Colors.white,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),

      title: const Text(
        'Add A New User',
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.bold,
        ),
      ),

      content: SizedBox(
        width: 320,

        child: SingleChildScrollView(
          child: Form(
            key: _formKey,

            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                // Profile image selection
                Center(
                  child: GestureDetector(
                    onTap: viewModel.isSaving
                        ? null
                        : _pickImage,

                    child: CircleAvatar(
                      radius: 42,
                      backgroundColor:
                          const Color(0xFFECECEC),

                      backgroundImage:
                          _selectedImage != null
                              ? MemoryImage(
                                  _selectedImage!,
                                )
                              : null,

                      child: _selectedImage == null
                          ? const Icon(
                              Icons.camera_alt_outlined,
                              size: 32,
                              color: Colors.grey,
                            )
                          : null,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Name field
                const Text('Name'),

                const SizedBox(height: 6),

                TextFormField(
                  controller: _nameController,
                  enabled: !viewModel.isSaving,

                  decoration: const InputDecoration(
                    hintText: 'Enter Name',
                    border: OutlineInputBorder(),
                  ),

                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter name';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),

                // Phone number field
                const Text('Phone Number'),

                const SizedBox(height: 6),

                TextFormField(
                  controller: _phoneController,
                  enabled: !viewModel.isSaving,
                  keyboardType: TextInputType.phone,

                  decoration: const InputDecoration(
                    hintText: 'Enter Phone Number',
                    border: OutlineInputBorder(),
                  ),

                  validator: (value) {
                    if (value == null ||
                        !RegExp(r'^[0-9]{10}$')
                            .hasMatch(value.trim())) {
                      return 'Enter a valid 10-digit number';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),

                // Age field
                const Text('Age'),

                const SizedBox(height: 6),

                TextFormField(
                  controller: _ageController,
                  enabled: !viewModel.isSaving,
                  keyboardType: TextInputType.number,

                  decoration: const InputDecoration(
                    hintText: 'Enter Age',
                    border: OutlineInputBorder(),
                  ),

                  validator: (value) {
                    final age = int.tryParse(
                      value?.trim() ?? '',
                    );

                    if (age == null ||
                        age < 1 ||
                        age > 120) {
                      return 'Enter a valid age';
                    }

                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),

      actions: [
        Row(
          children: [
            // Cancel button
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade300,
                  foregroundColor: Colors.black,
                ),

                onPressed: viewModel.isSaving
                    ? null
                    : () => Navigator.of(context).pop(),

                child: const Text('Cancel'),
              ),
            ),

            const SizedBox(width: 12),

            // Save button
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                ),

                onPressed: viewModel.isSaving
                    ? null
                    : _saveUser,

                child: viewModel.isSaving
                    ? const SizedBox(
                        height: 18,
                        width: 18,

                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Save'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}