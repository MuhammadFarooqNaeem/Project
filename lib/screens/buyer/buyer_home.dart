import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/stock_provider.dart';
import '../../providers/recommendation_provider.dart';
import '../../models/mobile_model.dart';
import 'device_details_screen.dart';

class BuyerHome extends StatefulWidget {
  const BuyerHome({super.key});

  @override
  State<BuyerHome> createState() => _BuyerHomeState();
}

class _BuyerHomeState extends State<BuyerHome> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final stockProvider = Provider.of<StockProvider>(context);
    final recommendationProvider = Provider.of<RecommendationProvider>(context);

    // Load recommendations when mobiles are available
    if (stockProvider.mobiles.isNotEmpty && recommendationProvider.recommendations.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        recommendationProvider.loadRecommendations(stockProvider.mobiles);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mobile Shop'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Implement search
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHomeTab(stockProvider, recommendationProvider),
          _buildBrowseTab(stockProvider),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.browse_gallery),
            label: 'Browse',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab(
    StockProvider stockProvider,
    RecommendationProvider recommendationProvider,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recommendations Section
          if (recommendationProvider.recommendations.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Recommended for You',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(
              height: 250,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: recommendationProvider.recommendations.length,
                itemBuilder: (context, index) {
                  final mobile = recommendationProvider.recommendations[index];
                  return _buildDeviceCard(mobile, 200);
                },
              ),
            ),
          ],
          
          // Top Sellers Section
          if (recommendationProvider.topSellers.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Top Sellers',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(
              height: 250,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: recommendationProvider.topSellers.length,
                itemBuilder: (context, index) {
                  final mobile = recommendationProvider.topSellers[index];
                  return _buildDeviceCard(mobile, 200);
                },
              ),
            ),
          ],
          
          // High Stock Section
          if (recommendationProvider.highStockDevices.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Available Now',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(
              height: 250,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: recommendationProvider.highStockDevices.length,
                itemBuilder: (context, index) {
                  final mobile = recommendationProvider.highStockDevices[index];
                  return _buildDeviceCard(mobile, 200);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBrowseTab(StockProvider stockProvider) {
    return stockProvider.isLoading
        ? const Center(child: CircularProgressIndicator())
        : stockProvider.mobiles.isEmpty
            ? const Center(child: Text('No devices available'))
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.75,
                ),
                itemCount: stockProvider.mobiles.length,
                itemBuilder: (context, index) {
                  final mobile = stockProvider.mobiles[index];
                  return _buildDeviceCard(mobile, double.infinity);
                },
              );
  }

  Widget _buildDeviceCard(MobileModel mobile, double width) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DeviceDetailsScreen(mobile: mobile),
            ),
          );
        },
        child: Container(
          width: width,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: mobile.imageUrl != null
                      ? Image.network(mobile.imageUrl!, fit: BoxFit.cover)
                      : Icon(
                          Icons.smartphone,
                          size: 60,
                          color: Colors.grey.shade400,
                        ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                mobile.manufacturer,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                mobile.modelName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                'PKR${mobile.sellingPrice.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
              const SizedBox(height: 4),
              
              // Device Type
              if (mobile.deviceType != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    mobile.deviceType!,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              
              // Available Colors
              if (mobile.colors != null && mobile.colors!.isNotEmpty) ...[
                const SizedBox(height: 4),
                SizedBox(
                  height: 20,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: mobile.colors!.length > 3 ? 3 : mobile.colors!.length,
                    itemBuilder: (context, idx) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            mobile.colors![idx],
                            style: TextStyle(
                              fontSize: 9,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              
              const SizedBox(height: 4),
              if (mobile.quantity > 0)
                Text(
                  '${mobile.quantity} in stock',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green.shade700,
                  ),
                )
              else
                Text(
                  'Out of stock',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red.shade700,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

