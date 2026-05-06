import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:skill_finder/components/custom_button.dart';
import 'package:skill_finder/components/custom_text_field.dart';
import 'package:skill_finder/components/number_stepper.dart';
import 'package:skill_finder/controllers/service_provider_controller.dart';
import 'package:skill_finder/utils/custom_colors.dart';
import 'package:skill_finder/utils/custom_dialogs.dart';
import 'package:skill_finder/utils/towns.dart';

class ServiceProvidersAddScreen extends StatefulWidget {
  const ServiceProvidersAddScreen({super.key});

  @override
  State<ServiceProvidersAddScreen> createState() =>
      _ServiceProvidersAddScreenState();
}

class _ServiceProvidersAddScreenState extends State<ServiceProvidersAddScreen> {
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();
  final _townController = TextEditingController();
  final _servicesController = TextEditingController();

  int _initialRating = 1;
  int _yearsOfExperience = 0;
  String? selectedCategory;

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _townController.dispose();
    _servicesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Add Service Provider',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black),
        ),
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                label: "Provider Name",
                controller: _nameController,
              ),
              CustomTextField(
                label: "Contact Number",
                keyboardType: TextInputType.number,
                controller: _contactController,
              ),
              CustomTextField(
                label: "Provider's Email",
                controller: _emailController,
              ),
              
              const SizedBox(height: 8),
              const Text("Select Town"),
              const SizedBox(height: 5),
              Autocomplete<String>(
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (textEditingValue.text == '') {
                    return const Iterable<String>.empty();
                  }
                  return Towns.sriLankaTowns.where((String option) {
                    return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                  });
                },
                onSelected: (String selection) {
                  _townController.text = selection;
                },
                fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                  // Sync internal controller with Autocomplete controller
                  controller.addListener(() {
                    _townController.text = controller.text;
                  });
                  return TextField(
                    controller: controller,
                    focusNode: focusNode,
                    decoration: InputDecoration(
                      hintText: "Type to search town...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF0F5F5),
                    ),
                  );
                },
              ),
              
              CustomTextField(
                label: "Services (Comma separated)",
                controller: _servicesController,
                hintText: "e.g. Furniture Repair, Wood Polishing",
              ),
              
              NumberStepper(
                label: "Years of Experience",
                min: 0,
                max: 50,
                initialValue: _yearsOfExperience,
                onChanged: (value) {
                  setState(() {
                    _yearsOfExperience = value;
                  });
                },
              ),
              NumberStepper(
                label: "Initial Ratings",
                min: 1,
                max: 5,
                initialValue: _initialRating,
                onChanged: (value) {
                  setState(() {
                    _initialRating = value;
                  });
                },
              ),
              const SizedBox(height: 8),
              const Text("Select Category"),
              const SizedBox(height: 5),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF0F5F5),
                ),
                items: [
                  "carpenters",
                  "plumbers",
                  "electricians",
                  "painters",
                  "masons",
                  "gardeners",
                ].map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category[0].toUpperCase() + category.substring(1)),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    selectedCategory = newValue;
                  });
                },
              ),
              const SizedBox(height: 24),
              CustomButton(
                buttonColor: CustomColors.primaryColor,
                text: "Add Provider",
                onTap: () async {
                  final name = _nameController.text.trim();
                  final contact = _contactController.text.trim();
                  final email = _emailController.text.trim();
                  final town = _townController.text.trim();
                  final servicesText = _servicesController.text.trim();
                  
                  // Comprehensive validation
                  if (name.isEmpty) {
                    CustomDialogs.showErrorSnackBar(context, 'Please enter provider name');
                    return;
                  }
                  if (contact.isEmpty) {
                    CustomDialogs.showErrorSnackBar(context, 'Please enter contact number');
                    return;
                  }
                  if (email.isEmpty) {
                    CustomDialogs.showErrorSnackBar(context, 'Please enter email');
                    return;
                  }
                  if (town.isEmpty) {
                    CustomDialogs.showErrorSnackBar(context, 'Please select or enter a town');
                    return;
                  }
                  if (servicesText.isEmpty) {
                    CustomDialogs.showErrorSnackBar(context, 'Please enter services offered');
                    return;
                  }
                  if (selectedCategory == null) {
                    CustomDialogs.showErrorSnackBar(context, 'Please select a category');
                    return;
                  }

                  EasyLoading.show(status: 'Saving...');

                  final List<String> services = servicesText
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList();

                  final success = await ServiceProviderController()
                      .createAndSaveProvider(
                        name: name,
                        contactNumber: contact,
                        email: email,
                        yearsOfExperience: _yearsOfExperience,
                        initialRating: _initialRating.toDouble(),
                        category: selectedCategory,
                        town: town,
                        services: services,
                      );

                  EasyLoading.dismiss();
                  if (!context.mounted) return;

                  if (success) {
                    CustomDialogs.showSuccessSnackBar(
                      context,
                      'Service provider added successfully',
                    );
                    Navigator.pop(context);
                  } else {
                    CustomDialogs.showErrorSnackBar(
                      context,
                      'Failed to add provider. Please try again.',
                    );
                  }
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
