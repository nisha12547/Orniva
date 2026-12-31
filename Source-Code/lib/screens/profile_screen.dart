import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../constants/app_spacing.dart';
import '../models/user_preferences.dart';
import '../providers/orniva_provider.dart';
import '../utils/formatters.dart';
import '../widgets/orniva_info_card.dart';
import '../widgets/orniva_logo.dart';
import '../widgets/orniva_page_container.dart';
import '../widgets/orniva_section_header.dart';
import 'learning_activities_screen.dart';
import 'learning_progress_screen.dart';

/// Profile and Settings screen with editable details, instant device profile
/// image picker, theme, font preferences, notifications, privacy, and resets.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.imagePickerOverride,
  });

  /// Optional test hook returning a picked local file path instantly.
  final Future<String?> Function(ImageSource source)? imagePickerOverride;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> _pickProfileImage(OrnivaProvider provider, ImageSource source) async {
    try {
      final path = widget.imagePickerOverride != null
          ? await widget.imagePickerOverride!(source)
          : (await _imagePicker.pickImage(
              source: source,
              maxWidth: 600,
              maxHeight: 600,
              imageQuality: 85,
            ))
              ?.path;

      if (path == null || path.isEmpty) return;

      await provider.updateUserPreferences(
        provider.userPreferences.copyWith(profileImagePath: path),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Profile photo updated')),
        );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Could not select image: $error')),
        );
    }
  }

  void _showImageSourceSheet(OrnivaProvider provider) {
    final hasImage = (provider.userPreferences.profileImagePath ?? '').isNotEmpty;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickProfileImage(provider, ImageSource.gallery);
                },
              ),
              if (!kIsWeb)
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text('Take a Photo'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _pickProfileImage(provider, ImageSource.camera);
                  },
                ),
              if (hasImage)
                ListTile(
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: Theme.of(sheetContext).colorScheme.error,
                  ),
                  title: Text(
                    'Remove Profile Photo',
                    style: TextStyle(color: Theme.of(sheetContext).colorScheme.error),
                  ),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await provider.updateUserPreferences(
                      provider.userPreferences.copyWith(clearProfileImage: true),
                    );
                  },
                ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showEditProfileDialog(OrnivaProvider provider) async {
    final saved = await showDialog<UserPreferences>(
      context: context,
      builder: (_) => _EditProfileDialog(
        initial: provider.userPreferences,
        regions: provider.regionalCollections.map((r) => r.region).toList(),
      ),
    );

    if (saved != null) {
      await provider.updateUserPreferences(saved);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Profile details saved')));
    }
  }

  void _showPrivacyDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Privacy Information'),
        content: const SingleChildScrollView(
          child: Text(
            'ORNIVA is 100% offline-first and respects your privacy.\n\n'
            '• Zero cloud servers, accounts, or analytics trackers.\n'
            '• Your jewellery designs, bookmarks, and quiz scores are stored strictly in a local SQLite database on your device.\n'
            '• Your profile details, photo path, theme, font, and notification toggles are stored locally via SharedPreferences.\n'
            '• Your profile image is only read from your device and never uploaded anywhere.',
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmResetPreferences(OrnivaProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset preferences?'),
        content: const Text(
          'Restore default profile name, theme, font size, font style, and notification toggles? Your saved jewellery and designs will be kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await provider.resetUserPreferences();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Preferences reset to defaults')));
    }
  }

  Future<void> _confirmResetAllData(OrnivaProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset all app data?'),
        content: const Text(
          'This will clear all saved designs, bookmarks, quiz scores, viewing history, and preferences stored on this device. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear all data'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await provider.resetAllProgressAndData();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('All local data has been reset')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = OrnivaScope.of(context);
    final prefs = provider.userPreferences;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bestScoreTotal = provider.quizScores.values.fold<int>(0, (sum, s) => sum + s);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: OrnivaPageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Editable User Profile Card with Instant Avatar Update
              OrnivaInfoCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => _showImageSourceSheet(provider),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          _ProfileAvatar(
                            imagePath: prefs.profileImagePath,
                            isDark: isDark,
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Tooltip(
                              message: 'Change profile photo',
                              child: Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: colors.primary,
                                  border: Border.all(
                                    color: colors.surfaceContainerLow,
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  Icons.camera_alt_rounded,
                                  size: 13,
                                  color: colors.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(prefs.displayName, style: textTheme.titleLarge),
                          const SizedBox(height: 2),
                          Text(prefs.bio, style: textTheme.bodySmall),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.location_on_outlined, size: 13, color: colors.secondary),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  prefs.preferredRegion,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.labelSmall?.copyWith(color: colors.secondary),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Edit profile details',
                      onPressed: () => _showEditProfileDialog(provider),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // 2. Learning Progress Summary
              OrnivaSectionHeader(
                title: 'Learning Progress',
                actionLabel: 'View dashboard',
                onAction: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LearningProgressScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              OrnivaInfoCard(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LearningProgressScreen(),
                    ),
                  );
                },
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            provider.learningStats.rankTitle,
                            style: textTheme.titleSmall?.copyWith(color: colors.secondary),
                          ),
                        ),
                        Text(
                          '${provider.learningStats.overallPercent}% complete',
                          style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: provider.learningStats.overallProgress,
                        minHeight: 7,
                        color: colors.secondary,
                        backgroundColor: colors.outlineVariant,
                      ),
                    ),
                    const Divider(height: AppSpacing.xxl),
                    _ProfileStatRow(
                      icon: Icons.verified_outlined,
                      label: 'Crafts completed',
                      value: '${provider.completedModules.length} / ${provider.crafts.length}',
                    ),
                    const Divider(height: AppSpacing.xxl),
                    _ProfileStatRow(
                      icon: Icons.auto_awesome_outlined,
                      label: 'Saved designs',
                      value: AppFormatters.pluralize(provider.designs.length, 'Design'),
                    ),
                    const Divider(height: AppSpacing.xxl),
                    _ProfileStatRow(
                      icon: Icons.bookmark_outline,
                      label: 'Saved jewellery',
                      value: '${provider.learningStats.savedJewelleryCount}',
                    ),
                    const Divider(height: AppSpacing.xxl),
                    _ProfileStatRow(
                      icon: Icons.workspace_premium_outlined,
                      label: 'Best quiz points',
                      value: '$bestScoreTotal',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              OrnivaInfoCard(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LearningActivitiesScreen(),
                    ),
                  );
                },
                child: Row(
                  children: [
                    Icon(Icons.quiz_outlined, color: colors.secondary),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Learning Activities', style: textTheme.titleMedium),
                          Text(
                            'Multiple-choice, Identify the Jewellery & Regional quizzes',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // 3. Appearance & Font Preferences
              const OrnivaSectionHeader(title: 'Appearance & Fonts'),
              const SizedBox(height: AppSpacing.md),
              OrnivaInfoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Theme mode', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_outlined, size: 16),
                            label: FittedBox(fit: BoxFit.scaleDown, child: Text('Light')),
                          ),
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_outlined, size: 16),
                            label: FittedBox(fit: BoxFit.scaleDown, child: Text('Auto')),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_outlined, size: 16),
                            label: FittedBox(fit: BoxFit.scaleDown, child: Text('Dark')),
                          ),
                        ],
                        selected: {provider.themeMode},
                        onSelectionChanged: (selection) {
                          provider.setThemeMode(selection.first);
                        },
                      ),
                    ),
                    const Divider(height: AppSpacing.xxl),
                    Row(
                      children: [
                        Text('Text size', style: textTheme.titleMedium),
                        const Spacer(),
                        Text(
                          '${(prefs.fontScale * 100).round()}%',
                          style: textTheme.labelLarge?.copyWith(color: colors.secondary),
                        ),
                      ],
                    ),
                    Slider(
                      value: prefs.fontScale,
                      min: 0.85,
                      max: 1.3,
                      divisions: 9,
                      label: '${(prefs.fontScale * 100).round()}%',
                      onChanged: (value) {
                        provider.updateUserPreferences(
                          prefs.copyWith(fontScale: value),
                        );
                      },
                    ),
                    const Divider(height: AppSpacing.lg),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Classic heritage serif headings'),
                      subtitle: const Text('Disable for clean modern sans-serif headings'),
                      value: prefs.useClassicSerif,
                      onChanged: (value) {
                        provider.updateUserPreferences(
                          prefs.copyWith(useClassicSerif: value),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // 4. Notification Preferences (persisted locally)
              const OrnivaSectionHeader(title: 'Notifications'),
              const SizedBox(height: AppSpacing.md),
              OrnivaInfoCard(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(Icons.lightbulb_outline_rounded, color: colors.secondary),
                      title: const Text('Daily craft highlight'),
                      subtitle: const Text('Local reminder for featured heritage notes'),
                      value: prefs.notifyDailyTip,
                      onChanged: (value) {
                        provider.updateUserPreferences(
                          prefs.copyWith(notifyDailyTip: value),
                        );
                      },
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(Icons.quiz_outlined, color: colors.secondary),
                      title: const Text('Quiz practice reminders'),
                      subtitle: const Text('Track learning milestones offline'),
                      value: prefs.notifyQuizReminder,
                      onChanged: (value) {
                        provider.updateUserPreferences(
                          prefs.copyWith(notifyQuizReminder: value),
                        );
                      },
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(Icons.bookmark_outline_rounded, color: colors.secondary),
                      title: const Text('Collection & design tips'),
                      subtitle: const Text('Helpful prompts when exploring crafts'),
                      value: prefs.notifyCollectionNotes,
                      onChanged: (value) {
                        provider.updateUserPreferences(
                          prefs.copyWith(notifyCollectionNotes: value),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // 5. Privacy & Reset Options
              const OrnivaSectionHeader(title: 'Privacy & Data'),
              const SizedBox(height: AppSpacing.md),
              OrnivaInfoCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.privacy_tip_outlined, color: colors.primary),
                      title: const Text('Privacy Information'),
                      subtitle: const Text('100% offline • No cloud servers or tracking'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: _showPrivacyDialog,
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(Icons.restore_rounded, color: colors.secondary),
                      title: const Text('Reset Preferences'),
                      subtitle: const Text('Restore default profile, theme, font & alerts'),
                      onTap: () => _confirmResetPreferences(provider),
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(Icons.delete_forever_outlined, color: colors.error),
                      title: Text(
                        'Reset All App Data',
                        style: TextStyle(color: colors.error),
                      ),
                      subtitle: const Text('Clear saved designs, favourites & quiz history'),
                      onTap: () => _confirmResetAllData(provider),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              OrnivaInfoCard(
                child: Row(
                  children: [
                    Icon(Icons.offline_pin_outlined, color: colors.secondary),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${AppConstants.appName} v${AppConstants.appVersion}',
                            style: textTheme.titleMedium,
                          ),
                          Text(
                            '100% offline • Stored locally on this device',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({
    required this.initial,
    required this.regions,
  });

  final UserPreferences initial;
  final List<String> regions;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late String _selectedRegion;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial.displayName);
    _bioController = TextEditingController(text: widget.initial.bio);
    _selectedRegion = widget.regions.contains(widget.initial.preferredRegion)
        ? widget.initial.preferredRegion
        : widget.regions.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profile'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Display name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _bioController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Bio / craft interest',
                prefixIcon: Icon(Icons.edit_note_rounded),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _selectedRegion,
              decoration: const InputDecoration(
                labelText: 'Preferred region',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              items: widget.regions
                  .map(
                    (r) => DropdownMenuItem(
                      value: r,
                      child: Text(r, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedRegion = value);
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameController.text.trim();
            final bio = _bioController.text.trim();
            Navigator.of(context).pop(
              widget.initial.copyWith(
                displayName: name.isEmpty ? 'ORNIVA Artisan' : name,
                bio: bio.isEmpty ? 'Offline Heritage Learner & Designer' : bio,
                preferredRegion: _selectedRegion,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.imagePath,
    required this.isDark,
  });

  final String? imagePath;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    if (path != null && path.isNotEmpty && !kIsWeb && File(path).existsSync()) {
      return Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Theme.of(context).colorScheme.secondary,
            width: 2,
          ),
        ),
        child: ClipOval(
          child: Image.file(
            File(path),
            fit: BoxFit.cover,
            width: 64,
            height: 64,
            errorBuilder: (_, _, _) => OrnivaLogo(size: 62, onDark: isDark),
          ),
        ),
      );
    }
    return OrnivaLogo(size: 62, onDark: isDark);
  }
}

class _ProfileStatRow extends StatelessWidget {
  const _ProfileStatRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, color: colors.primary, size: 20),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(label, style: textTheme.bodyLarge)),
        Text(
          value,
          style: textTheme.titleMedium?.copyWith(color: colors.primary),
        ),
      ],
    );
  }
}
