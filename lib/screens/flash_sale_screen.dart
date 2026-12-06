import 'dart:async';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/voucher.dart';
import '../services/product_service.dart';
import '../state/favorites_controller.dart';
import '../widgets/async_states.dart';
import 'detail_screen.dart';

class FlashSaleScreen extends StatefulWidget {
  const FlashSaleScreen({
    super.key,
    required this.service,
    required this.favorites,
  });

  final ProductService service;
  final FavoritesController favorites;

  @override
  State<FlashSaleScreen> createState() => _FlashSaleScreenState();
}

class _FlashSaleScreenState extends State<FlashSaleScreen> {
  late Future<List<Product>> _futureProducts;
  Timer? _timer;
  int _secondsRemaining = 3 * 3600 + 42 * 60 + 15; // 3h 42m 15s

  final List<Voucher> _vouchers = [
    const Voucher(
      code: 'FLASH50',
      title: 'Diskon Kilat 50%',
      discountText: 'Potongan 50% maks Rp50.000',
      minPurchase: 100000,
    ),
    const Voucher(
      code: 'FREESHIP',
      title: 'Bebas Ongkir Seluruh Negeri',
      discountText: 'Gratis Ongkir Rp0 Min. Belanja Rp0',
      minPurchase: 0,
    ),
    const Voucher(
      code: 'KASIR20',
      title: 'Voucher Belanja KatalogKu',
      discountText: 'Cashback 20% koin KatalogKu',
      minPurchase: 50000,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _futureProducts = widget.service.fetchProducts();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int totalSeconds) {
    final h = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$h : $m : $s';
  }

  void _claimVoucher(int index) {
    setState(() {
      final v = _vouchers[index];
      _vouchers[index] = v.copyWith(isClaimed: !v.isClaimed);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _vouchers[index].isClaimed
              ? 'Voucher ${_vouchers[index].code} berhasil diklaim!'
              : 'Klaim voucher ${_vouchers[index].code} dibatalkan.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Flash Sale & Voucher',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: FutureBuilder<List<Product>>(
        future: _futureProducts,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return MessageView(
              title: 'Gagal memuat Flash Sale',
              message: snapshot.error.toString(),
              icon: Icons.error_outline,
              action: () => setState(() {
                _futureProducts = widget.service.fetchProducts();
              }),
            );
          }
          final products = snapshot.data ?? [];
          // Take top 6 products for flash sale
          final flashProducts = products.take(6).toList();

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _futureProducts = widget.service.fetchProducts();
              });
            },
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Banner Timer Flash Sale
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'FLASH SALE BERAKHIR DALAM',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Diskon Spesial Hari Ini',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _formatTime(_secondsRemaining),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Voucher Section Title
                const Text(
                  'Voucher Tersedia',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                // Voucher List
                ..._vouchers.asMap().entries.map((entry) {
                  final index = entry.key;
                  final v = entry.value;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: v.isClaimed ? Colors.black : const Color(0xFFDDDDDD),
                        width: v.isClaimed ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.local_activity_outlined),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                v.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                v.discountText,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF666666),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () => _claimVoucher(index),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: v.isClaimed ? Colors.black : const Color(0xFFEEEEEE),
                            foregroundColor: v.isClaimed ? Colors.white : Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(v.isClaimed ? 'Terklain' : 'Klaim'),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 20),
                // Flash Sale Products Title
                const Text(
                  'Produk Flash Sale',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                // Grid of Flash Sale Products
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 260,
                  ),
                  itemCount: flashProducts.length,
                  itemBuilder: (context, index) {
                    final p = flashProducts[index];
                    return InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailScreen(
                            id: p.id,
                            service: widget.service,
                            favorites: widget.favorites,
                          ),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFEEEEEE)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  p.thumbnail,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: const Color(0xFFEEEEEE),
                                    child: const Center(
                                      child: Icon(Icons.image_not_supported),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              p.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '\$${(p.price * 0.7).toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '\$${p.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 11,
                                decoration: TextDecoration.lineThrough,
                                color: Color(0xFF888888),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
