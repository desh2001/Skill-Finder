import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:skill_finder/components/custom_button.dart';

import 'package:skill_finder/utils/categories.dart';

import 'package:skill_finder/utils/custom_colors.dart';

import 'package:skill_finder/models/service_provider_model.dart';

import 'package:skill_finder/screens/profile_screen.dart';

import 'package:skill_finder/components/custom_bottom_nav_bar.dart';

class NearMeScreen extends StatefulWidget {
  const NearMeScreen({super.key});

  @override
  State<NearMeScreen> createState() => _NearMeScreenState();
}

class _NearMeScreenState extends State<NearMeScreen> {
  String? selectedCategory;
  String? selectedTownName;
  Map<String, dynamic>? selectedTownData;
  List<Map<String, dynamic>> searchResults = [];
  bool isLoading = false;

  final String backendUrl = "http://10.0.2.2:8000/recommend";

  // COORDINATE CONVERTER
  double dmsToDecimal(String dms) {
    try {
      String cleaned = dms
          .replaceAll('Â°', '°')      
          .replaceAll('â€™', "'")    
          .replaceAll('â€˜', "'")    
          .replaceAll('â€²', "'")     
          .replaceAll('\u00c2', '')    
          .replaceAll("''", '"')      
          .trim();

      final RegExp regex = RegExp(
        r'''(\d+)\s*°\s*(\d+)\s*['′]\s*([\d.]+)\s*["″′]*\s*([NSEWnsew])''',
      );

      final match = regex.firstMatch(cleaned);

      if (match != null) {
        double degrees = double.parse(match.group(1)!);
        double minutes = double.parse(match.group(2)!);
        double seconds = double.parse(match.group(3)!);
        String direction = match.group(4)!.toUpperCase();

        double decimal = degrees + (minutes / 60) + (seconds / 3600);
        if (direction == 'S' || direction == 'W') decimal *= -1;

        debugPrint(
          "DMS '$cleaned' → $decimal",
        );
        return decimal;
      } else {
        debugPrint("DMS regex did not match: '$cleaned'");
      }
    } catch (e) {
      debugPrint("DMS Conversion Error: $e");
    }
    return 0.0;
  }

  Future<void> _findNearMe() async {
    if (selectedCategory == null || selectedTownData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both a category and a town.'),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    final String rawLat = selectedTownData!['latitude'] ?? '';
    final String rawLng = selectedTownData!['longitude'] ?? '';

    double lat = dmsToDecimal(rawLat);
    double lng = dmsToDecimal(rawLng);

    if (lat == 0.0 && lng == 0.0) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not read town coordinates. Please contact support.',
            ),
          ),
        );
      }
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(backendUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "latitude": lat,
          "longitude": lng,
          "category": selectedCategory,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          searchResults = List<Map<String, dynamic>>.from(data['results']);
          isLoading = false;
        });
      } else {
        debugPrint("Backend error: ${response.statusCode} ${response.body}");
        setState(() => isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Server error: ${response.statusCode}'),
            ),
          );
        }
      }
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Backend Connection Failed: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not connect to server. Check your connection.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Find Professionals',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Choose Category",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            // Category Selector
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: Categories.categories.length,
                itemBuilder: (context, index) {
                  final cat = Categories.categories[index];
                  final isSelected = selectedCategory == cat.type;
                  return GestureDetector(
                    onTap: () => setState(() => selectedCategory = cat.type),
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? CustomColors.primaryColor
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: isSelected
                              ? CustomColors.primaryColor
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          cat.type,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 30),
            const Text(
              "Select Town",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('towns')
                  .orderBy('name')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final townList = snapshot.data!.docs
                    .map((doc) => doc.data() as Map<String, dynamic>)
                    .toList();

                return Autocomplete<Map<String, dynamic>>(
                  displayStringForOption: (town) => town['name'] as String,
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    if (textEditingValue.text.isEmpty) {
                      return townList;
                    }
                    return townList.where((town) {
                      return (town['name'] as String)
                          .toLowerCase()
                          .contains(textEditingValue.text.toLowerCase());
                    });
                  },
                  onSelected: (Map<String, dynamic> town) {
                    setState(() {
                      selectedTownName = town['name'];
                      selectedTownData = town;
                    });
                    debugPrint("Selected town via search: ${town['name']}");
                  },
                  fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
                    // Sync the controller if we already had a selection
                    if (selectedTownName != null && textController.text.isEmpty) {
                      textController.text = selectedTownName!;
                    }
                    
                    return TextFormField(
                      controller: textController,
                      focusNode: focusNode,
                      decoration: InputDecoration(
                        hintText: "Type town name...",
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: const Icon(
                          Icons.location_on,
                          color: Colors.redAccent,
                        ),
                      ),
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 30),
            CustomButton(
              onTap: _findNearMe,
              buttonColor: CustomColors.primaryColor,
              text: "Find Professionals Near Me",
              textSize: 16,
            ),

            const SizedBox(height: 30),

            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (searchResults.isNotEmpty) ...[
              const Text(
                "Top Recommendations",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: searchResults.length,
                itemBuilder: (context, index) {
                  final result = searchResults[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 15),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(15),
                      leading: Builder(
                        builder: (context) {
                          String? imgPath = result['profileImage'];
                          if (imgPath == null) {
                            final cat = (result['category'] as String?)?.toLowerCase();
                            switch (cat) {
                              case 'painters': imgPath = 'assets/images/painter.png'; break;
                              case 'masons': imgPath = 'assets/images/mason.png'; break;
                              case 'gardeners': imgPath = 'assets/images/gardner.png'; break;
                              case 'plumbers': imgPath = 'assets/images/plumber.png'; break;
                              case 'electricians': imgPath = 'assets/images/electrician.png'; break;
                              case 'carpenters': imgPath = 'assets/images/carpenter.png'; break;
                            }
                          }

                          return CircleAvatar(
                            radius: 30,
                            backgroundColor: CustomColors.primaryColor.withOpacity(0.1),
                            backgroundImage: imgPath != null ? AssetImage(imgPath) : null,
                            child: imgPath == null
                                ? Text(
                                    (result['name'] as String)[0].toUpperCase(),
                                    style: TextStyle(
                                      color: CustomColors.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          );
                        }
                      ),
                      title: Text(
                        result['name'] as String,
                        style:
                            const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        "${(result['distance_km'] as num).toStringAsFixed(2)} km away",
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.star,
                              color: Colors.amber, size: 20),
                          Text(
                            (result['score'] as num).toStringAsFixed(1),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      onTap: () async {
                        final doc = await FirebaseFirestore.instance
                            .collection('serviceProviders')
                            .doc(result['id'].toString())
                            .get();
                        if (doc.exists && mounted) {
                          final provider = ServiceProviderModel.fromMap(
                            doc.id,
                            doc.data()!,
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ProfileScreen(provider: provider),
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
              ),
            ] else if (!isLoading && searchResults.isEmpty) ...[
              const Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: Text(
                    "No results yet. Select a category and town, then tap Find.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}