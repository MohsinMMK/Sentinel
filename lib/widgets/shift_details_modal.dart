import 'dart:ui';
import 'package:flutter/material.dart';
import '../controllers/app_controller.dart';
import '../models/models.dart';
import 'glass_card.dart';

class ShiftDetailsModal extends StatelessWidget {

  const ShiftDetailsModal({super.key, required this.controller});
  final AppController controller;

  Color _getColor(String? colorName, ColorScheme colorScheme) => switch (colorName) {
      'indigo' => colorScheme.primary,
      'emerald' => const Color(0xFF10B981),
      'amber' => const Color(0xFFF59E0B),
      'rose' => colorScheme.error,
      'purple' => colorScheme.secondary,
      _ => colorScheme.outline,
    };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final shift = controller.selectedShift;
    
    if (shift == null) return const SizedBox.shrink();

    final color = _getColor(shift.color, colorScheme);
    
    return GestureDetector(
      onTap: controller.closeShiftDetails,
      child: ColoredBox(
        color: colorScheme.scrim.withValues(alpha: 0.5),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: () {}, // Prevent tap from closing
                child: GlassCard(
                  backgroundColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.95),
                  padding: const EdgeInsets.all(24),
                  borderRadius: 32,
                  margin: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.8,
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
                                color: colorScheme.outline.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      shift.role,
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w900,
                                        color: color,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          size: 16,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          shift.location,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: colorScheme.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: colorScheme.outline.withValues(alpha: 0.5),
                                      ),
                                    ),
                                    child: Text(
                                      shift.date,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                        color: colorScheme.onSurfaceVariant,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    shift.time,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          // Color Selector
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: colorScheme.outline.withValues(alpha: 0.3),
                              ),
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
                                  children: controller.shiftColors.map((c) {
                                    final isSelected = (shift.color ?? 'slate') == c;
                                    return GestureDetector(
                                      onTap: () => controller.updateShiftColor(shift.id, c),
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        margin: const EdgeInsets.only(left: 8),
                                        decoration: BoxDecoration(
                                          color: _getColor(c, colorScheme),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isSelected 
                                              ? colorScheme.onSurface
                                              : Colors.transparent,
                                            width: 3,
                                          ),
                                          boxShadow: isSelected ? [
                                            BoxShadow(
                                              color: _getColor(c, colorScheme).withValues(alpha: 0.4),
                                              blurRadius: 8,
                                            ),
                                          ] : null,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Tasks Section
                          Text(
                            'ASSIGNED TASKS',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: colorScheme.onSurfaceVariant,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (shift.tasks != null)
                            ...shift.tasks!.map((task) => _TaskItem(
                              task: task,
                              shiftId: shift.id,
                              controller: controller,
                              canEdit: controller.hasPermission(Permission.manageTasks),
                            )),
                          const SizedBox(height: 12),
                          if (controller.hasPermission(Permission.manageTasks))
                          // Add Task Input
                          Row(
                            children: [
                              Expanded(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.8),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: colorScheme.outline.withValues(alpha: 0.5),
                                    ),
                                  ),
                                  child: TextField(
                                    onSubmitted: (value) {
                                      if (value.isNotEmpty) {
                                        controller.addTask(shift.id, value);
                                      }
                                    },
                                    style: TextStyle(
                                      color: colorScheme.onSurface,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Add a new task...',
                                      hintStyle: TextStyle(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                      border: InputBorder.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.add,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          // Notes Section
                          Text(
                            'SHIFT NOTES',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: colorScheme.onSurfaceVariant,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 12),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: colorScheme.tertiaryContainer.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: colorScheme.tertiary.withValues(alpha: 0.3),
                              ),
                            ),
                            child: _NotesTextField(
                              shift: shift,
                              controller: controller,
                              colorScheme: colorScheme,
                              readOnly: !controller.hasPermission(Permission.manageTasks),
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Action Buttons
                          Row(
                            children: [
                              if (controller.hasPermission(Permission.requestSwaps))
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    controller.openSwapModal(shift.id);
                                  },
                                  icon: const Icon(Icons.swap_horiz, size: 18),
                                  label: const Text('Swap / Cover'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colorScheme.primary,
                                    foregroundColor: colorScheme.onPrimary,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    elevation: 8,
                                    shadowColor: colorScheme.primary.withValues(alpha: 0.3),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: controller.closeShiftDetails,
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    side: BorderSide(
                                      color: colorScheme.outline,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                  ),
                                  child: Text(
                                    'Close',
                                    style: TextStyle(
                                      color: colorScheme.onSurface,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
}

/// Stateful widget to hold the TextEditingController for notes
/// This prevents controller recreation on every build which would cause
/// the text field to lose focus and cursor position on every keystroke
class _NotesTextField extends StatefulWidget {

  const _NotesTextField({
    required this.shift,
    required this.controller,
    required this.colorScheme,
    this.readOnly = false,
  });
  final Shift shift;
  final AppController controller;
  final ColorScheme colorScheme;
  final bool readOnly;

  @override
  State<_NotesTextField> createState() => _NotesTextFieldState();
}

class _NotesTextFieldState extends State<_NotesTextField> {
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    // Create controller once with initial text
    _textController = TextEditingController(text: widget.shift.notes);
  }

  @override
  void didUpdateWidget(_NotesTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only update text if shift changed to a different shift (not on every keystroke)
    // This preserves cursor position and focus during typing
    if (oldWidget.shift.id != widget.shift.id) {
      _textController.text = widget.shift.notes ?? '';
    }
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is disposed
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
      maxLines: 4,
      controller: _textController,
      readOnly: widget.readOnly,
      onChanged: widget.readOnly ? null : (value) => widget.controller.updateNotes(widget.shift.id, value),
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: widget.colorScheme.onTertiaryContainer,
      ),
      decoration: InputDecoration(
        hintText: 'Tap to add notes...',
        hintStyle: TextStyle(
          color: widget.colorScheme.onTertiaryContainer.withValues(alpha: 0.5),
        ),
        contentPadding: const EdgeInsets.all(20),
        border: InputBorder.none,
      ),
    );
}

class _TaskItem extends StatelessWidget {

  const _TaskItem({
    required this.task,
    required this.shiftId,
    required this.controller,
    this.canEdit = true,
  });
  final ShiftTask task;
  final String shiftId;
  final AppController controller;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return GestureDetector(
      onTap: canEdit ? () => controller.toggleTaskCompletion(shiftId, task.id) : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              task.completed 
                ? Icons.check_box 
                : Icons.check_box_outline_blank,
              color: task.completed 
                ? colorScheme.primary
                : colorScheme.outline,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                task.desc,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: task.completed 
                    ? colorScheme.onSurfaceVariant
                    : colorScheme.onSurface,
                  decoration: task.completed ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            if (canEdit)
              GestureDetector(
                onTap: () => controller.removeTask(shiftId, task.id),
                child: Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
