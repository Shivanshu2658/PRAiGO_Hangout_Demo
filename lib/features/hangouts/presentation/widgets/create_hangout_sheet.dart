import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:praigo_hangout/core/constants/app_colors.dart';
import 'package:praigo_hangout/core/constants/hangout_constants.dart';
import 'package:praigo_hangout/core/errors/hangout_exception.dart';
import 'package:praigo_hangout/core/utils/date_time_formatter.dart';
import 'package:praigo_hangout/features/hangouts/application/hangout_providers.dart';

// bottom sheet form to create a new hangout
class CreateHangoutSheet extends ConsumerStatefulWidget {
  const CreateHangoutSheet({super.key});

  @override
  ConsumerState<CreateHangoutSheet> createState() => _CreateHangoutSheetState();
}

class _CreateHangoutSheetState extends ConsumerState<CreateHangoutSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _maxParticipantsController = TextEditingController(
    text: HangoutConstants.defaultMaxParticipants.toString(),
  );

  late DateTime _selectedStartTime;
  String? _startTimeError;
  String? _submissionError;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedStartTime = DateTime.now().add(const Duration(minutes: 30));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _maxParticipantsController.dispose();
    super.dispose();
  }

  void _applyQuickOffset(Duration offset) {
    setState(() {
      _selectedStartTime = DateTime.now().add(offset);
      _startTimeError = null;
      _submissionError = null;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedStartTime.isBefore(now) ? now : _selectedStartTime,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (picked == null || !mounted) return;

    setState(() {
      _selectedStartTime = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _selectedStartTime.hour,
        _selectedStartTime.minute,
      );
      _validateStartTime();
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedStartTime),
    );
    if (picked == null || !mounted) return;

    setState(() {
      _selectedStartTime = DateTime(
        _selectedStartTime.year,
        _selectedStartTime.month,
        _selectedStartTime.day,
        picked.hour,
        picked.minute,
      );
      _validateStartTime();
    });
  }

  bool _validateStartTime() {
    if (!_selectedStartTime.isAfter(DateTime.now())) {
      _startTimeError = 'Start time must be in the future.';
      return false;
    }
    _startTimeError = null;
    return true;
  }

  void _adjustMaxParticipants(int delta) {
    final current =
        int.tryParse(_maxParticipantsController.text.trim()) ??
        HangoutConstants.defaultMaxParticipants;
    final next = (current + delta).clamp(
      1,
      HangoutConstants.maxAllowedParticipants,
    );
    _maxParticipantsController.text = next.toString();
  }

  Future<void> _submit() async {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final isTimeValid = _validateStartTime();
    setState(() {
      _submissionError = null;
    });

    if (!isFormValid || !isTimeValid) {
      return;
    }

    final maxParticipants = int.parse(_maxParticipantsController.text.trim());

    setState(() {
      _isSubmitting = true;
    });

    try {
      await ref
          .read(hangoutFeedProvider.notifier)
          .createHangout(
            title: _titleController.text.trim(),
            location: _locationController.text.trim(),
            startTime: _selectedStartTime,
            maxParticipants: maxParticipants,
          );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on HangoutException catch (error) {
      if (!mounted) return;
      setState(() {
        _submissionError = error.message;
        _isSubmitting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submissionError = 'Could not create hangout. Please try again.';
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Start a Hangout',
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.headingText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'You will be added as the first participant.',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'Close',
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Hangout title',
                    hintText: 'e.g. Chai & Samosas, Pickup Football',
                    prefixIcon: Icon(Icons.celebration_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a hangout title.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _locationController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Place / Location',
                    hintText: 'e.g. Central Canteen Lawn, Library 2F',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a campus location.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  'Start date & time',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.headingText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('+20 min'),
                      onPressed: () =>
                          _applyQuickOffset(const Duration(minutes: 20)),
                    ),
                    ActionChip(
                      label: const Text('+45 min'),
                      onPressed: () =>
                          _applyQuickOffset(const Duration(minutes: 45)),
                    ),
                    ActionChip(
                      label: const Text('+1 hr'),
                      onPressed: () =>
                          _applyQuickOffset(const Duration(hours: 1)),
                    ),
                    ActionChip(
                      label: const Text('+2 hrs'),
                      onPressed: () =>
                          _applyQuickOffset(const Duration(hours: 2)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                        ),
                        label: Text(
                          DateTimeFormatter.formatDate(_selectedStartTime),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickTime,
                        icon: const Icon(Icons.access_time_rounded, size: 18),
                        label: Text(
                          DateTimeFormatter.formatTime(_selectedStartTime),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_startTimeError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _startTimeError!,
                    style: textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _maxParticipantsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Max participants',
                          prefixIcon: Icon(Icons.groups_outlined),
                        ),
                        validator: (value) {
                          final parsed = int.tryParse(value?.trim() ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Enter a number greater than 0.';
                          }
                          if (parsed >
                              HangoutConstants.maxAllowedParticipants) {
                            return 'Max is '
                                '${HangoutConstants.maxAllowedParticipants}.';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: IconButton.outlined(
                        onPressed: () => _adjustMaxParticipants(-1),
                        icon: const Icon(Icons.remove_rounded),
                        tooltip: 'Decrease capacity',
                      ),
                    ),
                    const SizedBox(width: 4),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: IconButton.outlined(
                        onPressed: () => _adjustMaxParticipants(1),
                        icon: const Icon(Icons.add_rounded),
                        tooltip: 'Increase capacity',
                      ),
                    ),
                  ],
                ),
                if (_submissionError != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _submissionError!,
                      style: textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.buttonText,
                          ),
                        )
                      : const Text('Create Hangout'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
