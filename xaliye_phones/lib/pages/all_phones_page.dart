import 'package:flutter/material.dart';
import '../models/phone.dart';
import '../services/api_service.dart';
import '../colors.dart';
import '../widgets/phone_card_home.dart';
import 'phone_details_page.dart';

class AllPhonesPage extends StatefulWidget {
  final VoidCallback? onLoginStateChanged;

  const AllPhonesPage({super.key, this.onLoginStateChanged});

  @override
  State<AllPhonesPage> createState() => _AllPhonesPageState();
}

class _AllPhonesPageState extends State<AllPhonesPage> {
  List<Phone> allPhones = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllPhones();
  }

  Future<void> _loadAllPhones() async {
    setState(() {
      isLoading = true;
    });

    try {
      final phones = await ApiService.fetchPhones();

      setState(() {
        allPhones = phones;
        isLoading = false;
      });

      print('DEBUG: All phones page - loaded ${phones.length} phones');
    } catch (e) {
      print('DEBUG: All phones page - error loading phones: $e');
      setState(() {
        isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading phones: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.light,
      appBar: AppBar(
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
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'All ',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  fontFamily: 'Segoe',
                ),
              ),
              TextSpan(
                text: 'Phones',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  fontFamily: 'Segoe',
                ),
              ),
            ],
          ),
        ),
        centerTitle: true,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              setState(() {
                isLoading = true;
              });
              _loadAllPhones();
            },
            tooltip: 'Refresh phones list',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : allPhones.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.phone_android,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No phones available',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Check your internet connection and try refreshing',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadAllPhones,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: allPhones.length,
                    itemBuilder: (context, index) {
                      return PhoneCardHome(
                        phone: allPhones[index],
                        onLoginStateChanged: widget.onLoginStateChanged,
                        showOrderButtons: true,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PhoneDetailsPage(
                                phone: allPhones[index],
                                onLoginStateChanged: widget.onLoginStateChanged,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
    );
  }
}
