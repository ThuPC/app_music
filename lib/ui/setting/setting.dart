import 'package:flutter/material.dart';
import 'package:music/core/constants/design_constants.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:music/main.dart';
import 'package:music/ui/now_playing/audio_player_manager.dart';

class SettingTab extends StatelessWidget {
  const SettingTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                'Cài đặt',
                style: DesignConstants.titleStyle.copyWith(color: theme.colorScheme.onSurface),
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(context, 'Tài khoản'),
              _buildSettingItem(context, LucideIcons.user, 'Thông tin cá nhân'),
              _buildSettingItem(context, LucideIcons.shieldCheck, 'Quyền riêng tư & Bảo mật'),
              const SizedBox(height: 24),
              _buildSectionHeader(context, 'Phát nhạc'),
              _buildSettingItem(context, LucideIcons.music, 'Chất lượng âm thanh', trailing: 'Cao'),
              _buildSettingItem(context, LucideIcons.download, 'Tải xuống', trailing: 'Chỉ WiFi'),
              StreamBuilder<int?>(
                stream: AudioPlayerManager().remainingTimeStream,
                builder: (context, snapshot) {
                  String trailing = 'Tắt';
                  if (snapshot.hasData && snapshot.data != null) {
                    int remaining = snapshot.data!;
                    int minutes = remaining ~/ 60;
                    int seconds = remaining % 60;
                    trailing = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
                  }
                  return _buildSettingItem(
                    context,
                    LucideIcons.timer,
                    'Hẹn giờ tắt nhạc',
                    trailing: trailing,
                    onTap: () => _showSleepTimerDialog(context),
                  );
                },
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(context, 'Giao diện'),
              ValueListenableBuilder<ThemeMode>(
                valueListenable: themeNotifier,
                builder: (context, mode, child) {
                  return _buildSettingItem(
                    context,
                    LucideIcons.palette,
                    'Chủ đề',
                    trailing: mode == ThemeMode.dark ? 'Tối' : 'Sáng',
                    onTap: () {
                      themeNotifier.value = mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
                    },
                  );
                },
              ),
              _buildSettingItem(context, LucideIcons.languages, 'Ngôn ngữ', trailing: 'Tiếng Việt'),
              const SizedBox(height: 24),
              _buildSectionHeader(context, 'Thông tin'),
              _buildSettingItem(context, LucideIcons.info, 'Về chúng tôi'),
              _buildSettingItem(context, LucideIcons.helpCircle, 'Trợ giúp & Hỗ trợ'),
              const SizedBox(height: 40),
              Center(
                child: Text(
                  'Phiên bản 1.0.0',
                  style: DesignConstants.subtitleStyle.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5)),
                ),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title.toUpperCase(),
        style: DesignConstants.subtitleStyle.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          fontSize: 12,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildSettingItem(BuildContext context, IconData icon, String title,
      {String? trailing, VoidCallback? onTap}) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.onSurface.withOpacity(0.7), size: 20),
        title: Text(title,
            style: DesignConstants.bodyStyle.copyWith(fontSize: 15, color: theme.colorScheme.onSurface)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailing != null)
              Text(
                trailing,
                style: DesignConstants.subtitleStyle.copyWith(color: theme.colorScheme.secondary),
              ),
            const SizedBox(width: 8),
            Icon(LucideIcons.chevronRight, color: theme.colorScheme.onSurface.withOpacity(0.2), size: 18),
          ],
        ),
        onTap: onTap ??
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Đã chọn: $title'),
                  duration: const Duration(seconds: 1),
                  backgroundColor: theme.colorScheme.surface,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
      ),
    );
  }

  void _showSleepTimerDialog(BuildContext context) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hẹn giờ tắt nhạc'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTimerOption(context, 'Tắt', 0),
              _buildTimerOption(context, '15 phút', 15),
              _buildTimerOption(context, '30 phút', 30),
              _buildTimerOption(context, '60 phút', 60),
              _buildTimerOption(context, '90 phút', 90),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTimerOption(BuildContext context, String label, int minutes) {
    return ListTile(
      title: Text(label),
      onTap: () {
        AudioPlayerManager().setSleepTimer(minutes);
        Navigator.pop(context);
      },
    );
  }
}
