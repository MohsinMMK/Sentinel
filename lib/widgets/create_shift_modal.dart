import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../controllers/app_controller.dart';
import '../models/models.dart';
import 'glass_card.dart';

class CreateShiftModal extends StatefulWidget {
  final AppController controller;

  const CreateShiftModal({super.key, required this.controller});

  @override
  State<CreateShiftModal> createState() => _CreateShiftModalState();
}

class _CreateShiftModalState extends State<CreateShiftModal> {
  final _roleController = TextEditingController();
  final _locationController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  String? _selectedColleagueId;
  String _selectedColor = 'indigo';

  Color _getColor(String? colorName, ColorScheme colorScheme) {
    return switch (colorName) {
      'indigo' => colorScheme.primary,
      'emerald' => const Color(0xFF10B981),
      'amber' => const Color(0xFFF59E0B),
      'rose' => colorScheme.error,
      'purple' => colorScheme.secondary,
      _ => colorScheme.outline,
    };
  }

  Future<void> _pickDate(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickStartTime(BuildContext context) async {
    final time = await showTimePicker(
      context: context,
      initialTime: _startTime ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (time != null) setState(() => _startTime = time);
  }

  Future<void> _pickEndTime(BuildContext context) async {
    final time = await showTimePicker(
      context: context,
      initialTime: _endTime ?? const TimeOfDay(hour: 16, minute: 0),
    );
    if (time != null) setState(() => _endTime = time);
  }

  void _submit() {
    if (_roleController.text.isEmpty || _locationController.text.isEmpty ||
        _selectedDate == null || _startTime == null || _endTime == null) return;

    final startTime = DateTime(
      _selectedDate!.year, _selectedDate!.month, _selectedDate!.day,
      _startTime!.hour, _startTime!.minute,
    );
    final endTime = DateTime(
      _selectedDate!.year, _selectedDate!.month, _selectedDate!.day,
      _endTime!.hour, _endTime!.minute,
    );

    widget.controller.createShift(
      role: _roleController.text,
      location: _locationController.text,
      startTime: startTime,
      endTime: endTime,
      colorName: _selectedColor,
      colleagueId: _selectedColleagueId,
    );
    widget.controller.closeCreateShift();
  }

  @override
  void dispose() {
    _roleController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: () => widget.controller.closeCreateShift(),
      child: Container(
        color: colorScheme.scrim.withOpacity(0.5),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: () {},
                child: GlassCard(
                  backgroundColor: theme.brightness == Brightness.dark
                      ? colorScheme.surfaceContainerHighest.withOpacity(0.95)
                      : colorScheme.surface.withOpacity(0.95),
                  padding: const EdgeInsets.all(24),
                  borderRadius: 32,
                  margin: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.85,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 6,
                              decoration: BoxDecoration(
                                color: colorScheme.outline.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Icon(Icons.add_circle, color: colorScheme.primary),
                              const SizedBox(width: 12),
                              Text(
                                'Create Shift',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          // Role
                          _buildTextField('Role', 'e.g. Lobby Concierge', _roleController, colorScheme, theme),
                          const SizedBox(height: 16),
                          // Location
                          _buildTextField('Location', 'e.g. Main Desk', _locationController, colorScheme, theme),
                          const SizedBox(height: 16),
                          // Date
                          _buildPickerRow(
                            'DATE',
                            _selectedDate != null
                                ? DateFormat('MMM d, yyyy').format(_selectedDate!)
                                : 'Select Date',
                            Icons.calendar_today,
                            () => _pickDate(context),
                            colorScheme,
                            theme,
                          ),
                          const SizedBox(height: 12),
                          // Start / End time
                          Row(
                            children: [
                              Expanded(
                                child: _buildPickerRow(
                                  'START',
                                  _startTime != null ? _startTime!.format(context) : 'Start',
                                  Icons.access_time,
                                  () => _pickStartTime(context),
                                  colorScheme,
                                  theme,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildPickerRow(
                                  'END',
                                  _endTime != null ? _endTime!.format(context) : 'End',
                                  Icons.access_time,
                                  () => _pickEndTime(context),
                                  colorScheme,
                                  theme,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Assign to
                          Text(
                            'ASSIGN TO',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: colorScheme.onSurfaceVariant,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String?>(
                                value: _selectedColleagueId,
                                isExpanded: true,
                                hint: Text('Unassigned', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                                dropdownColor: colorScheme.surfaceContainerHighest,
                                items: [
                                  DropdownMenuItem<String?>(
                                    value: null,
                                    child: Text('Unassigned', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                                  ),
                                  ...widget.controller.colleagues.map((c) {
                                    return DropdownMenuItem<String?>(
                                      value: c.id,
                                      child: Text(c.name),
                                    );
                                  }),
                                ],
                                onChanged: (v) => setState(() => _selectedColleagueId = v),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Color tag
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'COLOR TAG',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: colorScheme.onSurfaceVariant,
                                    letterSpacing: 1,
                                  ),
                                ),
                                Row(
                                  children: widget.controller.shiftColors.map((c) {
                                    final isSelected = _selectedColor == c;
                                    return GestureDetector(
                                      onTap: () => setState(() => _selectedColor = c),
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        margin: const EdgeInsets.only(left: 8),
                                        decoration: BoxDecoration(
                                          color: _getColor(c, colorScheme),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isSelected ? colorScheme.onSurface : Colors.transparent,
                                            width: 3,
                                          ),
                                          boxShadow: isSelected
                                              ? [BoxShadow(color: _getColor(c, colorScheme).withOpacity(0.4), blurRadius: 8)]
                                              : null,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Create button
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _submit,
                              child: const Text(
                                'Create Shift',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String hint, TextEditingController ctrl, ColorScheme colorScheme, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: colorScheme.onSurfaceVariant,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
          ),
          child: TextField(
            controller: ctrl,
            style: TextStyle(color: colorScheme.onSurface),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPickerRow(String label, String value, IconData icon, VoidCallback onTap, ColorScheme colorScheme, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: colorScheme.onSurfaceVariant,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
