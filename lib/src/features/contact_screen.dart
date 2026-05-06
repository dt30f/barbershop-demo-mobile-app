import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../core/app_assets.dart';
import '../widgets/branded_hero_card.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key, required this.controller});

  final AppController controller;

  static const _dayLabels = {
    0: 'Ponedeljak',
    1: 'Utorak',
    2: 'Sreda',
    3: 'Cetvrtak',
    4: 'Petak',
    5: 'Subota',
    6: 'Nedelja',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final salon = controller.salonContact;
    final activeDays = salon?.workingHours.where((item) => item.isActive).length ?? 0;

    if (salon == null) {
      return const Center(child: Text('Salon podaci nisu dostupni.'));
    }

    return RefreshIndicator(
      onRefresh: controller.loadHome,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          BrandedHeroCard(
            kicker: 'Kontakt salon',
            title: 'Contact',
            subtitle:
                'Jedno mesto za telefon, adresu i radno vreme salona.',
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
                    child: _ContactStatCard(
                      label: 'Aktivni dani',
                      value: '$activeDays',
                      tone: const Color(0xFF313E17),
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _ContactStatCard(
                      label: 'Slot granularity',
                      value: '${salon.slotGranularityMinutes}m',
                      tone: const Color(0xFF4C5C2D),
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
                    'Sve informacije o salonu na jednom mestu',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ovde brzo proveravas gde se salon nalazi, kako da ga pozoves i kada radi tokom nedelje.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(salon.displayName, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  _ContactInfoRow(
                    icon: Icons.call_rounded,
                    label: 'Telefon',
                    value: salon.phone,
                  ),
                  const SizedBox(height: 12),
                  _ContactInfoRow(
                    icon: Icons.place_rounded,
                    label: 'Adresa',
                    value: salon.address,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Radno vreme', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 14),
                  ...salon.workingHours.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: item.isActive
                              ? const Color(0xFF4C5C2D).withValues(alpha: 0.08)
                              : const Color(0xFF1B0C0C).withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(_dayLabels[item.dayOfWeek] ?? 'Dan ${item.dayOfWeek}'),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              item.isActive
                                  ? '${item.startTimeLocal.substring(0, 5)} - ${item.endTimeLocal.substring(0, 5)}'
                                  : 'Ne radi',
                              textAlign: TextAlign.right,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactStatCard extends StatelessWidget {
  const _ContactStatCard({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final String value;
  final Color tone;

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
              color: Colors.white,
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

class _ContactInfoRow extends StatelessWidget {
  const _ContactInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFFFDE42).withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 18,
            color: const Color(0xFF313E17),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              Text(value),
            ],
          ),
        ),
      ],
    );
  }
}
