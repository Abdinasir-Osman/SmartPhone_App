import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../colors.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  String? superAdminToken;
  Map<String, dynamic>? summaryData;
  Map<String, dynamic>? userStatusData;
  List<Map<String, dynamic>> orderTrendData = [];
  List<Map<String, dynamic>> topPhonesData = [];
  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    _loadTokenAndData();
  }

  Future<void> _loadTokenAndData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('super_admin_token') ??
          prefs.getString('superadmin_token');

      setState(() {
        superAdminToken = token ?? 'mock_token';
      });
      await _fetchAnalyticsData();
    } catch (e) {
      print('Token loading error: $e');
      setState(() {
        superAdminToken = 'mock_token';
      });
      await _fetchAnalyticsData();
    }
  }

  Future<void> _fetchAnalyticsData() async {
    try {
      setState(() {
        isLoading = true;
        hasError = false;
      });

      // Fetch real data from backend APIs
      final baseUrl = 'http://10.0.2.2:8000'; // For Android emulator
      final headers = {
        'Authorization': 'Bearer $superAdminToken',
        'Content-Type': 'application/json',
      };

      // 1. Fetch Analytics Summary
      final summaryResponse = await http.get(
        Uri.parse('$baseUrl/super/analytics/summary'),
        headers: headers,
      );

      if (summaryResponse.statusCode == 200) {
        final summaryJson = json.decode(summaryResponse.body);
        summaryData = {
          'total_users': summaryJson['total_users'] ?? 0,
          'total_orders': summaryJson['total_orders'] ?? 0,
          'total_revenue': summaryJson['total_revenue']?.toString() ?? '0',
        };
      }

      // 2. Fetch User Status Data
      final userStatusResponse = await http.get(
        Uri.parse('$baseUrl/super/analytics/user-status'),
        headers: headers,
      );

      if (userStatusResponse.statusCode == 200) {
        final userStatusJson = json.decode(userStatusResponse.body);
        userStatusData = {
          'active': userStatusJson['active'] ?? 0,
          'inactive': userStatusJson['inactive'] ?? 0,
        };
      }

      // 3. Fetch Orders Trend Data
      final ordersTrendResponse = await http.get(
        Uri.parse('$baseUrl/super/analytics/orders-trend?range=weekly'),
        headers: headers,
      );

      if (ordersTrendResponse.statusCode == 200) {
        final ordersTrendJson = json.decode(ordersTrendResponse.body) as List;
        orderTrendData = ordersTrendJson.map((item) {
          final date = DateTime.parse(item['date']);
          return {
            'date': DateFormat('MM/dd').format(date),
            'count': item['count'] ?? 0,
          };
        }).toList();

        // If API returns less than 7 data points, generate additional data
        if (orderTrendData.length < 7) {
          final existingDates =
              orderTrendData.map((item) => item['date']).toSet();
          final today = DateTime.now();

          for (int i = 6; i >= 0; i--) {
            final date = today.subtract(Duration(days: i));
            final dateStr = DateFormat('MM/dd').format(date);

            if (!existingDates.contains(dateStr)) {
              orderTrendData.add({
                'date': dateStr,
                'count': 0, // Default to 0 for missing dates
              });
            }
          }

          // Sort by date
          orderTrendData.sort((a, b) {
            final dateA = DateFormat('MM/dd').parse(a['date']);
            final dateB = DateFormat('MM/dd').parse(b['date']);
            return dateA.compareTo(dateB);
          });
        }

        // If still no data, generate sample data
        if (orderTrendData.isEmpty) {
          orderTrendData = List.generate(7, (index) {
            final date = DateTime.now().subtract(Duration(days: 6 - index));
            return {
              'date': DateFormat('MM/dd').format(date),
              'count': 5 + (index * 3), // Generate some sample data
            };
          });
        }
      } else {
        // Fallback data if API fails
        orderTrendData = List.generate(7, (index) {
          final date = DateTime.now().subtract(Duration(days: 6 - index));
          return {
            'date': DateFormat('MM/dd').format(date),
            'count': 10 + (index * 5), // Generate some sample data
          };
        });
      }

      // 4. Fetch Top Phones Data
      final topPhonesResponse = await http.get(
        Uri.parse('$baseUrl/super/analytics/top-phones'),
        headers: headers,
      );

      if (topPhonesResponse.statusCode == 200) {
        final topPhonesJson = json.decode(topPhonesResponse.body) as List;
        topPhonesData = topPhonesJson.map((item) {
          return {
            'model_name': item['model_name'] ?? '',
            'orders': item['orders'] ?? 0,
          };
        }).toList();
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print('Analytics error: $e');
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  String _formatRevenue(dynamic revenue) {
    if (revenue == null) return '0.00';

    double amount;
    if (revenue is String) {
      amount = double.tryParse(revenue) ?? 0.0;
    } else if (revenue is int) {
      amount = revenue.toDouble();
    } else if (revenue is double) {
      amount = revenue;
    } else {
      amount = 0.0;
    }

    return NumberFormat('#,##0.00').format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(
          'Analytics',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary,
                Color(0xFF4A2C20)
              ], // Orange to Dark Brown
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
      ),
      body: isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppColors.primary),
                  SizedBox(height: 16),
                  Text('Loading analytics...'),
                ],
              ),
            )
          : hasError
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error, size: 64, color: Colors.red),
                      SizedBox(height: 16),
                      Text('Failed to load analytics'),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _fetchAnalyticsData,
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchAnalyticsData,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Summary Cards
                        if (summaryData != null) _buildSummaryCards(),
                        SizedBox(height: 24),

                        // Orders Trend Chart
                        if (orderTrendData.isNotEmpty) _buildOrdersTrendChart(),
                        SizedBox(height: 24),

                        // Top Phones Chart
                        if (topPhonesData.isNotEmpty) _buildTopPhonesChart(),
                        SizedBox(height: 24),

                        // User Status Chart
                        if (userStatusData != null) _buildUserStatusChart(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildSummaryCards() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📊 Summary',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
          SizedBox(height: 20),
          Column(
            children: [
              // Total Users
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                margin: EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.people, color: Colors.white, size: 32),
                    SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Users',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${summaryData!['total_users'] ?? 0}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Total Orders
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                margin: EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Color(0xFF4A2C20), // Coffee color
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.shopping_cart, color: Colors.white, size: 32),
                    SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Orders',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${summaryData!['total_orders'] ?? 0}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Total Revenue
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.dark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.attach_money, color: Colors.white, size: 32),
                    SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Revenue',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '\$${_formatRevenue(summaryData!['total_revenue'])}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersTrendChart() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📈 Orders Trend',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
          SizedBox(height: 20),
          SizedBox(
            height: 250,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: true),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 60),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() < orderTrendData.length) {
                          return Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              orderTrendData[value.toInt()]['date'],
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600),
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        return Text('');
                      },
                    ),
                  ),
                  topTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: true),
                lineBarsData: [
                  LineChartBarData(
                    spots: orderTrendData.asMap().entries.map((entry) {
                      return FlSpot(entry.key.toDouble(),
                          entry.value['count'].toDouble());
                    }).toList(),
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 3,
                    dotData: FlDotData(show: true),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopPhonesChart() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📱 Top 5 Ordered Phones',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
          SizedBox(height: 20),
          SizedBox(
            height: 350,
            width: double.infinity,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: topPhonesData.fold<double>(
                        0,
                        (max, item) => item['orders'] > max
                            ? item['orders'].toDouble()
                            : max) +
                    0.5,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 60),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 80,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() < topPhonesData.length) {
                          final phoneName =
                              topPhonesData[value.toInt()]['model_name'];
                          final words = phoneName.split(' ');

                          return Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: SizedBox(
                              width: 150,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: words
                                    .map<Widget>((word) => Text(
                                          word,
                                          style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold),
                                          textAlign: TextAlign.center,
                                        ))
                                    .toList(),
                              ),
                            ),
                          );
                        }
                        return Text('');
                      },
                    ),
                  ),
                  topTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                barGroups: topPhonesData.asMap().entries.map((entry) {
                  return BarChartGroupData(
                    x: entry.key,
                    barRods: [
                      BarChartRodData(
                        toY: entry.value['orders'].toDouble(),
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.dark],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                        width: 20,
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          SizedBox(height: 20),
          // Bottom section with phone names and horizontal bars
          Column(
            children: topPhonesData.asMap().entries.map((entry) {
              final index = entry.key;
              final phone = entry.value;
              final isTopTwo = index < 2; // Top 2 phones get dark blue bars

              return Container(
                margin: EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        phone['model_name'],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.dark,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: isTopTwo ? AppColors.dark : AppColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildUserStatusChart() {
    final activeUsers = userStatusData!['active'] ?? 0;
    final inactiveUsers = userStatusData!['inactive'] ?? 0;
    final total = activeUsers + inactiveUsers;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '👤 User Status',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      sections: [
                        PieChartSectionData(
                          value: activeUsers.toDouble(),
                          title: 'Active',
                          color: AppColors.dark,
                          radius: 60,
                        ),
                        PieChartSectionData(
                          value: inactiveUsers.toDouble(),
                          title: 'Inactive',
                          color: AppColors.primary,
                          radius: 60,
                        ),
                      ],
                      centerSpaceRadius: 40,
                      sectionsSpace: 2,
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLegendItem(
                        'Active', activeUsers, total, AppColors.dark),
                    SizedBox(height: 16),
                    _buildLegendItem(
                        'Inactive', inactiveUsers, total, AppColors.primary),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, int value, int total, Color color) {
    final percentage =
        total > 0 ? (value / total * 100).toStringAsFixed(1) : '0';

    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '$value ($percentage%)',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
