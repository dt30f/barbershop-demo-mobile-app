import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../core/app_assets.dart';
import '../widgets/branded_hero_card.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            BrandedHeroCard(
              kicker: 'Dobrodosao',
              title: 'Customer login',
              subtitle:
                  'MVP login bez pravog OTP-a. Unesi broj telefona i po potrebi ime da bi usao u aplikaciju.',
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
            const SizedBox(height: 22),
            Card(
              color: const Color(0xFFFFF3B4).withValues(alpha: 0.86),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Brz ulazak u aplikaciju',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Za MVP je dovoljan broj telefona. Ime i prezime su opciono, ali pomazu da tvoji termini budu pregledniji.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: const [
                _LoginHintChip(
                  icon: Icons.phone_android_rounded,
                  label: 'Bez OTP koda',
                ),
                _LoginHintChip(
                  icon: Icons.schedule_rounded,
                  label: 'Brzo zakazivanje',
                ),
                _LoginHintChip(
                  icon: Icons.content_cut_rounded,
                  label: 'Jedan salon, svi barberi',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Prijava',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Unesi podatke ispod da bi nastavio na listu barbera.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Broj telefona',
                        hintText: '+3816...',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _firstNameController,
                      decoration: const InputDecoration(labelText: 'Ime'),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _lastNameController,
                      decoration: const InputDecoration(labelText: 'Prezime'),
                    ),
                    const SizedBox(height: 18),
                    if (widget.controller.errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          widget.controller.errorMessage!,
                          style: TextStyle(color: Theme.of(context).colorScheme.error),
                        ),
                      ),
                    FilledButton(
                      onPressed: widget.controller.isBusy
                          ? null
                          : () {
                              widget.controller.login(
                                phoneNumber: _phoneController.text.trim(),
                                firstName: _firstNameController.text.trim(),
                                lastName: _lastNameController.text.trim(),
                              );
                            },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      child: Text(widget.controller.isBusy ? 'Prijava...' : 'Nastavi'),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Posle prijave odmah biras barbera, zatim uslugu i slobodan termin.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginHintChip extends StatelessWidget {
  const _LoginHintChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: const Color(0xFF313E17).withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: const Color(0xFF313E17),
          ),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}
