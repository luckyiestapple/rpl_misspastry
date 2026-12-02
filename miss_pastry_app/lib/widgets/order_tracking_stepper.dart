import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../services/dummy_data_store.dart';

/// Stepper / timeline vertikal 5 tahap pelacakan pesanan (Revisi Poin 2).
class OrderTrackingStepper extends StatelessWidget {
  final String currentStatus;
  final String deliveryMethod;
  final String updatedAt;

  const OrderTrackingStepper({
    super.key,
    required this.currentStatus,
    required this.deliveryMethod,
    required this.updatedAt,
  });

  @override
  Widget build(BuildContext context) {
    final statuses = DummyDataStore.orderStatuses;
    final currentIndex = statuses.indexOf(currentStatus);

    final descriptions = <String, String>{
      'Menunggu Konfirmasi': 'Pesanan diterima dan menunggu konfirmasi toko.',
      'Dibayar': 'Pembayaran terverifikasi, masuk antrean dapur H-1.',
      'Dalam Produksi': 'Kue sedang diproses dan dipanggang di dapur.',
      'Siap Diambil/Dikirim': deliveryMethod == 'Ambil di Toko'
          ? 'Kue sudah siap diambil di outlet Miss Pastry.'
          : 'Kue sudah dikemas dan sedang dikirim kurir.',
      'Selesai': 'Pesanan telah diterima pelanggan dengan baik.',
    };

    return Column(
      children: List.generate(statuses.length, (index) {
        final stepName = statuses[index];
        final isCompleted = currentIndex >= index;
        final isCurrent = currentIndex == index;
        final isLast = index == statuses.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted
                        ? AppColors.primary
                        : Colors.grey.shade200,
                    border: isCurrent
                        ? Border.all(color: AppColors.accent, width: 3)
                        : null,
                  ),
                  child: Icon(
                    isCompleted ? Icons.check : Icons.circle,
                    size: isCompleted ? 14 : 8,
                    color: isCompleted ? Colors.white : Colors.grey.shade400,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 36,
                    color: currentIndex > index
                        ? AppColors.primary
                        : Colors.grey.shade300,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          stepName,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isCurrent || isCompleted
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: isCompleted
                                ? AppColors.textDark
                                : Colors.grey,
                          ),
                        ),
                        if (isCurrent)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              updatedAt,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      descriptions[stepName] ?? '',
                      style: TextStyle(
                        fontSize: 11,
                        color: isCompleted
                            ? AppColors.textBrown
                            : Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
