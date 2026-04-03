import 'package:flutter/material.dart';
import 'package:music/core/constants/design_constants.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 40),
              _buildProfileHeader(context),
              const SizedBox(height: 32),
              _buildStats(context),
              const SizedBox(height: 40),
              _buildLibrarySection(context),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: theme.colorScheme.primary, width: 2),
          ),
          child: const CircleAvatar(
            radius: 50,
            backgroundImage: NetworkImage('https://api.dicebear.com/7.x/avataaars/png?seed=MusicLover'),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Thu Phạm',
          style: DesignConstants.titleStyle.copyWith(color: theme.colorScheme.onSurface),
        ),
        Text(
          'Thành viên Premium',
          style: DesignConstants.subtitleStyle.copyWith(color: theme.colorScheme.secondary),
        ),
      ],
    );
  }

  Widget _buildStats(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatItem(context, '128', 'Bài hát'),
        _buildStatItem(context, '12', 'Playlists'),
        _buildStatItem(context, '2.4k', 'Followers'),
      ],
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: DesignConstants.titleStyle.copyWith(fontSize: 20, color: theme.colorScheme.onSurface),
        ),
        Text(
          label,
          style: DesignConstants.subtitleStyle.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6)),
        ),
      ],
    );
  }

  Widget _buildLibrarySection(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thư viện của tôi',
          style: DesignConstants.titleStyle.copyWith(fontSize: 18, color: theme.colorScheme.onSurface),
        ),
        const SizedBox(height: 16),
        _buildMenuItem(context, LucideIcons.heart, 'Nhạc đã thích', '84 bài hát'),
        _buildMenuItem(context, LucideIcons.listMusic, 'Danh sách phát', '12 danh sách'),
        _buildMenuItem(context, LucideIcons.downloadCloud, 'Đã tải xuống', '24 bài hát'),
        _buildMenuItem(context, LucideIcons.mic2, 'Nghệ sĩ yêu thích', '15 nghệ sĩ'),
      ],
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String title, String subtitle) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(title, style: DesignConstants.bodyStyle.copyWith(color: theme.colorScheme.onSurface)),
        subtitle: Text(subtitle, style: DesignConstants.subtitleStyle.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6))),
        trailing: Icon(LucideIcons.chevronRight, color: theme.colorScheme.onSurface.withOpacity(0.2)),
        onTap: () {},
      ),
    );
  }
}
