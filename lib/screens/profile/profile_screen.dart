import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/notification_service.dart';
import '../../services/storage_service.dart';
import '../../widgets/shimmer_box.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  final _storageService = StorageService();
  final _imagePicker = ImagePicker();

  UserModel? _user;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSaving = false;
  bool _isUploadingPhoto = false;
  bool _notificationsEnabled = false;
  TimeOfDay? _notificationTime;
  String _appVersion = '';
  String? _nameError;

  late TextEditingController _nameController;
  late TextEditingController _goalController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _goalController = TextEditingController();
    _loadProfile();
    _loadAppVersion();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final currentUser = _authService.getCurrentUser();
    if (currentUser == null) {
      setState(() => _isLoading = false);
      return;
    }
    final user = await _firestoreService.getUserProfile(currentUser.uid);
    if (!mounted) return;
    setState(() {
      _user = user;
      _nameController.text = user?.name ?? '';
      _goalController.text = user?.goal ?? '';
      _notificationsEnabled = user?.notificationsEnabled ?? false;
      if (user?.notificationHour != null && user?.notificationMinute != null) {
        _notificationTime = TimeOfDay(
          hour: user!.notificationHour!,
          minute: user.notificationMinute!,
        );
      }
      _isLoading = false;
    });
  }

  Future<void> _loadAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() => _appVersion = 'v${info.version}+${info.buildNumber}');
  }

  Future<void> _pickAndUploadPhoto() async {
    final uid = _authService.getCurrentUser()?.uid;
    if (uid == null) return;

    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 512,
      maxHeight: 512,
    );
    if (picked == null || !mounted) return;

    setState(() => _isUploadingPhoto = true);
    try {
      final url =
          await _storageService.uploadProfilePhoto(uid, File(picked.path));
      await _firestoreService
          .updateUserProfile(uid, {'profilePhotoUrl': url});
      if (mounted) setState(() => _user = _user?.copyWith(profilePhotoUrl: url));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload photo: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  Future<void> _saveProfile() async {
    final uid = _authService.getCurrentUser()?.uid;
    if (uid == null) return;

    final name = _nameController.text.trim();
    final goal = _goalController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Name cannot be empty');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name cannot be empty.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _nameError = null);

    HapticFeedback.lightImpact();
    setState(() => _isSaving = true);
    try {
      await _firestoreService
          .updateUserProfile(uid, {'name': name, 'goal': goal});
      if (mounted) {
        setState(() {
          _user = _user?.copyWith(name: name, goal: goal);
          _isEditing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save profile: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _toggleNotifications(bool value) async {
    final uid = _authService.getCurrentUser()?.uid;
    if (uid == null) return;

    if (value) {
      // Ask the user what time they want their reminder.
      final picked = await showTimePicker(
        context: context,
        initialTime: _notificationTime ?? const TimeOfDay(hour: 8, minute: 0),
        helpText: 'Choose reminder time',
      );
      if (!mounted) return;
      if (picked == null) return; // user cancelled — keep toggle off

      setState(() {
        _notificationsEnabled = true;
        _notificationTime = picked;
      });

      try {
        await NotificationService.instance.scheduleWorkoutReminder(picked);
        await _firestoreService.updateUserProfile(uid, {
          'notificationsEnabled': true,
          'notificationHour': picked.hour,
          'notificationMinute': picked.minute,
        });
      } catch (e) {
        if (mounted) {
          setState(() => _notificationsEnabled = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to schedule reminder: $e')),
          );
        }
      }
    } else {
      setState(() => _notificationsEnabled = false);
      try {
        await NotificationService.instance.cancelWorkoutReminder();
        await _firestoreService
            .updateUserProfile(uid, {'notificationsEnabled': false});
      } catch (e) {
        if (mounted) {
          setState(() => _notificationsEnabled = true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update notifications: $e')),
          );
        }
      }
    }
  }

  Future<void> _signOut() async {
    HapticFeedback.lightImpact();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(ctx, true);
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Signed out successfully.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    await _authService.signOut();
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          children: [
            const Center(child: ShimmerBox(height: 104, width: 104, borderRadius: 52)),
            const SizedBox(height: 24),
            const ShimmerBox(height: 120, borderRadius: 12),
            const SizedBox(height: 24),
            const ShimmerBox(height: 80, borderRadius: 12),
            const SizedBox(height: 24),
            const ShimmerBox(height: 60, borderRadius: 12),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit profile',
              onPressed: () {
                HapticFeedback.lightImpact();
                setState(() => _isEditing = true);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        children: [
          _buildPhotoSection(),
          const SizedBox(height: 24),
          _buildProfileSection(),
          const SizedBox(height: 24),
          _buildNotificationsSection(),
          const SizedBox(height: 24),
          _buildAccountSection(),
          const SizedBox(height: 40),
          Center(
            child: Text(
              _appVersion,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildPhotoSection() {
    final colorScheme = Theme.of(context).colorScheme;
    final photoUrl = _user?.profilePhotoUrl;

    return Center(
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          CircleAvatar(
            radius: 52,
            backgroundColor: colorScheme.primaryContainer,
            backgroundImage:
                photoUrl != null ? NetworkImage(photoUrl) : null,
            child: photoUrl == null
                ? Icon(Icons.person,
                    size: 52, color: colorScheme.onPrimaryContainer)
                : null,
          ),
          if (_isUploadingPhoto)
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                ),
                child:
                    const Center(child: CircularProgressIndicator(color: Colors.white)),
              ),
            )
          else
            GestureDetector(
              onTap: _pickAndUploadPhoto,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: colorScheme.surface, width: 2),
                ),
                child:
                    Icon(Icons.camera_alt, size: 16, color: colorScheme.onPrimary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProfileSection() {
    if (_isEditing) {
      return _SectionCard(
        title: 'Edit Profile',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Name',
                prefixIcon: const Icon(Icons.person_outline),
                errorText: _nameError,
              ),
              textCapitalization: TextCapitalization.words,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _goalController,
              decoration: const InputDecoration(
                labelText: 'Fitness Goal',
                prefixIcon: Icon(Icons.flag_outlined),
                hintText: 'e.g. Lose weight, Build muscle…',
              ),
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSaving
                        ? null
                        : () {
                            _nameController.text = _user?.name ?? '';
                            _goalController.text = _user?.goal ?? '';
                            setState(() => _isEditing = false);
                          },
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _isSaving ? null : _saveProfile,
                    child: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return _SectionCard(
      title: 'About',
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.person_outline,
            label: 'Name',
            value: _user?.name ?? '—',
          ),
          const Divider(height: 1),
          _InfoRow(
            icon: Icons.email_outlined,
            label: 'Email',
            value: _user?.email ?? '—',
          ),
          const Divider(height: 1),
          _InfoRow(
            icon: Icons.flag_outlined,
            label: 'Goal',
            value: (_user?.goal.isNotEmpty == true) ? _user!.goal : 'Not set',
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsSection() {
    final timeLabel = _notificationTime != null
        ? _notificationTime!.format(context)
        : 'Not set';

    return _SectionCard(
      title: 'Notifications',
      child: Column(
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Workout Reminders'),
            subtitle: Text(
              _notificationsEnabled
                  ? 'Daily reminder at $timeLabel'
                  : 'Daily reminder to log your workout',
            ),
            value: _notificationsEnabled,
            onChanged: _toggleNotifications,
          ),
          if (_notificationsEnabled && _notificationTime != null) ...[
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.access_time_outlined),
              title: const Text('Reminder Time'),
              trailing: Text(
                timeLabel,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
              onTap: () => _toggleNotifications(true),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAccountSection() {
    final colorScheme = Theme.of(context).colorScheme;
    return _SectionCard(
      title: 'Account',
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.logout, color: colorScheme.error),
        title: Text('Sign Out', style: TextStyle(color: colorScheme.error)),
        onTap: _signOut,
      ),
    );
  }
}

// ── Shared helper widgets ─────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: child,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
