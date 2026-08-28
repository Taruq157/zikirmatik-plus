import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/dhikr.dart';
import '../l10n/app_localizations.dart';
import '../services/sound_service.dart';
import 'zikirmatik_device.dart';

class DhikrBar extends StatelessWidget {
  const DhikrBar({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final dhikrList = appState.dhikrList;
    final activeDhikr = appState.activeDhikr;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final locale = appState.locale;

    return Container(
      height: 106,
      margin: const EdgeInsets.only(right: 72),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: dhikrList.isEmpty
          ? const SizedBox.shrink()
          : ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              itemCount: dhikrList.length,
              itemBuilder: (context, index) {
                final dhikr = dhikrList[index];
                final isActive = activeDhikr?.id == dhikr.id;
                final color = Color(dhikr.colorValue);

                return GestureDetector(
                  onTap: () {
                    SoundService().playUiClick();
                    appState.setActiveDhikr(dhikr.id);
                  },
                  onLongPress: () {
                    SoundService().playUiClick();
                    _showDeleteDialog(context, appState, dhikr, locale);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    width: 70,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                    decoration: BoxDecoration(
                      color: isActive
                          ? color.withValues(alpha: 0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      border: isActive
                          ? Border.all(color: color.withValues(alpha: 0.5), width: 1.5)
                          : Border.all(color: Colors.transparent, width: 1.5),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Mini Zikirmatik Device
                        SizedBox(
                          height: 52,
                          child: ZikirmatikDevice(
                            style: dhikr.style,
                            bodyColor: color,
                            count: dhikr.count,
                            target: dhikr.target,
                            isMini: true,
                            isDark: isDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Dhikr Name
                        Text(
                          dhikr.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                isActive ? FontWeight.w700 : FontWeight.w500,
                            color: isActive
                                ? color
                                : theme.colorScheme.onSurface
                                    .withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showDeleteDialog(
      BuildContext context, AppState appState, Dhikr dhikr, String locale) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          dhikr.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        content: Text(
          AppLocalizations.translate('deleteConfirm', locale),
          style: TextStyle(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              SoundService().playUiClick();
              Navigator.pop(ctx);
            },
            child: Text(AppLocalizations.translate('cancel', locale)),
          ),
          TextButton(
            onPressed: () {
              SoundService().playResetSound();
              appState.deleteDhikr(dhikr.id);
              Navigator.pop(ctx);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(AppLocalizations.translate('delete', locale)),
          ),
        ],
      ),
    );
  }
}
