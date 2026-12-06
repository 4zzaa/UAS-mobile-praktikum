import 'package:flutter/material.dart';
import '../models/app_notification.dart';
import '../widgets/async_states.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final List<AppNotification> _notifications = [
    const AppNotification(
      id: '1',
      title: '🔥 Flash Sale Telah Dimulai!',
      message: 'Diskon kilat hingga 70% untuk produk pilihan hari ini. Cek sekarang sebelum kehabisan!',
      time: '10 menit lalu',
      isRead: false,
    ),
    const AppNotification(
      id: '2',
      title: '🎟️ Voucher Baru Diklaim',
      message: 'Voucher DISKON50 berhasil disimpan ke dompet voucher Anda. Gunakan saat checkout.',
      time: '1 jam lalu',
      isRead: false,
    ),
    const AppNotification(
      id: '3',
      title: '📦 Status Pesanan Diperbarui',
      message: 'Pesanan #KTI-8829 sedang dalam perjalanan kurir menuju alamat Anda.',
      time: 'Kemarin',
      isRead: true,
    ),
    const AppNotification(
      id: '4',
      title: '✨ Selamat Datang di KatalogKu',
      message: 'Temukan produk berkualitas dengan harga terbaik hanya di KatalogKu UAS Semester 5.',
      time: '2 hari lalu',
      isRead: true,
    ),
  ];

  void _markAllAsRead() {
    setState(() {
      for (int i = 0; i < _notifications.length; i++) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua notifikasi ditandai telah dibaca.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _toggleRead(int index) {
    setState(() {
      final n = _notifications[index];
      _notifications[index] = n.copyWith(isRead: !n.isRead);
    });
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text(
              'Notifikasi',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            if (unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$unreadCount baru',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: const Text(
                'Tandai Baca',
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _notifications.isEmpty
          ? const MessageView(
              title: 'Tidak ada notifikasi',
              message: 'Semua informasi terbaru akan muncul di sini.',
              icon: Icons.notifications_off_outlined,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: _notifications.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final n = _notifications[index];
                return InkWell(
                  onTap: () => _toggleRead(index),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: n.isRead ? Colors.white : const Color(0xFFF0F0F0),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: n.isRead ? const Color(0xFFEEEEEE) : Colors.black,
                        width: n.isRead ? 1 : 1.5,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            n.isRead
                                ? Icons.notifications_none_rounded
                                : Icons.notifications_active_rounded,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      n.title,
                                      style: TextStyle(
                                        fontWeight: n.isRead
                                            ? FontWeight.w700
                                            : FontWeight.w900,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    n.time,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF777777),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                n.message,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF444444),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
