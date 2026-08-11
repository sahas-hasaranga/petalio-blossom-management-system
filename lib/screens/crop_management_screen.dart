import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/utils/snackbar_utils.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class CropManagementScreen extends StatefulWidget {
  const CropManagementScreen({super.key});

  @override
  State<CropManagementScreen> createState() => _CropManagementScreenState();
}

class _CropManagementScreenState extends State<CropManagementScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedSort = 'Newest';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = ['All', 'Flowers', 'Shrubs', 'Trees', 'Vegetables', 'Other'];
  final List<String> _sortOptions = ['Newest', 'Oldest', 'Name (A-Z)', 'Name (Z-A)'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddCropModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: const AddCropForm(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = Provider.of<AuthProvider>(context).userModel?.role;
    if (role != 'Admin' && role != 'Farm Manager') {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: const Center(child: Text('You do not have permission to access Crop Management.')),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Crop Management'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search crops by name...',
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.95),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.toLowerCase();
                      });
                    },
                  ),
                ),
              ),
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final isSelected = _selectedCategory == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: FilterChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = category;
                          });
                        },
                        selectedColor: Theme.of(context).primaryColor,
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                        backgroundColor: Colors.white.withOpacity(0.9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide.none,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('Sort by: ', style: TextStyle(color: Colors.white.withOpacity(0.9), fontWeight: FontWeight.bold)),
                    DropdownButton<String>(
                      value: _selectedSort,
                      dropdownColor: Theme.of(context).cardTheme.color,
                      style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
                      icon: const Icon(Icons.sort, color: Colors.white),
                      underline: const SizedBox(),
                      items: _sortOptions.map((String option) {
                        return DropdownMenuItem<String>(
                          value: option,
                          child: Text(option),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedSort = newValue;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _firestore
                      .collection('crops')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white));
                    }

                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.white)));
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Text(
                          'No crops found.\nTap + to add a new crop.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: Colors.white70),
                        ),
                      );
                    }

                    final filteredDocs = snapshot.data!.docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final name = (data['flowerName'] ?? '').toString().toLowerCase();
                      final type = (data['cropType'] ?? '').toString();
                      
                      final matchesSearch = name.contains(_searchQuery);
                      final matchesCategory = _selectedCategory == 'All' || type == _selectedCategory;
                      
                      return matchesSearch && matchesCategory;
                    }).toList();

                    // Apply in-memory sorting
                    filteredDocs.sort((a, b) {
                      final dataA = a.data() as Map<String, dynamic>;
                      final dataB = b.data() as Map<String, dynamic>;
                      
                      if (_selectedSort == 'Name (A-Z)') {
                        final nameA = (dataA['flowerName'] ?? '').toString().toLowerCase();
                        final nameB = (dataB['flowerName'] ?? '').toString().toLowerCase();
                        return nameA.compareTo(nameB);
                      } else if (_selectedSort == 'Name (Z-A)') {
                        final nameA = (dataA['flowerName'] ?? '').toString().toLowerCase();
                        final nameB = (dataB['flowerName'] ?? '').toString().toLowerCase();
                        return nameB.compareTo(nameA);
                      } else if (_selectedSort == 'Oldest') {
                        final timeA = dataA['createdAt'] as Timestamp?;
                        final timeB = dataB['createdAt'] as Timestamp?;
                        if (timeA == null) return 1;
                        if (timeB == null) return -1;
                        return timeA.compareTo(timeB);
                      } else { // Newest
                        final timeA = dataA['createdAt'] as Timestamp?;
                        final timeB = dataB['createdAt'] as Timestamp?;
                        if (timeA == null) return 1;
                        if (timeB == null) return -1;
                        return timeB.compareTo(timeA);
                      }
                    });

                    if (filteredDocs.isEmpty) {
                      return const Center(
                        child: Text(
                          'No crops match your filters.',
                          style: TextStyle(fontSize: 16, color: Colors.white70),
                        ),
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.75,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: filteredDocs.length,
                      itemBuilder: (context, index) {
                        final crop = filteredDocs[index].data() as Map<String, dynamic>;
                        final flowerName = crop['flowerName'] ?? 'Unknown';
                        final plantingDate = (crop['plantingDate'] as Timestamp?)?.toDate();
                        final imageUrl = crop['imageUrl'] as String?;
                        final cropType = crop['cropType'] as String? ?? 'Unknown Type';

                        return Card(
                          margin: EdgeInsets.zero,
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                flex: 4,
                                child: Container(
                                  color: Colors.grey[200],
                                  child: imageUrl != null && imageUrl.isNotEmpty
                                      ? Image.network(
                                          imageUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) => Icon(
                                            Icons.image_not_supported,
                                            color: Colors.grey[400],
                                          ),
                                        )
                                      : Center(
                                          child: Icon(
                                            Icons.local_florist,
                                            color: Theme.of(context).primaryColor.withOpacity(0.5),
                                            size: 48,
                                          ),
                                        ),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            flowerName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            cropType,
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Planted: ${plantingDate != null ? DateFormat('MMM d').format(plantingDate) : 'N/A'}',
                                          style: TextStyle(
                                            color: Theme.of(context).primaryColor,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCropModal(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class AddCropForm extends StatefulWidget {
  const AddCropForm({super.key});

  @override
  State<AddCropForm> createState() => _AddCropFormState();
}

class _AddCropFormState extends State<AddCropForm> {
  final _formKey = GlobalKey<FormState>();
  final _flowerNameController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _plantingDate;
  DateTime? _harvestDate;
  String? _selectedCropType;
  File? _imageFile;
  bool _isLoading = false;

  final List<String> _cropTypes = ['Flowers', 'Shrubs', 'Trees', 'Vegetables', 'Other'];

  @override
  void dispose() {
    _flowerNameController.dispose();
    _notesController.dispose();
    super.dispose();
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

  Future<void> _selectDate(BuildContext context, bool isPlantingDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: Theme.of(context).primaryColor),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isPlantingDate) {
          _plantingDate = picked;
        } else {
          _harvestDate = picked;
        }
      });
    }
  }

  Future<void> _saveCrop() async {
    if (_formKey.currentState!.validate()) {
      if (_plantingDate == null || _harvestDate == null) {
        SnackBarUtils.showError(context, 'Please select both dates');
        return;
      }
      if (_selectedCropType == null) {
        SnackBarUtils.showError(context, 'Please select a crop type');
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        String? imageUrl;
        if (_imageFile != null) {
          final storageRef = FirebaseStorage.instance
              .ref()
              .child('crop_images/${DateTime.now().millisecondsSinceEpoch}.jpg');
          final uploadTask = await storageRef.putFile(_imageFile!);
          imageUrl = await uploadTask.ref.getDownloadURL();
        }

        await FirebaseFirestore.instance.collection('crops').add({
          'flowerName': _flowerNameController.text.trim(),
          'cropType': _selectedCropType,
          'notes': _notesController.text.trim(),
          'imageUrl': imageUrl,
          'plantingDate': Timestamp.fromDate(_plantingDate!),
          'harvestDate': Timestamp.fromDate(_harvestDate!),
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (mounted) {
          SnackBarUtils.showSuccess(context, 'Crop added successfully');
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          SnackBarUtils.showError(context, 'Failed to add crop: $e');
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
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add New Crop',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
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
                            Text('Tap to upload image', style: TextStyle(color: Colors.grey[600])),
                          ],
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _flowerNameController,
                decoration: const InputDecoration(
                  labelText: 'Crop Name',
                  prefixIcon: Icon(Icons.local_florist),
                ),
                validator: (value) => value == null || value.trim().isEmpty ? 'Please enter the crop name' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Crop Type',
                  prefixIcon: Icon(Icons.category),
                ),
                value: _selectedCropType,
                items: _cropTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                onChanged: (val) => setState(() => _selectedCropType = val),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(context, true),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Planting Date',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(_plantingDate == null ? 'Select Date' : DateFormat('MMM d, yyyy').format(_plantingDate!)),
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(context, false),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Expected Harvest Date',
                    prefixIcon: Icon(Icons.calendar_month),
                  ),
                  child: Text(_harvestDate == null ? 'Select Date' : DateFormat('MMM d, yyyy').format(_harvestDate!)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  prefixIcon: Icon(Icons.note),
                ),
              ),
              const SizedBox(height: 24),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _saveCrop,
                      child: const Text('Save Crop'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

