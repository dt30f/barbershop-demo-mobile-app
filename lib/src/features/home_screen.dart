import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../core/app_assets.dart';
import '../core/models.dart';
import '../widgets/barber_avatar.dart';
import '../widgets/branded_hero_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenBarber,
  });

  final AppController controller;
  final ValueChanged<PublicBarberSummary> onOpenBarber;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rescheduleCount = controller.bookings
        .where((booking) => booking.status == 'REQUIRES_RESCHEDULE')
        .length;
    final customerName = controller.session?.customer.firstName?.trim();
    final salon = controller.salonContact;
    final hasUpcomingBooking = controller.bookings.any(
      (booking) => booking.status == 'CONFIRMED' || booking.status == 'PENDING',
    );

    return RefreshIndicator(
      onRefresh: controller.loadHome,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          BrandedHeroCard(
            kicker: 'White-label salon',
            title: 'Izaberi barbera',
            subtitle:
                'Aplikacija je vezana za jedan salon, pa odmah vidis samo dostupne barbere tog salona.',
            trailing: Container(
              width: 72,
              height: 72,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Image.asset(
                AppAssets.logo,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            color: const Color(0xFFFFF3B4).withValues(alpha: 0.86),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    customerName?.isNotEmpty == true
                        ? 'Zdravo, $customerName'
                        : 'Dobrodosao nazad',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hasUpcomingBooking
                        ? 'Imas buduce termine u aplikaciji. Ako zelis novu rezervaciju, prvo izaberi barbera ispod.'
                        : 'Izaberi svog barbera, pa zatim uslugu i slobodan termin koji ti odgovara.',
                  ),
                  if (salon != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.place_rounded,
                            size: 18,
                            color: Color(0xFF313E17),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              salon.address,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = (constraints.maxWidth - 12) / 2;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: _HomeStatCard(
                      label: 'Barberi',
                      value: '${controller.barbers.length}',
                      tone: const Color(0xFF313E17),
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _HomeStatCard(
                      label: 'Buduci termini',
                      value: '${controller.bookings.length}',
                      tone: const Color(0xFF4C5C2D),
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _HomeStatCard(
                      label: 'Reschedule',
                      value: '$rescheduleCount',
                      tone: const Color(0xFF1B0C0C),
                      accent: const Color(0xFFFFDE42),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          if (rescheduleCount > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Potrebno je ponovno zakazivanje',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Imas $rescheduleCount termin(a) koji vise ne mogu da se odrze u planiranom slotu. Izaberi drugog barbera i novi slobodan termin.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (controller.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(controller.errorMessage!),
                ),
              ),
            ),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tvoj salon tim',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontSize: 28,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Odaberi konkretnog barbera da vidis usluge i slobodne slotove.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: const Color(0xFF313E17).withValues(alpha: 0.12),
                  ),
                ),
                child: Text(
                  '${controller.barbers.length} dostupna',
                  style: theme.textTheme.labelLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...controller.barbers.map(
            (barber) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => onOpenBarber(barber),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        const BarberAvatar(size: 74),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                barber.displayName,
                                style: theme.textTheme.titleLarge,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                barber.level?.isNotEmpty == true
                                    ? barber.level!
                                    : 'Barber',
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _InfoChip(
                                    icon: Icons.cut_rounded,
                                    label: '${barber.activeServicesCount} usluga',
                                  ),
                                  _InfoChip(
                                    icon: Icons.calendar_today_rounded,
                                    label: 'Zakazivanje po barberu',
                                    background: const Color(0xFF313E17)
                                        .withValues(alpha: 0.08),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFDE42).withValues(alpha: 0.30),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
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

class _HomeStatCard extends StatelessWidget {
  const _HomeStatCard({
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
            color: tone.withValues(alpha: 0.18),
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

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    this.background,
  });

  final IconData icon;
  final String label;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: background ?? const Color(0xFFFFDE42).withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: const Color(0xFF313E17),
          ),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }
}
