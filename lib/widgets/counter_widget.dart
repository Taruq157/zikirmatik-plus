import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../l10n/app_localizations.dart';
import '../services/sound_service.dart';
import 'zikirmatik_device.dart';

class CounterWidget extends StatefulWidget {
  const CounterWidget({super.key});

  @override
  State<CounterWidget> createState() => _CounterWidgetState();
}

class _CounterWidgetState extends State<CounterWidget>
    with TickerProviderStateMixin {
  late AnimationController _countBtnAnim;
  late AnimationController _resetBtnAnim;

  @override
  void initState() {
    super.initState();
    _countBtnAnim = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _resetBtnAnim = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _countBtnAnim.dispose();
    _resetBtnAnim.dispose();
    super.dispose();
  }

  void _onCountTap(AppState appState) {
    SoundService().playCountSound();
    _countBtnAnim.forward().then((_) => _countBtnAnim.reverse());
    appState.incrementCounter();
  }

  void _onResetTap(BuildContext context, AppState appState, String locale) {
    SoundService().playResetSound();
    _resetBtnAnim.forward().then((_) => _resetBtnAnim.reverse());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          AppLocalizations.translate('reset', locale),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        content: Text(
          '${AppLocalizations.translate('reset', locale)}?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              SoundService().playUiClick();
              Navigator.pop(ctx);
            },
            child: Text(AppLocalizations.translate('cancel', locale)),
          ),
          ElevatedButton(
            onPressed: () {
              SoundService().playResetSound();
              appState.resetCounter();
              Navigator.pop(ctx);
            },
            child: Text(AppLocalizations.translate('yes', locale)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final dhikr = appState.activeDhikr;
    final locale = appState.locale;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (dhikr == null) {
      return Center(
        child: Text(
          AppLocalizations.translate('addDhikr', locale),
          style: TextStyle(
            color: isDark ? Colors.white54 : Colors.black45,
            fontSize: 18,
          ),
        ),
      );
    }

    final Color bodyColor = Color(dhikr.colorValue);

    return ZikirmatikDevice(
      style: dhikr.style,
      bodyColor: bodyColor,
      count: dhikr.count,
      target: dhikr.target,
      isMini: false,
      isDark: isDark,
      onCountTap: () => _onCountTap(appState),
      onResetTap: () => _onResetTap(context, appState, locale),
      countBtnScale: Tween<double>(begin: 1.0, end: 0.92).animate(
        CurvedAnimation(parent: _countBtnAnim, curve: Curves.easeInOut),
      ),
      resetBtnScale: Tween<double>(begin: 1.0, end: 0.85).animate(
        CurvedAnimation(parent: _resetBtnAnim, curve: Curves.easeInOut),
      ),
    );
  }
}
