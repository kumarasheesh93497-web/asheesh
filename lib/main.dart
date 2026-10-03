import 'dart:io';
import 'package:flutter/material.dart';

import 'plant_disease_model.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final PlantDiseaseModel model = PlantDiseaseModel();

  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    model.loadModel();
  }

  // ================= SCAN PLANT =================

  Future<void> scanPlant() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text(
                  "Select Image",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Camera"),
                onTap: () {
                  Navigator.pop(context, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text("Gallery"),
                onTap: () {
                  Navigator.pop(context, ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );

    if (source == null) return;

    final XFile? image = await picker.pickImage(source: source);

    if (image == null) return;
    try {
      final prediction = await model.predict(File(image.path));

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Plant Disease Result"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.file(
                  File(image.path),
                  height: 180,
                  width: 180,
                  fit: BoxFit.cover,
                ),
                const SizedBox(height: 15),
                Text(
                  prediction.disease,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  "Confidence: ${(prediction.confidence * 100).toStringAsFixed(2)}%",
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    } catch (e) {
      print("Prediction error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ================= APP BAR =================
      appBar: AppBar(
        title: const Text(
          "AgriNex (Friend Of Farmers)",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.lightGreenAccent,
      ),

      // ================= BODY =================
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= SEARCH BAR =================
            Container(
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade400, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      "Search diseases or pesticides",
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                  const Icon(Icons.search, size: 28),
                ],
              ),
            ),

            // ================= SCAN PLANT =================
            GestureDetector(
              onTap: scanPlant,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green, width: 1.5),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.camera_alt,
                      color: Colors.green.shade700,
                      size: 30,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        "Scan your plant",
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ),

                    Icon(
                      Icons.arrow_forward_ios,
                      size: 18,
                      color: Colors.green.shade700,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // ================= POPULAR CROPS =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Popular Crops",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade900,
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 105,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    cropItem("Mango", "assets/images/mango.jpeg"),
                    cropItem("Mustard", "assets/images/sarso.jpeg"),
                    cropItem("Onion", "assets/images/onion.jpeg"),
                    cropItem("Wheat", "assets/images/wheat.jpeg"),
                    cropItem("Sugarcane", "assets/images/ganna.jpeg"),
                    cropItem("Tomato", "assets/images/tomato.jpeg"),
                    cropItem("Arahar", "assets/images/arahar.jpeg"),
                    cropItem("Lemon", "assets/images/nimbu.jpeg"),
                    cropItem("Wheat", "assets/images/gehu.jpeg"),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ================= CROP CARE =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Crop Care",
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade900,
                ),
              ),
            ),

            const SizedBox(height: 8),

            cropCareCard("Wheat Crops"),
            cropCareCard("Corn Crops"),
            cropCareCard("Sugarcane Crops"),
            cropCareCard("Masoor Crops"),
            cropCareCard("Arahar Crops"),
            cropCareCard("Potato Crops"),

            const SizedBox(height: 20),

            // ================= PESTICIDES =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "Recommended Pesticides",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade900,
                      ),
                    ),
                  ),

                  Icon(
                    Icons.arrow_forward_ios,
                    size: 18,
                    color: Colors.green.shade700,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 210,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    pesticideCard("assets/images/oops.jpeg"),
                    pesticideCard("assets/images/cosko.jpeg"),
                    pesticideCard("assets/images/gogo.jpeg"),
                    pesticideCard("assets/images/pestiside.jpeg"),
                    pesticideCard('assets/images/para.jpeg'),
                    pesticideCard('assets/images/trim.jpeg'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // CROP ITEM
  // =====================================================

  Widget cropItem(String name, String imagePath) {
    return Container(
      width: 78,
      margin: const EdgeInsets.only(right: 14),
      child: Column(
        children: [
          CircleAvatar(radius: 32, backgroundImage: AssetImage(imagePath)),

          const SizedBox(height: 6),

          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // CROP CARE CARD
  // =====================================================

  Widget cropCareCard(String cropName) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.grass, color: Colors.green.shade700, size: 28),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cropName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  "Care & farming tips",
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),

          Icon(Icons.arrow_forward_ios, size: 16, color: Colors.green.shade700),
        ],
      ),
    );
  }

  // =====================================================
  // PESTICIDE CARD
  // =====================================================

  Widget pesticideCard(String imagePath) {
    return Container(
      width: 145,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 7, offset: Offset(0, 3)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(imagePath, fit: BoxFit.cover),
      ),
    );
  }
}
