import 'package:flutter/material.dart';
import 'package:zenverse/util/appstyles.dart';
import 'package:zenverse/util/cloudinary_service.dart';
import 'package:zenverse/features/user_management/data/event_repository.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class PostEventScreen extends StatefulWidget {
  final String? eventId; // null -> create, id -> edit
  final Map<String, dynamic>? initialData;
  const PostEventScreen({super.key, this.eventId, this.initialData});

  @override
  State<PostEventScreen> createState() => _PostEventScreenState();
}

class _PostEventScreenState extends State<PostEventScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _festNameController = TextEditingController();
  final TextEditingController _festYearController = TextEditingController();
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _themeController = TextEditingController();
  final TextEditingController _venueController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _regFeeController = TextEditingController();
  final TextEditingController _regLinkController = TextEditingController();
  final TextEditingController _orgNameController = TextEditingController();
  final TextEditingController _orgEmailController = TextEditingController();
  final TextEditingController _phoneInputController = TextEditingController();
  final TextEditingController _otherLinkController = TextEditingController();

  // Image picker
  String? _selectedPosterPath;
  bool _isSubmitting = false;
  
  // Repository
  final EventRepository _eventRepository = EventRepository();

  // Focus node and key for 'Fest Name' to ensure it scrolls into view when focused
  final FocusNode _festFocus = FocusNode();
  final GlobalKey _festFieldKey = GlobalKey();

  // Dropdown selected values
  String? _selectedType;
  String? _selectedMode;
  String? _selectedCertificate;

  // Dates
  DateTime? _startDate;
  DateTime? _endDate;

  // Lists
  final List<String> _departments = const [
    'CSE', 'ECE', 'EEE', 'ME', 'CE', 'IT', 'MBA', 'MCA', 'BIO', 'ARCH'
  ];
  final List<String> _selectedDepartments = <String>[];
  final List<String> _orgPhones = <String>[];
  final List<String> _otherLinks = <String>[];

  // Enums
  final List<String> _eventTypes = const ['Symposium',
    'Technical', 'Cultural', 'Hackathon', 'Workshop', 'Seminar', 'Competition', 'Sports', 'Other'
  ];
  final List<String> _eventModes = const ['Online', 'Offline', 'Mixed'];
  final List<String> _certificateOptions = const ['Not Provided', 'Winners', 'All Participants'];

  @override
  void dispose() {
    _festNameController.dispose();
    _festYearController.dispose();
    _captionController.dispose();
    _themeController.dispose();
    _venueController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _descriptionController.dispose();
    _regFeeController.dispose();
    _regLinkController.dispose();
    _orgNameController.dispose();
    _orgEmailController.dispose();
    _phoneInputController.dispose();
    _otherLinkController.dispose();
    _festFocus.removeListener(_onFestFocusChange);
    _festFocus.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _festFocus.addListener(_onFestFocusChange);
    // Prefill when editing
    if (widget.eventId != null && widget.initialData != null) {
      final d = widget.initialData!;
      _festNameController.text = (d['festName'] ?? '').toString();
      _festYearController.text = (d['festYear']?.toString() ?? '');
      _captionController.text = (d['caption'] ?? '').toString();
      _themeController.text = (d['theme'] ?? '').toString();
      _venueController.text = (d['venue'] ?? '').toString();
      _cityController.text = (d['city'] ?? '').toString();
      _stateController.text = (d['state'] ?? '').toString();
      _countryController.text = (d['country'] ?? '').toString();
      _descriptionController.text = (d['description'] ?? '').toString();
      _regFeeController.text = (d['regFee']?.toString() ?? '0');
      _regLinkController.text = (d['regLink'] ?? '').toString();
      _orgNameController.text = (d['orgName'] ?? '').toString();
      _orgEmailController.text = (d['orgEmail'] ?? '').toString();
      final List<dynamic> phones = (d['orgPhone'] as List<dynamic>? ?? <dynamic>[]);
      _orgPhones.addAll(phones.map((e) => e.toString()));
      final List<dynamic> other = (d['otherLinks'] as List<dynamic>? ?? <dynamic>[]);
      _otherLinks.addAll(other.map((e) => e.toString()));
      final List<dynamic> deps = (d['departments'] as List<dynamic>? ?? <dynamic>[]);
      _selectedDepartments.addAll(deps.map((e) => e.toString()));
      _selectedType = d['type']?.toString();
      _selectedMode = d['mode']?.toString();
      _selectedCertificate = d['isCertificate']?.toString();
      final String? start = d['startDate']?.toString();
      final String? end = d['endDate']?.toString();
      if (start != null && start.isNotEmpty) {
        final String iso = start.contains('T') ? start.split('T').first : start;
        try { _startDate = DateTime.parse(iso); } catch (_) {}
      }
      if (end != null && end.isNotEmpty) {
        final String iso = end.contains('T') ? end.split('T').first : end;
        try { _endDate = DateTime.parse(iso); } catch (_) {}
      }
    }
  }

  void _onFestFocusChange() {
    if (_festFocus.hasFocus) {
      final BuildContext? ctx = _festFieldKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(ctx,
            duration: const Duration(milliseconds: 300), alignment: 0.12);
      }
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select date';
    final String mm = date.month.toString().padLeft(2, '0');
    final String dd = date.day.toString().padLeft(2, '0');
    return '${date.year}-$mm-$dd';
  }

  Future<void> _pickDate({required bool isStart}) async {
    final DateTime now = DateTime.now();
    final DateTime firstDate = DateTime(now.year - 1);
    final DateTime lastDate = DateTime(now.year + 5);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? (_startDate ?? now) : (_endDate ?? _startDate ?? now),
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = _startDate;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  InputDecoration _inputDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      border: const OutlineInputBorder(),
    );
  }

  String? _requiredValidator(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.arrow_back,
                      color: Appstyles.mainBlue,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    widget.eventId == null ? 'Post New Event' : 'Edit Event',
                    style: Appstyles.headingTextStyle.copyWith(
                      color: Appstyles.mainBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
        const SizedBox(height: 24),
              Text(
                widget.eventId == null ? 'Create New Event' : 'Update Event',
                style: Appstyles.titleTextStyle.copyWith(
                  color: Appstyles.mainGreen,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Share your event with the community!',
                style: Appstyles.normalTextStyle.copyWith(
                  color: Colors.grey[600],
                ),
              ),
      ],
    );
  }

  void _addToList(TextEditingController controller, List<String> target) {
    final String value = controller.text.trim();
    if (value.isEmpty) return;
    setState(() {
      target.add(value);
      controller.clear();
    });
  }

  void _removeFromList(int index, List<String> target) {
    setState(() {
      target.removeAt(index);
    });
  }

  void _toggleDepartment(String dept) {
    setState(() {
      if (_selectedDepartments.contains(dept)) {
        _selectedDepartments.remove(dept);
      } else {
        _selectedDepartments.add(dept);
      }
    });
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    
    if (image != null) {
      setState(() {
        _selectedPosterPath = image.path;
      });
    }
  }

  Widget _buildPosterPlaceholder() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Event Poster',
          style: Appstyles.titleTextStyle.copyWith(
            color: Appstyles.mainGreen,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(
                color: _selectedPosterPath != null ? Appstyles.mainGreen : Colors.grey[400]!,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[50],
            ),
            child: _selectedPosterPath != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      File(_selectedPosterPath!),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 200,
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap to add event poster',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Recommended size: 1024x1024',
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        if (_selectedPosterPath != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Poster selected',
                  style: TextStyle(
                    color: Appstyles.mainGreen,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedPosterPath = null;
                  });
                },
                icon: const Icon(Icons.delete_outline, size: 16),
                label: const Text('Remove'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _submit() async {
    final BuildContext currentContext = context;
    
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(currentContext).showSnackBar(
        const SnackBar(content: Text('Please select start and end dates')),
      );
      return;
    }
    if (_selectedType == null || _selectedMode == null || _selectedCertificate == null) {
      ScaffoldMessenger.of(currentContext).showSnackBar(
        const SnackBar(content: Text('Please select Type, Mode and Certificate option')),
      );
      return;
    }
    if (_selectedDepartments.isEmpty) {
      ScaffoldMessenger.of(currentContext).showSnackBar(
        const SnackBar(content: Text('Please select at least one Department')),
      );
      return;
    }
    if (_orgPhones.isEmpty) {
      ScaffoldMessenger.of(currentContext).showSnackBar(
        const SnackBar(content: Text('Please add at least one Organization Phone number')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      String? imageUrl;
      String? imageDeleteToken;
      String? imagePublicId;
      
      // Cloudinary uses unsigned preset; no pre-checks required
      
      // Upload image if selected
      if (_selectedPosterPath != null) {
        final File imageFile = File(_selectedPosterPath!);
        if (await imageFile.exists()) {
          // Show loading dialog for image upload
          if (mounted) {
            showDialog(
              context: currentContext,
              barrierDismissible: false,
              builder: (BuildContext context) {
                return const AlertDialog(
                  content: Row(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(width: 16),
                      Text('Uploading image...'),
                    ],
                  ),
                );
              },
            );
          }

          // Upload to Cloudinary (unsigned preset)
          print('Uploading image to Cloudinary...');
          final Map<String, String>? uploaded = await CloudinaryService.uploadImage(imageFile);
          imageUrl = uploaded?['url'];
          imageDeleteToken = uploaded?['deleteToken'];
          imagePublicId = uploaded?['publicId'];

          if (imageUrl == null) {
            throw Exception('Failed to upload image to Cloudinary');
          }
          
          // Close loading dialog
          if (mounted) {
            Navigator.of(currentContext).pop();
          }
        }
      }

      // Prepare event data
      final Map<String, dynamic> eventData = <String, dynamic>{
        'festName': _festNameController.text.trim(),
        'festYear': int.tryParse(_festYearController.text.trim()),
        'caption': _captionController.text.trim(),
        'theme': _themeController.text.trim(),
        'type': _selectedType,
        'mode': _selectedMode,
        'posterUrl': imageUrl, // Use the uploaded image URL
        'venue': _venueController.text.trim(),
        'city': _cityController.text.trim(),
        'state': _stateController.text.trim(),
        'country': _countryController.text.trim(),
        'startDate': _startDate?.toIso8601String(),
        'endDate': _endDate?.toIso8601String(),
        'description': _descriptionController.text.trim(),
        'departments': _selectedDepartments,
        'isCertificate': _selectedCertificate,
        'regFee': double.tryParse(_regFeeController.text.trim()) ?? 0.0,
        'regLink': _regLinkController.text.trim(),
        'orgName': _orgNameController.text.trim(),
        'orgEmail': _orgEmailController.text.trim(),
        'orgPhone': _orgPhones,
        'otherLinks': _otherLinks,
        if (imageDeleteToken != null) 'posterDeleteToken': imageDeleteToken,
        if (imagePublicId != null) 'posterPublicId': imagePublicId,
      };

      if (widget.eventId == null) {
        final String? eventId = await _eventRepository.saveEvent(eventData);
        if (eventId != null && mounted) {
          ScaffoldMessenger.of(currentContext).showSnackBar(
            SnackBar(
              content: Text('Event created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(currentContext).pop();
        } else if (eventId == null) {
          throw Exception('Failed to save event');
        }
      } else {
        // Editing existing: if no new image selected, keep previous URL
        if (imageUrl == null) {
          final String prev = (widget.initialData?['posterUrl']?.toString() ?? '');
          if (prev.isNotEmpty) {
            eventData['posterUrl'] = prev;
          }
          final String prevTok = (widget.initialData?['posterDeleteToken']?.toString() ?? '');
          if (prevTok.isNotEmpty) {
            eventData['posterDeleteToken'] = prevTok;
          }
          final String prevPid = (widget.initialData?['posterPublicId']?.toString() ?? '');
          if (prevPid.isNotEmpty) {
            eventData['posterPublicId'] = prevPid;
          }
        }
        final bool ok = await _eventRepository.updateEvent(widget.eventId!, eventData);
        if (!ok) throw Exception('Failed to update event');
        if (mounted) {
          ScaffoldMessenger.of(currentContext).showSnackBar(
            SnackBar(
              content: Text('Event updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(currentContext).pop();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(currentContext).showSnackBar(
          SnackBar(
            content: Text('Error creating event: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                  // Ensure the scroll view adds bottom padding when the keyboard appears
                  padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 16),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                        // Basic Details
                        const SizedBox(height: 4),
                        TextFormField(
                          key: _festFieldKey,
                          focusNode: _festFocus,
                          controller: _festNameController,
                          decoration: _inputDecoration('Fest Name'),
                          validator: (v) => _requiredValidator(v, label: 'Fest Name'),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _festYearController,
                          decoration: _inputDecoration('Fest Year', hint: 'e.g.,2025'),
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Fest Year is required';
                            final int? year = int.tryParse(v.trim());
                            if (year == null || year < 1900 || year > 2100) return 'Enter a valid year';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _captionController,
                          decoration: _inputDecoration('Caption'),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _themeController,
                          decoration: _inputDecoration('Theme'),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _selectedType,
                          items: _eventTypes
                              .map((e) => DropdownMenuItem<String>(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) => setState(() => _selectedType = v),
                          decoration: _inputDecoration('Type'),
                          validator: (v) => v == null ? 'Type is required' : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _selectedMode,
                          items: _eventModes
                              .map((e) => DropdownMenuItem<String>(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) => setState(() => _selectedMode = v),
                          decoration: _inputDecoration('Mode'),
                          validator: (v) => v == null ? 'Mode is required' : null,
                        ),

                        const SizedBox(height: 16),
                        // Event Poster
                        _buildPosterPlaceholder(),

                        const SizedBox(height: 16),
                        // Location
                      Text(
                          'Location',
                          style: Appstyles.titleTextStyle.copyWith(
                            color: Appstyles.mainGreen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _venueController,
                          decoration: _inputDecoration('Venue'),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _cityController,
                          decoration: _inputDecoration('City'),
                          validator: (v) => _requiredValidator(v, label: 'City'),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _stateController,
                          decoration: _inputDecoration('State'),
                          validator: (v) => _requiredValidator(v, label: 'State'),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _countryController,
                          decoration: _inputDecoration('Country'),
                          validator: (v) => _requiredValidator(v, label: 'Country'),
                        ),

                        const SizedBox(height: 16),
                        // Schedule
                        Text(
                          'Schedule',
                          style: Appstyles.titleTextStyle.copyWith(
                            color: Appstyles.mainGreen,
                          )
                      ),
                      const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => _pickDate(isStart: true),
                                child: InputDecorator(
                                  decoration: _inputDecoration('Start Date'),
                                  child: Text(_formatDate(_startDate)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: InkWell(
                                onTap: () => _pickDate(isStart: false),
                                child: InputDecorator(
                                  decoration: _inputDecoration('End Date'),
                                  child: Text(_formatDate(_endDate)),
                                ),
                        ),
                      ),
                    ],
                        ),

                        const SizedBox(height: 16),
                        // Description
                        TextFormField(
                          controller: _descriptionController,
                          decoration: _inputDecoration('Description'),
                          maxLines: 4,
                          validator: (v) => _requiredValidator(v, label: 'Description'),
                        ),

                        const SizedBox(height: 16),
                        // Departments multi-select
                        Text(
                          'Departments',
                          style: Appstyles.titleTextStyle.copyWith(
                            color: Appstyles.mainGreen,
                          )
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: _departments.map((dept) {
                            final bool selected = _selectedDepartments.contains(dept);
                            return FilterChip(
                              label: Text(dept),
                              selected: selected,
                              onSelected: (_) => _toggleDepartment(dept),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedCertificate,
                          items: _certificateOptions
                              .map((e) => DropdownMenuItem<String>(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) => setState(() => _selectedCertificate = v),
                          decoration: _inputDecoration('Certificate'),
                          validator: (v) => v == null ? 'Certificate option is required' : null,
                        ),

                        const SizedBox(height: 16),
                        // Registration
                        Text(
                          'Registration',
                          style: Appstyles.titleTextStyle.copyWith(
                            color: Appstyles.mainGreen,
                          )
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _regFeeController,
                          decoration: _inputDecoration('Registration Fee', hint: '0 for free'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Registration Fee is required';
                            final double? fee = double.tryParse(v);
                            if (fee == null || fee < 0) return 'Enter a valid fee';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _regLinkController,
                          decoration: _inputDecoration('Registration Link'),
                        ),

                        const SizedBox(height: 16),
                        // Other Links multi-entry
                        Text(
                          'Other Links',
                          style: Appstyles.titleTextStyle.copyWith(
                            color: Appstyles.mainGreen,
                          )
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _otherLinkController,
                                decoration: _inputDecoration('Add link (https://...)'),
                                keyboardType: TextInputType.url,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () => _addToList(_otherLinkController, _otherLinks),
                              child: const Text('Add'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (int i = 0; i < _otherLinks.length; i++)
                              Chip(
                                label: Text(_otherLinks[i]),
                                onDeleted: () => _removeFromList(i, _otherLinks),
                              ),
                          ],
                        ),

                        const SizedBox(height: 16),
                        // Organizers
                        Text(
                          'Organizer Details',
                          style: Appstyles.titleTextStyle.copyWith(
                            color: Appstyles.mainGreen,
                          )
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _orgNameController,
                          decoration: _inputDecoration('Organization / Club Name'),
                          validator: (v) => _requiredValidator(v, label: 'Organization Name'),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _orgEmailController,
                          decoration: _inputDecoration('Organization Email'),
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Email is required';
                            final bool ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
                            return ok ? null : 'Enter a valid email';
                          },
                        ),
                        const SizedBox(height: 12),
                        // Multiple phone numbers
                        Text(
                          'Organization Phones',
                          style: Appstyles.titleTextStyle.copyWith(
                            color: Appstyles.mainGreen,
                          )
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _phoneInputController,
                                decoration: _inputDecoration('Add phone number'),
                                keyboardType: TextInputType.phone,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () => _addToList(_phoneInputController, _orgPhones),
                              child: const Text('Add'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (int i = 0; i < _orgPhones.length; i++)
                              Chip(
                                label: Text(_orgPhones[i]),
                                onDeleted: () => _removeFromList(i, _orgPhones),
                              ),
                          ],
                        ),

                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            height: 50,
            width: double.infinity,
            child: ElevatedButton(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(Appstyles.mainBlue),
                foregroundColor: WidgetStateProperty.all(Colors.white),
              ),
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text('Creating Event...'),
                      ],
                    )
                  : const Text('Submit Event'),
            ),
          ),
        ),
      ),
    );
  }
}
