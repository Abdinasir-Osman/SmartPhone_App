import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/phone_card_home.dart';
import '../models/phone.dart';
import '../services/api_service.dart';
import 'phone_details_page.dart';
import '../colors.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';

class HomePage extends StatefulWidget {
  final VoidCallback? onLoginStateChanged;
  final bool showAppBar;
  const HomePage({super.key, this.onLoginStateChanged, this.showAppBar = true});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Phone> phones = [];
  bool loading = true;
  String search = '';
  bool isLoggedIn = false;
  final ZoomDrawerController _drawerController = ZoomDrawerController();

  @override
  void initState() {
    super.initState();
    fetchPhones();
    checkLoginState();
  }

  Future<void> checkLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    setState(() {
      isLoggedIn = token != null && token.isNotEmpty;
    });
  }

  // Check token before any order action
  Future<bool> checkToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token == null || token.isEmpty) {
      Navigator.pushReplacementNamed(context, '/login');
      return false;
    }
    return true;
  }

  @override
  void dispose() {
    super.dispose();
  }

  void fetchPhones() async {
    final result = await ApiService.getPhones();

    if (mounted) {
      setState(() {
        phones = result;
        loading = false;
      });
    }
  }

  List<Phone> get filteredPhones {
    if (search.isEmpty) return phones;
    return phones
        .where((p) =>
            (p.model).toLowerCase().contains(search.toLowerCase()) ||
            (p.brand).toLowerCase().contains(search.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.light,
      appBar: widget.showAppBar
          ? AppBar(
              flexibleSpace: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.dark],
                  ),
                ),
              ),
              elevation: 0,
              title: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Xaliye ',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        fontFamily: 'Segoe',
                      ),
                    ),
                    TextSpan(
                      text: 'Phones',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        fontFamily: 'Segoe',
                      ),
                    ),
                  ],
                ),
              ),
              centerTitle: true,
              foregroundColor: Colors.white,
            )
          : null,
      // Drawer removed for guest users
      // App bar is now handled above
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Main Banner/Card
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.grey[200]!,
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            // Banner Image
                            Image.network(
                              "https://fdn2.gsmarena.com/vv/pics/apple/apple-iphone-15-pro-max-1.jpg",
                              height: 120,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              "Discover the Best Phones in Somalia",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 22,
                                color: AppColors.dark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              "Shop top brands, AI-powered recommendations & unbeatable prices!",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text("Browse Phones Now"),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Orange Text
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 4),
                    child: Text(
                      "Ready to upgrade? Your dream device is just one click away!",
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  // Phones List
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredPhones.length,
                    itemBuilder: (context, index) => PhoneCardHome(
                      phone: filteredPhones[index],
                      onLoginStateChanged: widget.onLoginStateChanged,
                      onTap: () {
                        // Navigate to PhoneDetailsPage
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PhoneDetailsPage(
                              phone: filteredPhones[index],
                              onLoginStateChanged: widget.onLoginStateChanged,
                            ),
                          ),
                        );
                      },
                      showOrderButtons:
                          isLoggedIn, // Only show order buttons if logged in
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }
}
