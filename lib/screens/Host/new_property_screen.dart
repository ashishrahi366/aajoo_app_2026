import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:rent_home/constants.dart';
import 'package:rent_home/controller/common_controller.dart';
import 'package:rent_home/controller/host_controller.dart';
import 'package:rent_home/controller/host_tab_provider.dart';
import 'package:rent_home/controller/new_property_controller.dart';
import 'package:rent_home/main.dart';
import 'package:rent_home/screens/Host/pick_location_screen.dart';

import '../../controller/auth_controller.dart';

class HostPropertyListingScreen extends StatefulWidget {
  @override
  _HostPropertyListingScreenState createState() =>
      _HostPropertyListingScreenState();
}

class _HostPropertyListingScreenState extends State<HostPropertyListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  List<XFile> images = [];

  // Controllers for form fields
  final TextEditingController _propertyNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _zipCodeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _exactPriceController = TextEditingController();
  final TextEditingController _minPriceController = TextEditingController();
  // Unused controllers removed
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  // New controllers for weekly and monthly pricing
  final TextEditingController _weeklyMinPriceController =
      TextEditingController();
  final TextEditingController _weeklyMaxPriceController =
      TextEditingController();
  final TextEditingController _monthlySecurityAmountController =
      TextEditingController();
  final TextEditingController _monthlyMaxPriceController =
      TextEditingController();
  final TextEditingController _monthlyMinPriceController =
      TextEditingController();

  // New controllers for additional fields
  final TextEditingController _bedsNumberController = TextEditingController();
  final TextEditingController _houseRulesController = TextEditingController();

  String? propertyType;
  String? category;
  List<String> amenities = [];
  TimeOfDay? checkInTime;
  TimeOfDay? checkOutTime;
  bool isPetFriendly = false;
  bool isSmokingAllowed = false;

  // Property documents
  XFile? fireAndSafetyNOC;
  XFile? jamaBandhiDoc;
  XFile? nocDocument;
  XFile? policeVerificationDoc;

  List<String> hotelTypes = [];
  List<String> tempSelected = [];

  // New fields for profile and cover photo
  XFile? propertyProfilePic;
  XFile? propertyCoverPhoto;
  bool termsAccepted = false;

  // Show Terms and Conditions Learn More dialog
  void _showTermsAndConditionsDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.6,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: ListView(
            controller: scrollController,
            children: [
              Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: kprimaryColor, size: 28),
                  const SizedBox(width: 8),
                  Text(
                    'Terms & Conditions',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildTermsSection('1. Property Listing Agreement'),
              _buildTermsBullet(
                  'By listing your property, you agree to provide accurate and up-to-date information.'),
              _buildTermsBullet(
                  'You confirm that you have the legal right to rent out this property.'),
              _buildTermsBullet(
                  'All photos and descriptions must be genuine and current.'),
              _buildTermsSection('2. Host Responsibilities'),
              _buildTermsBullet(
                  'Maintain property in clean and safe condition for guests.'),
              _buildTermsBullet('Respond to booking requests within 24 hours.'),
              _buildTermsBullet(
                  'Provide accurate check-in/check-out instructions.'),
              _buildTermsBullet(
                  'Honor confirmed bookings and pricing agreements.'),
              _buildTermsSection('3. Platform Commission'),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.local_offer,
                        color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Special Offer: First 5 properties are commission-free!',
                        style: TextStyle(
                          color: Colors.green[800],
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              _buildTermsBullet(
                  'Your first 5 property listings are completely commission-free.'),
              _buildTermsBullet(
                  'After 5 properties, a 12% commission applies to all confirmed bookings.'),
              _buildTermsBullet(
                  'Commission is automatically deducted from booking payments.'),
              _buildTermsBullet(
                  'No hidden charges - transparent and fair fee structure.'),
              _buildTermsBullet(
                  'Commission helps maintain platform quality and support services.'),
              _buildTermsSection('4. Property Standards'),
              _buildTermsBullet(
                  'Property must meet basic safety and hygiene standards.'),
              _buildTermsBullet(
                  'Essential amenities (water, electricity, security) must be functional.'),
              _buildTermsBullet(
                  'Property should match the category and description provided.'),
              _buildTermsSection('5. Cancellation Policy'),
              _buildTermsBullet(
                  'Hosts can set their own cancellation policies (flexible, moderate, strict).'),
              _buildTermsBullet(
                  'Frequent cancellations may result in listing penalties or removal.'),
              _buildTermsBullet(
                  'Force majeure events are handled case-by-case.'),
              _buildTermsSection('6. Guest Relations'),
              _buildTermsBullet(
                  'Treat all guests with respect and professionalism.'),
              _buildTermsBullet(
                  'Do not discriminate based on race, religion, gender, or nationality.'),
              _buildTermsBullet('Address guest concerns promptly and fairly.'),
              _buildTermsSection('7. Verification & Documentation'),
              _buildTermsBullet(
                  'Complete KYC verification is mandatory for all hosts.'),
              _buildTermsBullet(
                  'Property ownership or rental agreement documents may be required.'),
              _buildTermsBullet(
                  'Regular verification updates may be requested.'),
              _buildTermsSection('8. Liability & Insurance'),
              _buildTermsBullet(
                  'Hosts are responsible for property damage not covered by guest deposits.'),
              _buildTermsBullet(
                  'Platform recommends having property insurance coverage.'),
              _buildTermsBullet(
                  'Platform is not liable for property damage or theft.'),
              _buildTermsSection('9. Content & Privacy'),
              _buildTermsBullet(
                  'Platform can use property photos for marketing purposes.'),
              _buildTermsBullet(
                  'Guest personal information must be kept confidential.'),
              _buildTermsBullet(
                  'Reviews and ratings are public and cannot be manipulated.'),
              _buildTermsSection('10. Compliance & Penalties'),
              _buildTermsBullet(
                  'Violations may result in listing suspension or account termination.'),
              _buildTermsBullet(
                  'False information or fake reviews will result in immediate removal.'),
              _buildTermsBullet(
                  'Legal compliance with local rental laws is host\'s responsibility.'),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: kprimaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: kprimaryColor.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.handshake, color: kprimaryColor, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Agreement Summary',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: kprimaryColor,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Wrap(
                        children: [
                          const Icon(Icons.star, color: Colors.green, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'First 5 properties: 0% commission',
                            style: TextStyle(
                              color: Colors.green[800],
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(Icons.trending_up,
                              color: Colors.orange, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'After 5 properties: 12% commission',
                            style: TextStyle(
                              color: Colors.orange[800],
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'By checking the agreement box, you confirm that you have read, understood, and agree to abide by all the terms and conditions listed above. This creates a legally binding agreement between you and the platform.',
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    termsAccepted = true;
                  });
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('I Understand & Agree'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kprimaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTermsSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: kprimaryColor,
        ),
      ),
    );
  }

  Widget _buildTermsBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '• ',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  // Image picker
  Future<void> _pickImages() async {
    final pickedImages = await _picker.pickMultiImage();
    if (pickedImages.length <= 6) {
      setState(() {
        images = pickedImages;
        // Set default profile and cover photo to first two images
        if (images.length >= 2) {
          propertyProfilePic = images[0];
          propertyCoverPhoto = images[1];
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('You can select up to 6 images only.'),
      ));
    }
  }

  // Select profile or cover photo
  Future<void> _selectImage(String type) async {
    final List<XFile>? pickedImages = await _picker.pickMultiImage();
    if (pickedImages != null && pickedImages.isNotEmpty) {
      setState(() {
        if (type == 'profile') {
          propertyProfilePic =
              pickedImages[0]; // Set the first selected image as profile
        } else if (type == 'cover') {
          propertyCoverPhoto =
              pickedImages[0]; // Set the first selected image as cover
        }
      });
      images = pickedImages;
    }
  }

  // Pick property documents
  Future<void> _pickDocument(String documentType) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      setState(() {
        switch (documentType) {
          case 'fireAndSafety':
            fireAndSafetyNOC = pickedFile;
            break;
          case 'jamaBandhi':
            jamaBandhiDoc = pickedFile;
            break;
          case 'noc':
            nocDocument = pickedFile;
            break;
          case 'policeVerification':
            policeVerificationDoc = pickedFile;
            break;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$documentType document selected successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  final newPropertyController = Get.put(NewPropertyController());
  final authController = Get.find<AuthController>();

  // Save form data
  Future<void> _saveProperty() async {
    final HostController hostController = Get.put(HostController());

    if (_formKey.currentState!.validate()) {
      // Check if at least 2 images are uploaded
      if (images.length < 2) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
            content: Text(
              "Please upload at least 2 photos of your property",
              style: TextStyle(color: Colors.white),
            ),
          ),
        );
        return;
      }

      print("Images: $images");
      print("Controller Images: ${newPropertyController.image.value}");

      newPropertyController.propertyName.value = _propertyNameController.text;
      newPropertyController.propertyDescription.value =
          _descriptionController.text;
      newPropertyController.address.value = _addressController.text;
      newPropertyController.price.value = _exactPriceController.text;
      newPropertyController.minPrice.value = _minPriceController.text;
      newPropertyController.category.value = category ?? "single";
      newPropertyController.city.value = _cityController.text;
      newPropertyController.state.value = _stateController.text;
      newPropertyController.country.value = _countryController.text;
      newPropertyController.pincode.value = _zipCodeController.text;
      newPropertyController.amenities.value = amenities;
      newPropertyController.inTime.value = checkInTime?.format(context) ?? "";
      newPropertyController.outTime.value = checkOutTime?.format(context) ?? "";
      newPropertyController.contact.value = _contactController.text;
      newPropertyController.email.value = _emailController.text;
      newPropertyController.isPetAllowed.value = isPetFriendly ? 1 : 0;
      newPropertyController.isSmokingAllowed.value = isSmokingAllowed ? 1 : 0;
      newPropertyController.image.value =
          images.isNotEmpty ? images.map((e) => File(e.path)).toList() : [];
      // New fields for weekly and monthly pricing
      newPropertyController.weeklyMinPrice.value =
          _weeklyMinPriceController.text.isEmpty
              ? "0"
              : _weeklyMinPriceController.text;
      newPropertyController.weeklyMaxPrice.value =
          _weeklyMaxPriceController.text.isEmpty
              ? "0"
              : _weeklyMaxPriceController.text;
      newPropertyController.monthlySecurityAmount.value =
          _monthlySecurityAmountController.text.isEmpty
              ? "0"
              : _monthlySecurityAmountController.text;

      // New fields for sharing property
      if (category?.toLowerCase() == 'sharing') {
        newPropertyController.bedsNumber.value =
            int.tryParse(_bedsNumberController.text) ?? 0;
      }

      // House rules - process text field input and convert periods to commas
      String rulesText = _houseRulesController.text.trim();
      if (rulesText.isNotEmpty) {
        // Split by periods and clean up each rule
        List<String> processedRules = rulesText
            .split('.')
            .map((rule) => rule.trim())
            .where((rule) => rule.isNotEmpty)
            .toList();
        newPropertyController.propRule.value = processedRules.join(', ');
      } else {
        newPropertyController.propRule.value = '';
      }

      // Property documents
      if (fireAndSafetyNOC != null) {
        newPropertyController.fireAndSafetyNOC.value =
            File(fireAndSafetyNOC!.path);
      }
      if (jamaBandhiDoc != null) {
        newPropertyController.jamaBandhiDoc.value = File(jamaBandhiDoc!.path);
      }
      if (nocDocument != null) {
        newPropertyController.nocDocument.value = File(nocDocument!.path);
      }
      if (policeVerificationDoc != null) {
        newPropertyController.policeVerificationDoc.value =
            File(policeVerificationDoc!.path);
      }

      await newPropertyController.saveProperty();
      hostController.getHostProperties();
      final user = authController.userData.value;
      if (user != null) {
        hostController.getHostOngoing(user.userId);
      }
      final hostTabProvider = context.watch<HostTabProvider>();
      hostTabProvider.resetToHome();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ever(newPropertyController.latitude, (_) async {
      if (newPropertyController.latitude.value != 0.0 &&
          newPropertyController.longitude.value != 0.0) {
        try {
          // Import geocoding package in your pubspec.yaml and at the top of this file:
          // import 'package:geocoding/geocoding.dart';
          final placemarks = await placemarkFromCoordinates(
            newPropertyController.latitude.value,
            newPropertyController.longitude.value,
          );
          if (placemarks.isNotEmpty) {
            final place = placemarks.first;
            setState(() {
              _addressController.text =
                  "${place.street ?? ''}, ${place.subLocality ?? ''}".trim();
              _cityController.text = place.locality ?? '';
              _stateController.text = place.administrativeArea ?? '';
              _countryController.text = place.country ?? '';
              _zipCodeController.text = place.postalCode ?? '';
            });
          }
        } catch (e) {
          // Handle geocoding error
        }
      }
    });
  }

  @override
  void initState() {
    super.initState();
    // Default category to single
    category = 'single';
    hotelTypes = commonController.cats.value?.data.categories
            .map((e) => e.catTitle)
            .toList() ??
        [];
    hotelTypes.remove("apartment");
    hotelTypes.remove("Apartment");
    hotelTypes.add("Family");
    final user = authController.userData.value;
    _emailController.text = user?.email ?? "";
    _contactController.text = user?.phoneNumber ?? "";

    // Add listener to house rules controller for real-time preview
    _houseRulesController.addListener(() {
      setState(() {
        // This will trigger a rebuild to update the preview
      });
    });

    // Rebuild when state field changes so document section updates
    _stateController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _houseRulesController.dispose();
    super.dispose();
  }

  final CommonController commonController = Get.find<CommonController>();
  @override
  Widget build(BuildContext context) {
    print(commonController.cats.value?.toJson());
    final theme = Theme.of(context);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Property images
              _buildSectionTitle(
                  "Property Images (Minimum 2 required, up to 6)"),
              GestureDetector(
                onTap: _pickImages,
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(8.0),
                    border: Border.all(
                      color: images.length < 2 ? Colors.red : Colors.grey,
                      width: images.length < 2 ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: images.isEmpty
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.add_a_photo, size: 40),
                              const SizedBox(height: 8),
                              Text(
                                "Tap to add photos",
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: images.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: EdgeInsets.all(4.0),
                                child: Stack(
                                  children: [
                                    Image.file(
                                      File(images[index].path),
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                    ),
                                    Positioned(
                                      top: 0,
                                      right: 0,
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            images.removeAt(index);
                                          });
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Icon(
                                            Icons.close,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ),
              if (images.length < 2)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    "Please upload at least 2 photos (${images.length}/2)",
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                    ),
                  ),
                ),
              if (images.length >= 2)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    "✓ Photos uploaded (${images.length}/6)",
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 12,
                    ),
                  ),
                ),
              SizedBox(height: 16),

              // Property basic details
              _buildSectionTitle("Basic Property Details"),
              _buildTextField(
                  _propertyNameController, "Property Name", Icons.business),
              const SizedBox(height: 8),
              const Text(
                "Property Type",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: hotelTypes.map((String item) {
                  return ChoiceChip(
                    label: Text(item.toString().capitalize!),
                    selected: tempSelected.contains(item),
                    onSelected: (bool selected) {
                      setState(() {
                        if (selected) {
                          tempSelected.add(item);
                        } else {
                          tempSelected.remove(item);
                        }
                      });
                    },
                    selectedColor: kprimaryColor,
                    backgroundColor: Colors.grey.shade200,
                    labelStyle: TextStyle(
                      color: tempSelected.contains(item)
                          ? Colors.white
                          : Colors.black87,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),

              // Booking Type (Category)
              const Text(
                "Booking Type",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8.0,
                children: [
                  ChoiceChip(
                    label: const Text('Single'),
                    selected: (category?.toLowerCase() == 'single'),
                    onSelected: (_) {
                      setState(() {
                        category = 'single';
                      });
                    },
                    selectedColor: kprimaryColor,
                    backgroundColor: Colors.grey.shade200,
                    labelStyle: TextStyle(
                      color: (category?.toLowerCase() == 'single')
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                  ChoiceChip(
                    label: const Text('Sharing'),
                    selected: (category?.toLowerCase() == 'sharing'),
                    onSelected: (_) {
                      setState(() {
                        category = 'sharing';
                      });
                    },
                    selectedColor: kprimaryColor,
                    backgroundColor: Colors.grey.shade200,
                    labelStyle: TextStyle(
                      color: (category?.toLowerCase() == 'sharing')
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const PickLocationScreen()));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[200],
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  minimumSize: Size(double.infinity, 50),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Obx(() => newPropertyController.latitude.value != 0.0 &&
                            newPropertyController.longitude.value != 0.0
                        ? Icon(Icons.check_circle, color: Colors.green)
                        : Icon(Icons.location_on)),
                    SizedBox(
                      width: 10,
                    ),
                    Obx(() => Text(newPropertyController.latitude.value !=
                                0.0 &&
                            newPropertyController.longitude.value != 0.0
                        ? "Latitude: ${newPropertyController.latitude.value.toString().substring(0, 6)}, Longitude: ${newPropertyController.longitude.value.toString().substring(0, 6)}"
                        : "Select Location")),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              _buildTextField(_addressController, "Address", Icons.location_on),
              Row(
                children: [
                  Expanded(
                      child: _buildTextField(
                          _cityController, "City", Icons.location_city)),
                  SizedBox(width: 8),
                  Expanded(
                      child: _buildTextField(
                          _stateController, "State", Icons.map)),
                ],
              ),
              Row(
                children: [
                  Expanded(
                      child: _buildTextField(
                          _countryController, "Country", Icons.flag)),
                  SizedBox(width: 8),
                  Expanded(
                      child: _buildTextField(
                          _zipCodeController, "Zip Code", Icons.pin_drop)),
                ],
              ),

              SizedBox(height: 16),

              // Property description
              _buildSectionTitle("Property Description"),
              _buildTextField(
                  _descriptionController, "Description", Icons.description,
                  maxLines: 5),

              // Show beds number field only for sharing category
              if (category?.toLowerCase() == 'sharing') ...[
                const SizedBox(height: 8),
                _buildSectionTitle("Sharing Property Details"),
                _buildTextField(
                  _bedsNumberController,
                  "Beds Available",
                  Icons.bed,
                  isNumeric: true,
                  isRequired: true,
                ),
              ],

              // Pricing
              _buildSectionTitle("Pricing"),
              _buildTextField(_exactPriceController, "Exact Price per Night",
                  Icons.attach_money,
                  mainIcon: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12.0, horizontal: 30),
                    child: Text("₹",
                        style: TextStyle(fontSize: 35, color: Colors.black)),
                  ),
                  isNumeric: true),
              _buildTextField(
                  _minPriceController,
                  "Minimum Price per Night (for negotiation)",
                  Icons.attach_money,
                  mainIcon: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12.0, horizontal: 30),
                    child: Text("₹",
                        style: TextStyle(fontSize: 35, color: Colors.black)),
                  ),
                  isNumeric: true),
              _buildSectionTitle("Weekly Pricing"),
              _buildTextField(_weeklyMinPriceController, "Weekly Minimum Price",
                  Icons.attach_money,
                  mainIcon: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12.0, horizontal: 30),
                    child: Text("₹",
                        style: TextStyle(fontSize: 35, color: Colors.black)),
                  ),
                  isNumeric: true,
                  isRequired: false),
              _buildTextField(_weeklyMaxPriceController, "Weekly Maximum Price",
                  Icons.attach_money,
                  mainIcon: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12.0, horizontal: 30),
                    child: Text("₹",
                        style: TextStyle(fontSize: 35, color: Colors.black)),
                  ),
                  isNumeric: true,
                  isRequired: false),
              _buildSectionTitle("Monthly Pricing"),
              _buildTextField(_monthlyMaxPriceController, "Monthly Max Price ",
                  Icons.attach_money,
                  mainIcon: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12.0, horizontal: 30),
                    child: Text("₹",
                        style: TextStyle(fontSize: 35, color: Colors.black)),
                  ),
                  isNumeric: true,
                  isRequired: false),
              _buildTextField(_monthlyMinPriceController, "Monthly Min Price",
                  Icons.attach_money,
                  mainIcon: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12.0, horizontal: 30),
                    child: Text("₹",
                        style: TextStyle(fontSize: 35, color: Colors.black)),
                  ),
                  isNumeric: true,
                  isRequired: false),
              _buildTextField(_monthlySecurityAmountController,
                  "Monthly Security Amount", Icons.attach_money,
                  mainIcon: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12.0, horizontal: 30),
                    child: Text("₹",
                        style: TextStyle(fontSize: 35, color: Colors.black)),
                  ),
                  isNumeric: true,
                  isRequired: false),

              // Amenities
              _buildSectionTitle("Amenities"),
              Wrap(
                spacing: 8.0,
                children: [
                  "Wi-Fi",
                  "Pool",
                  "Gym",
                  "Kitchen",
                  "Air Conditioning",
                  "Parking"
                ]
                    .map((amenity) => FilterChip(
                          label: Text(amenity),
                          selected: amenities.contains(amenity),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                amenities.add(amenity);
                              } else {
                                amenities.remove(amenity);
                              }
                            });
                          },
                        ))
                    .toList(),
              ),
              SizedBox(height: 16),

              // Policies
              _buildSectionTitle("Policies"),
              _buildTimePicker(
                  "Check-in Time ",
                  (selectedTime) => setState(() {
                        checkInTime = selectedTime;
                      }),
                  time: checkInTime),
              _buildTimePicker(
                  "Check-out Time",
                  (selectedTime) => setState(() {
                        checkOutTime = selectedTime;
                      }),
                  time: checkOutTime),
              SwitchListTile(
                title: Text("Pet-Friendly"),
                value: isPetFriendly,
                onChanged: (value) => setState(() => isPetFriendly = value),
              ),

              // Luxury Property Section
              const SizedBox(height: 8),
              _buildSectionTitle("Luxury Property"),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.06),
                  border: Border.all(color: Colors.amber.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.star_rounded,
                        color: Colors.amber, size: 24),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            "What counts as Luxury?",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            "Luxury listings typically include premium finishes, exceptional amenities (like pool, gym, concierge), prime locations, and superior guest experience.",
                            style: TextStyle(fontSize: 13, height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Obx(() => SwitchListTile(
                    title: const Text("Mark as Luxury"),
                    subtitle: const Text(
                        "Toggle on if this property meets luxury standards."),
                    value: newPropertyController.isLuxury.value,
                    activeColor: Colors.amber[800],
                    onChanged: (val) =>
                        newPropertyController.isLuxury.value = val,
                  )),

              SizedBox(height: 16),

              // House Rules
              _buildSectionTitle("House Rules"),
              _buildTextField(
                _houseRulesController,
                "Property Rules (separate each rule with a period '.')",
                Icons.rule,
                maxLines: 4,
              ),
              if (_houseRulesController.text.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: kprimaryColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: kprimaryColor.withOpacity(0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Preview (comma-separated):",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: kprimaryColor,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _houseRulesController.text
                            .split('.')
                            .map((rule) => rule.trim())
                            .where((rule) => rule.isNotEmpty)
                            .join(', '),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline,
                        color: Colors.blue, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Example: No smoking. No parties. Quiet hours 10 PM - 8 AM. No pets allowed.",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue[800],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Property Documents
              _buildSectionTitle("Property Documents (Minimum 3 required)"),
              _buildDocumentUploadSection(),
              Builder(
                builder: (context) {
                  final int docsCount = (fireAndSafetyNOC != null ? 1 : 0) +
                      (jamaBandhiDoc != null ? 1 : 0) +
                      (nocDocument != null ? 1 : 0) +
                      (policeVerificationDoc != null ? 1 : 0);
                  return Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      docsCount < 3
                          ? "Please upload at least 3 documents ($docsCount/3)"
                          : "✓ Documents uploaded ($docsCount/3)",
                      style: TextStyle(
                        color: docsCount < 3 ? Colors.red : Colors.green,
                        fontSize: 12,
                      ),
                    ),
                  );
                },
              ),

              SizedBox(height: 16),

              // Contact Information
              _buildSectionTitle("Contact Information"),
              _buildTextField(
                  _contactController, "WhatsApp Number", Icons.phone,
                  isNumeric: true),
              _buildTextField(_emailController, "Email", Icons.email),
              SizedBox(height: 10),
              // Terms and conditions with Learn More button
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          checkColor: Colors.white,
                          activeColor: kprimaryColor,
                          value: termsAccepted,
                          onChanged: (value) {
                            setState(() {
                              termsAccepted = value!;
                            });
                          },
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12.0),
                            child: Text(
                              "I agree to the terms and conditions for property listing",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton.icon(
                        onPressed: _showTermsAndConditionsDialog,
                        icon: const Icon(
                          Icons.info_outline,
                          size: 18,
                          color: kprimaryColor,
                        ),
                        label: const Text(
                          'Learn More about Terms & Conditions',
                          style: TextStyle(
                            color: kprimaryColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: kprimaryColor.withOpacity(0.1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                child: Obx(
                  () => ElevatedButton(
                      onPressed: () {
                        if (!termsAccepted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: Colors.red,
                              duration: Duration(seconds: 2),
                              content:
                                  Text("Please accept the terms and conditions",
                                      style: TextStyle(
                                        color: Colors.white,
                                      )),
                            ),
                          );
                          return;
                        }
                        if (images.length < 2) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: Colors.red,
                              duration: Duration(seconds: 3),
                              content: Text(
                                "Please upload at least 2 photos of your property",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          );
                          return;
                        }
                        // Require at least 3 property documents
                        final int docsCount =
                            (fireAndSafetyNOC != null ? 1 : 0) +
                                (jamaBandhiDoc != null ? 1 : 0) +
                                (nocDocument != null ? 1 : 0) +
                                (policeVerificationDoc != null ? 1 : 0);
                        if (docsCount < 3) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: Colors.red,
                              duration: Duration(seconds: 3),
                              content: Text(
                                "Please upload at least 3 property documents",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          );
                          return;
                        }
                        newPropertyController.isLoading.value
                            ? null
                            : _saveProperty();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: const StadiumBorder(),
                      ),
                      child: newPropertyController.isLoading.value
                          ? Center(
                              child: CircularProgressIndicator(
                                color: kcontentColor,
                              ),
                            )
                          : Text(
                              "Submit",
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            )),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(title,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon,
      {int? maxLines,
      bool isNumeric = false,
      Widget? mainIcon,
      bool isRequired = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: mainIcon ?? Icon(icon),
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide.none,
          ),
        ),
        maxLines: maxLines,
        keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
        validator: (value) {
          if (!isRequired) return null;
          return (value == null || value.isEmpty)
              ? 'Please enter $label'
              : null;
        },
      ),
    );
  }

  Widget _buildDropdownField(
      String label, List<String> items, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide.none,
          ),
        ),
        items: items.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(value),
          );
        }).toList(),
        onChanged: onChanged,
        validator: (value) => value == null ? 'Please select a $label' : null,
      ),
    );
  }

  Widget _buildTimePicker(String label, Function(TimeOfDay?) onChanged,
      {TimeOfDay? time}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: GestureDetector(
        onTap: () async {
          TimeOfDay? pickedTime = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.now(),
          );
          onChanged(pickedTime);
        },
        child: AbsorbPointer(
          child: TextFormField(
            decoration: InputDecoration(
              labelText:
                  time == null ? label : "$label: ${time.format(context)}",
              filled: true,
              hintText: checkInTime?.format(context) ?? "Select Time",
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.0),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) => value == null ? 'Please select $label' : null,
            readOnly: true,
          ),
        ),
      ),
    );
  }

  Widget _buildDocumentUploadSection() {
    return Column(
      children: [
        // Fire and Safety NOC
        _buildDocumentUploadTile(
          "Fire and Safety NOC",
          "Fire and safety clearance certificate",
          fireAndSafetyNOC,
          () => _pickDocument('fireAndSafety'),
        ),
        const SizedBox(height: 8),

        // Jama Bandhi Document - Only for Himachal Pradesh
        if (_stateController.text
            .trim()
            .toLowerCase()
            .contains('himachal')) ...[
          _buildDocumentUploadTile(
            "Jama Bandhi Document",
            "Property registration or ownership document (Himachal Pradesh only)",
            jamaBandhiDoc,
            () => _pickDocument('jamaBandhi'),
          ),
          const SizedBox(height: 8),
        ],

        // NOC Document
        _buildDocumentUploadTile(
          "NOC Document",
          "No Objection Certificate",
          nocDocument,
          () => _pickDocument('noc'),
        ),
        const SizedBox(height: 8),

        // Police Verification
        _buildDocumentUploadTile(
          "Police Verification Document",
          "Police clearance certificate",
          policeVerificationDoc,
          () => _pickDocument('policeVerification'),
        ),
      ],
    );
  }

  Widget _buildDocumentUploadTile(
    String title,
    String subtitle,
    XFile? document,
    VoidCallback onTap,
  ) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(
          document != null ? Icons.check_circle : Icons.upload_file,
          color: document != null ? Colors.green : Colors.grey,
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          document != null ? "Document uploaded" : subtitle,
          style: TextStyle(
            color: document != null ? Colors.green : Colors.grey[600],
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
