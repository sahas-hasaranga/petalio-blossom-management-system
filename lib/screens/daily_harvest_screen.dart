import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/utils/snackbar_utils.dart';

class DailyHarvestScreen extends StatefulWidget {
  const DailyHarvestScreen({super.key});

  @override
  State<DailyHarvestScreen> createState() => _DailyHarvestScreenState();
}

class _DailyHarvestScreenState extends State<DailyHarvestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  String? _selectedCropName;
  File? _imageFile;
  bool _isLoading = false;

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _clearForm() {
    _quantityController.clear();
    setState(() {
      _selectedCropName = null;
      _imageFile = null;
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _submitHarvest() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedCropName == null) {
        SnackBarUtils.showError(context, 'Please select a crop');
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final userModel = authProvider.userModel;

        if (userModel == null) {
          throw Exception('User is not authenticated.');
        }

        String? imageUrl;
        if (_imageFile != null) {
          final storageRef = FirebaseStorage.instance
              .ref()
              .child('harvest_images/${DateTime.now().millisecondsSinceEpoch}.jpg');
          final uploadTask = await storageRef.putFile(_imageFile!);
          imageUrl = await uploadTask.ref.getDownloadURL();
        }

        final quantity = int.tryParse(_quantityController.text.trim()) ?? 0;

        await FirebaseFirestore.instance.collection('harvests').add({
          'cropName': _selectedCropName,
          'quantity': quantity,
          'imageUrl': imageUrl,
          'timestamp': FieldValue.serverTimestamp(),
          'workerUid': userModel.uid,
          'workerEmail': userModel.email,
        });

        if (mounted) {
          SnackBarUtils.showSuccess(context, 'Harvest logged successfully');
          _clearForm();
        }
      } catch (e) {
        if (mounted) {
          SnackBarUtils.showError(context, 'Failed to log harvest: $e');
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = Provider.of<AuthProvider>(context).userModel?.role;
    if (role != 'Admin' && role != 'Farm Manager' && role != 'Worker') {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: const Center(child: Text('You do not have permission to access Harvest logging.')),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Log Daily Harvest'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Theme.of(context).primaryColor.withOpacity(0.8), const Color(0xFFA5D6A7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Card(
              color: Colors.white.withOpacity(0.95),
              elevation: 12,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.eco,
                        size: 64,
                        color: Color(0xFF2E7D32),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Harvest Details',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontSize: 28,
                              color: const Color(0xFF2E7D32),
                            ),
                      ),
                      const SizedBox(height: 32),
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          height: 150,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(16),
                            image: _imageFile != null
                                ? DecorationImage(image: FileImage(_imageFile!), fit: BoxFit.cover)
                                : null,
                          ),
                          child: _imageFile == null
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo, size: 40, color: Colors.grey[600]),
                                    const SizedBox(height: 8),
                                    Text('Upload Sample Image', style: TextStyle(color: Colors.grey[600])),
                                  ],
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 24),
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('crops')
                            .orderBy('flowerName')
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          }

                          if (snapshot.hasError) {
                            return Text('Error loading crops: ${snapshot.error}');
                          }

                          List<DropdownMenuItem<String>> cropItems = [];
                          if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                            final docs = snapshot.data!.docs;
                            final Set<String> uniqueCropNames = {};
                            for (var doc in docs) {
                              final data = doc.data() as Map<String, dynamic>;
                              final name = data['flowerName'] as String?;
                              if (name != null && name.isNotEmpty) {
                                uniqueCropNames.add(name);
                              }
                            }

                            cropItems = uniqueCropNames.map((name) {
                              return DropdownMenuItem<String>(
                                value: name,
                                child: Text(name),
                              );
                            }).toList();
                          }

                          return DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: 'Crop Name',
                              prefixIcon: Icon(Icons.local_florist),
                            ),
                            value: _selectedCropName,
                            items: cropItems,
                            onChanged: (value) {
                              setState(() {
                                _selectedCropName = value;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please select a crop';
                              }
                              return null;
                            },
                            hint: const Text('Select a crop'),
                            isExpanded: true,
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _quantityController,
                        decoration: const InputDecoration(
                          labelText: 'Quantity (Stems/Blooms)',
                          prefixIcon: Icon(Icons.format_list_numbered),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter the quantity';
                          }
                          if (int.tryParse(value.trim()) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 32),
                      _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton(
                              onPressed: _submitHarvest,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Text(
                                'Submit Harvest',
                                style: TextStyle(fontSize: 18),
                              ),
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

