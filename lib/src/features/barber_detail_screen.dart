import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app/app_controller.dart';
import '../core/models.dart';
import '../widgets/barber_avatar.dart';
import '../widgets/branded_hero_card.dart';

class BarberDetailScreen extends StatefulWidget {
  const BarberDetailScreen({
    super.key,
    required this.controller,
    required this.barber,
    required this.onOpenMyBookings,
  });

  final AppController controller;
  final PublicBarberSummary barber;
  final VoidCallback onOpenMyBookings;

  @override
  State<BarberDetailScreen> createState() => _BarberDetailScreenState();
}

class _BarberDetailScreenState extends State<BarberDetailScreen> {
  static const int _maxAdvanceDays = 14;

  PublicBarberDetail? _detail;
  PublicBarberService? _selectedService;
  AvailabilityResult? _availability;
  bool _loading = true;
  bool _booking = false;
  String? _error;
  String? _availabilityError;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final detail = await widget.controller.loadBarberDetail(widget.barber.id);
      setState(() {
        _detail = detail;
        _selectedService = detail.services.isNotEmpty ? detail.services.first : null;
      });
      await _loadAvailability();
    } catch (error) {
      setState(() {
        _error = error.toString();
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _loadAvailability() async {
    final service = _selectedService;
    if (service == null) {
      setState(() {
        _availability = null;
        _availabilityError = null;
      });
      return;
    }

    try {
      final result = await widget.controller.loadAvailability(
        barberId: widget.barber.id,
        barberServiceId: service.barberServiceId,
        date: DateFormat('yyyy-MM-dd').format(_selectedDate),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _availability = result;
        _availabilityError = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _availability = null;
        _availabilityError = error.toString();
      });
    }
  }

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool get _canGoToPreviousDay {
    final normalized = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    return !normalized.isAtSameMomentAs(_today);
  }

  bool get _canGoToNextDay {
    final lastAllowed = _today.add(const Duration(days: _maxAdvanceDays));
    final normalized = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    return normalized.isBefore(lastAllowed);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: _today,
      lastDate: _today.add(const Duration(days: _maxAdvanceDays)),
    );

    if (picked == null) {
      return;
    }

    setState(() {
      _selectedDate = picked;
    });
    await _loadAvailability();
  }

  Future<void> _changeDay(int delta) async {
    final candidate = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day + delta,
    );

    if (candidate.isBefore(_today) ||
        candidate.isAfter(_today.add(const Duration(days: _maxAdvanceDays)))) {
      return;
    }

    setState(() {
      _selectedDate = candidate;
    });
    await _loadAvailability();
  }

  Future<bool> _confirmBooking(AvailabilitySlot slot) async {
    final service = _selectedService;
    if (service == null) {
      return false;
    }

    final localStart = DateTime.parse(slot.startAt).toLocal();
    final localEnd = DateTime.parse(slot.endAt).toLocal();

    final result = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Potvrdi termin',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.barber.displayName),
                        const SizedBox(height: 8),
                        Text(service.serviceName),
                        const SizedBox(height: 8),
                        Text(
                          '${DateFormat('dd.MM.yyyy').format(localStart)} | ${DateFormat('HH:mm').format(localStart)} - ${DateFormat('HH:mm').format(localEnd)}',
                        ),
                        const SizedBox(height: 8),
                        Text('${service.priceAmount} ${service.currency}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Nazad'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Potvrdi booking'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    return result ?? false;
  }

  Future<void> _bookSlot(AvailabilitySlot slot) async {
    final confirmed = await _confirmBooking(slot);
    if (!confirmed) {
      return;
    }

    setState(() {
      _booking = true;
    });

    final message = await widget.controller.createAppointment(
      barberId: widget.barber.id,
      barberServiceId: _selectedService!.barberServiceId,
      startAt: slot.startAt,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _booking = false;
    });

    if (message == null) {
      await _loadAvailability();
      if (!mounted) {
        return;
      }
      await _showBookingSuccess(slot);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Future<void> _showBookingSuccess(AvailabilitySlot slot) async {
    final service = _selectedService;
    if (service == null) {
      return;
    }

    final localStart = DateTime.parse(slot.startAt).toLocal();
    final localEnd = DateTime.parse(slot.endAt).toLocal();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4C5C2D),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Color(0xFFFFDE42),
                    size: 36,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Termin je zakazan',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Tvoj termin je potvrdjen i sada se nalazi u sekciji My bookings.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.barber.displayName,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(service.serviceName),
                        const SizedBox(height: 8),
                        Text(
                          '${DateFormat('dd.MM.yyyy').format(localStart)} | ${DateFormat('HH:mm').format(localStart)} - ${DateFormat('HH:mm').format(localEnd)}',
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${service.priceAmount} ${service.currency}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: const Text('Ostani ovde'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          Navigator.of(context).pop();
                          widget.onOpenMyBookings();
                        },
                        child: const Text('Idi na My bookings'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String get _dateTitle {
    if (DateUtils.isSameDay(_selectedDate, _today)) {
      return 'Danas';
    }

    if (DateUtils.isSameDay(_selectedDate, _today.add(const Duration(days: 1)))) {
      return 'Sutra';
    }

    return DateFormat('EEEE', 'sr_RS').format(_selectedDate);
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;

    return Scaffold(
      appBar: AppBar(title: Text(widget.barber.displayName)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : detail == null
                  ? const Center(child: Text('Barber detalji nisu dostupni.'))
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        BrandedHeroCard(
                          kicker: detail.level?.isNotEmpty ?? false
                              ? detail.level!
                              : 'Barber profile',
                          title: detail.displayName,
                          subtitle: detail.bio?.isNotEmpty ?? false
                              ? detail.bio!
                              : 'Izaberi uslugu, pa zatim termin koji ti najvise odgovara.',
                          trailing: const BarberAvatar(
                            size: 86,
                            borderRadius: BorderRadius.all(Radius.circular(24)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Izaberi uslugu',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        ...detail.services.map(
                          (service) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Card(
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(16),
                                leading: Icon(
                                  _selectedService?.barberServiceId == service.barberServiceId
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_off_rounded,
                                  color:
                                      _selectedService?.barberServiceId == service.barberServiceId
                                          ? const Color(0xFF4C5C2D)
                                          : const Color(0xFF313E17),
                                ),
                                title: Text(service.serviceName),
                                subtitle: Text(
                                  '${service.priceAmount} ${service.currency} | ${service.durationMinutes} min',
                                ),
                                onTap: () async {
                                  setState(() {
                                    _selectedService = service;
                                  });
                                  await _loadAvailability();
                                },
                              ),
                            ),
                          ),
                        ),
                        if (_selectedService != null) ...[
                          const SizedBox(height: 4),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Izabrana usluga',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(_selectedService!.serviceName),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${_selectedService!.priceAmount} ${_selectedService!.currency} | ${_selectedService!.durationMinutes} min',
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFDE42).withValues(alpha: 0.22),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      'Prvo potvrdi uslugu, zatim izaberi slobodan slot ispod.',
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Datum termina',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$_dateTitle | ${DateFormat('dd.MM.yyyy').format(_selectedDate)}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed:
                                          _canGoToPreviousDay ? () => _changeDay(-1) : null,
                                      icon: const Icon(Icons.chevron_left_rounded),
                                    ),
                                    Expanded(
                                      child: FilledButton.tonal(
                                        onPressed: _pickDate,
                                        child: Text(
                                          'Promeni datum',
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: _canGoToNextDay ? () => _changeDay(1) : null,
                                      icon: const Icon(Icons.chevron_right_rounded),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Slobodni termini',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        if (_availabilityError != null)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Termini trenutno nisu dostupni',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(_availabilityError!),
                                ],
                              ),
                            ),
                          )
                        else if (_availability == null)
                          const Card(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('Izaberi uslugu da bi video termine.'),
                            ),
                          )
                        else if (_availability!.slots.isEmpty)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Nema slobodnih termina',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _availability!.message ??
                                        'Nema slobodnih termina za izabrani dan.',
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: _availability!.slots.map((slot) {
                                  final timeLabel = DateFormat('HH:mm')
                                      .format(DateTime.parse(slot.startAt).toLocal());
                                  return FilledButton.tonal(
                                    onPressed: _booking ? null : () => _bookSlot(slot),
                                    child: Text(timeLabel),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                      ],
                    ),
    );
  }
}
