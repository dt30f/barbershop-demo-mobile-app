import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app/app_controller.dart';
import '../core/models.dart';
import '../widgets/branded_hero_card.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key, required this.controller});

  final AppController controller;

  Color _statusColor(BuildContext context, String status) {
    switch (status) {
      case 'CONFIRMED':
        return const Color(0xFFD9F3D9);
      case 'REQUIRES_RESCHEDULE':
        return const Color(0xFFF7D7D7);
      case 'COMPLETED':
        return const Color(0xFFFFE8B2);
      case 'CANCELLED':
        return const Color(0xFFE8E0D5);
      default:
        return const Color(0xFFECE7DA);
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'CONFIRMED':
        return 'Potvrdjen';
      case 'PENDING':
        return 'Na cekanju';
      case 'REQUIRES_RESCHEDULE':
        return 'Potreban novi termin';
      case 'COMPLETED':
        return 'Zavrsen';
      case 'CANCELLED':
        return 'Otkazan';
      case 'NO_SHOW':
        return 'Nije dosao';
      default:
        return status;
    }
  }

  Color _statusTextColor(String status) {
    switch (status) {
      case 'REQUIRES_RESCHEDULE':
        return const Color(0xFF8A1C1C);
      case 'CONFIRMED':
        return const Color(0xFF1E5C28);
      case 'COMPLETED':
        return const Color(0xFF7A5200);
      default:
        return const Color(0xFF1B0C0C);
    }
  }

  Future<void> _cancel(BuildContext context, CustomerAppointment appointment) async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Otkazi termin?'),
          content: const Text(
            'Termin mozes da otkazes samo ako si vise od 24h pre pocetka. Zelis li da nastavis?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Odustani'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Otkazi'),
            ),
          ],
        );
      },
    );

    if (shouldCancel != true) {
      return;
    }

    final message = await controller.cancelAppointment(appointment.id);
    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message ?? 'Termin je otkazan.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final needsReschedule = controller.bookings
        .where((booking) => booking.status == 'REQUIRES_RESCHEDULE')
        .toList();
    final cancellableBookings = controller.bookings
        .where((booking) => booking.canCancel)
        .length;

    return RefreshIndicator(
      onRefresh: controller.loadBookings,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          BrandedHeroCard(
            kicker: 'Tvoji termini',
            title: 'My bookings',
            subtitle:
                'Ovde se prikazuju samo buduci termini, bez istorije prethodnih poseta.',
            trailing: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.event_available_rounded,
                color: Color(0xFFFFDE42),
              ),
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = (constraints.maxWidth - 12) / 2;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: _BookingStatCard(
                      label: 'Buduci termini',
                      value: '${controller.bookings.length}',
                      tone: const Color(0xFF313E17),
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _BookingStatCard(
                      label: 'Za otkazivanje',
                      value: '$cancellableBookings',
                      tone: const Color(0xFF4C5C2D),
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _BookingStatCard(
                      label: 'Reschedule',
                      value: '${needsReschedule.length}',
                      tone: const Color(0xFF1B0C0C),
                      accent: const Color(0xFFFFDE42),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Card(
            color: const Color(0xFFFFF3B4).withValues(alpha: 0.86),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.bookings.isEmpty
                        ? 'Jos nema aktivnih rezervacija'
                        : 'Sve tvoje naredne posete su na jednom mestu',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    needsReschedule.isNotEmpty
                        ? 'Imas termin koji trazi novu rezervaciju. Vrati se na listu barbera i izaberi novi slot.'
                        : 'Ovde mozes brzo da proveris status, vreme termina i da po potrebi otkazes rezervaciju na vreme.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (needsReschedule.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jedan ili vise termina traze novo zakazivanje',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Barber vise nije dostupan za originalni termin. Izaberi drugog barbera i novi slobodan slot u aplikaciji.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (controller.bookings.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Jos nema buducih termina',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Kada zakazes termin, ovde ces videti datum, uslugu, barbera i status rezervacije.',
                    ),
                  ],
                ),
              ),
            ),
          ...controller.bookings.map(
            (booking) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final detailsWidth = constraints.maxWidth > 320
                              ? constraints.maxWidth - 150
                              : constraints.maxWidth;

                          return Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.start,
                            children: [
                              SizedBox(
                                width: detailsWidth,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      booking.serviceName,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      booking.barberName,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              Chip(
                                backgroundColor: _statusColor(context, booking.status),
                                label: Text(
                                  _statusLabel(booking.status),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: _statusTextColor(booking.status),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4C5C2D).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.schedule_rounded, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  'Termin',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              DateFormat('dd.MM.yyyy').format(
                                DateTime.parse(booking.startAt).toLocal(),
                              ),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${DateFormat('HH:mm').format(DateTime.parse(booking.startAt).toLocal())} - ${DateFormat('HH:mm').format(DateTime.parse(booking.endAt).toLocal())}',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFDE42).withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${booking.priceAmount} ${booking.currency}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (booking.canCancel)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF313E17).withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Moze otkazivanje',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                        ],
                      ),
                      if (booking.status == 'REQUIRES_RESCHEDULE') ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .errorContainer
                                .withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            'Ovaj termin ne moze da se odrzi u originalnom slotu. Vrati se na listu barbera i izaberi novi termin.',
                            style: TextStyle(
                              color: theme.colorScheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      if (booking.canCancel) ...[
                        const SizedBox(height: 14),
                        OutlinedButton(
                          onPressed: () => _cancel(context, booking),
                          child: const Text('Otkazi termin'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingStatCard extends StatelessWidget {
  const _BookingStatCard({
    required this.label,
    required this.value,
    required this.tone,
    this.accent = Colors.white,
  });

  final String label;
  final String value;
  final Color tone;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: tone.withValues(alpha: 0.16),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: accent,
              fontSize: 28,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
        ],
      ),
    );
  }
}
