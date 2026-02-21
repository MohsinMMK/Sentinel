import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import '../controllers/app_controller.dart';
import '../models/models.dart';
import '../widgets/glass_card.dart';

/// Safety Center screen using Material 3.
/// 
/// Features safety protocols and camera feeds.
class SafetyScreen extends StatelessWidget {
  final AppController controller;

  const SafetyScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Safety Center',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            // Segmented Control
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GlassCard(
                padding: const EdgeInsets.all(6),
                child: Row(
                  children: [
                    Expanded(
                      child: _SegmentButton(
                        label: 'Protocols',
                        isActive: controller.safetyTab == SafetyTab.protocols,
                        onTap: () => controller.setSafetyTab(SafetyTab.protocols),
                      ),
                    ),
                    Expanded(
                      child: _SegmentButton(
                        label: 'Camera Feeds',
                        isActive: controller.safetyTab == SafetyTab.cameras,
                        onTap: () => controller.setSafetyTab(SafetyTab.cameras),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Gap(16),
            // Content
            Expanded(
              child: switch (controller.safetyTab) {
                SafetyTab.protocols => _buildProtocolsView(context, colorScheme, theme),
                SafetyTab.cameras => _buildCamerasView(context, colorScheme, theme),
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildProtocolsView(BuildContext context, ColorScheme colorScheme, ThemeData theme) {
    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: controller.updateSearchQuery,
              style: TextStyle(color: colorScheme.onSurface),
              decoration: InputDecoration(
                hintText: 'Search procedures...',
                hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                prefixIcon: Icon(
                  Icons.search,
                  color: colorScheme.onSurfaceVariant,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ),
        const Gap(16),
        // Category Chips
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: controller.protocolCategories.length,
            itemBuilder: (context, index) {
              final category = controller.protocolCategories[index];
              final isSelected = controller.selectedCategory == category;
              final isFavorites = category == 'Favorites';
              
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  selected: isSelected,
                  showCheckmark: false,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  selectedColor: colorScheme.primary,
                  side: BorderSide(
                    color: isSelected 
                      ? colorScheme.primary 
                      : colorScheme.outline.withOpacity(0.2),
                  ),
                  avatar: isFavorites ? Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: isSelected 
                      ? colorScheme.onPrimary 
                      : Colors.amber,
                  ) : null,
                  label: Text(
                    category,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isSelected 
                        ? colorScheme.onPrimary 
                        : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  onSelected: (_) => controller.selectCategory(category),
                ),
              );
            },
          ),
        ),
        const Gap(8),
        // Protocols List
        Expanded(
          child: controller.filteredProtocols.isEmpty
              ? Center(
                  child: GlassCard(
                    padding: const EdgeInsets.all(32),
                    margin: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.search,
                            size: 28,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Gap(16),
                        Text(
                          'No protocols found',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const Gap(4),
                        Text(
                          'Try a different search or category.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: controller.filteredProtocols.length,
                  itemBuilder: (context, index) {
                    final protocol = controller.filteredProtocols[index];
                    
                    return GlassCard(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(20),
                      child: Stack(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  protocol.category.toUpperCase(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: colorScheme.onPrimaryContainer,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                              const Gap(12),
                              Text(
                                protocol.title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              const Gap(8),
                              Text(
                                protocol.description,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: IconButton(
                              onPressed: () => controller.toggleProtocolFavorite(protocol.id),
                              icon: Icon(
                                protocol.isFavorite 
                                  ? Icons.star_rounded 
                                  : Icons.star_outline_rounded,
                                color: protocol.isFavorite
                                  ? Colors.amber
                                  : colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCamerasView(BuildContext context, ColorScheme colorScheme, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Camera Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 16 / 9,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: controller.cameraFeeds.length,
            itemBuilder: (context, index) {
              final camera = controller.cameraFeeds[index];
              final isLive = camera.status == CameraStatus.live;
              final isRecording = camera.status == CameraStatus.recording;
              final indicatorColor = switch (camera.status) {
                CameraStatus.live => colorScheme.error,
                CameraStatus.recording => const Color(0xFFF59E0B),
                CameraStatus.offline => colorScheme.outline,
              };
              
              return ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    border: Border.all(
                      color: colorScheme.outline.withOpacity(0.1),
                    ),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (isLive || isRecording)
                        Image.network(
                          camera.imgUrl,
                          fit: BoxFit.cover,
                          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                            if (wasSynchronouslyLoaded || frame != null) {
                              return child;
                            }
                            return _ImageLoadingPlaceholder(colorScheme: colorScheme);
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return _ImageLoadingPlaceholder(
                              colorScheme: colorScheme,
                              progress: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                : null,
                            );
                          },
                          errorBuilder: (_, __, ___) => _NoSignalPlaceholder(colorScheme: colorScheme),
                        )
                      else
                        const _NoSignalPlaceholder(),
                      // Camera Label
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: colorScheme.scrim.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: colorScheme.outline.withOpacity(0.1),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: indicatorColor,
                                  shape: BoxShape.circle,
                                  boxShadow: isLive ? [
                                    BoxShadow(
                                      color: indicatorColor.withOpacity(0.6),
                                      blurRadius: 6,
                                    ),
                                  ] : null,
                                ),
                              ),
                              const Gap(4),
                              Text(
                                camera.name,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: colorScheme.surface,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const Gap(20),
          // Server Status
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.dns_outlined,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const Gap(16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Server Status',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const Gap(2),
                      Text(
                        'Connected • 12ms ping',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Gap(100),
        ],
      ),
    );
  }
}

class _NoSignalPlaceholder extends StatelessWidget {
  final ColorScheme? colorScheme;

  const _NoSignalPlaceholder({this.colorScheme});

  @override
  Widget build(BuildContext context) {
    final cs = colorScheme ?? Theme.of(context).colorScheme;
    
    return Container(
      color: cs.surfaceContainerHighest,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.videocam_off_outlined,
              size: 32,
              color: cs.outline,
            ),
            const Gap(8),
            Text(
              'NO SIGNAL',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: cs.outline,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageLoadingPlaceholder extends StatelessWidget {
  final ColorScheme colorScheme;
  final double? progress;

  const _ImageLoadingPlaceholder({
    required this.colorScheme,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: colorScheme.surfaceContainerHighest,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                value: progress,
                color: colorScheme.primary,
                backgroundColor: colorScheme.surfaceContainerHighest,
              ),
            ),
            if (progress != null) ...[
              const Gap(8),
              Text(
                '${(progress! * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive
            ? colorScheme.surface
            : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isActive ? [
            BoxShadow(
              color: colorScheme.shadow.withOpacity(theme.brightness == Brightness.dark ? 0.3 : 0.1),
              blurRadius: 4,
            ),
          ] : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: isActive
              ? colorScheme.onSurface
              : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
