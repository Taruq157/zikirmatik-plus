import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../l10n/app_localizations.dart';
import '../models/dhikr.dart';
import '../theme/app_theme.dart';
import '../services/sound_service.dart';
import '../widgets/counter_widget.dart';
import '../widgets/dhikr_bar.dart';
import '../widgets/add_dhikr_dialog.dart';
import '../widgets/settings_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isEditing = false;
  late TextEditingController _nameEditController;

  @override
  void initState() {
    super.initState();
    _nameEditController = TextEditingController();
  }

  @override
  void dispose() {
    _nameEditController.dispose();
    super.dispose();
  }

  void _startEditing(String currentName) {
    SoundService().playUiClick();
    setState(() {
      _nameEditController.text = currentName;
      _isEditing = true;
    });
  }

  void _saveEditing(AppState appState) {
    SoundService().playUiClick();
    if (_nameEditController.text.trim().isNotEmpty) {
      appState.updateActiveDhikrName(_nameEditController.text.trim());
    }
    setState(() {
      _isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);
    final locale = appState.locale;
    final activeDhikr = appState.activeDhikr;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar ──
            _buildTopBar(context, appState, theme, locale, isDark),

            // ── Active Dhikr Info & Pencil Icon ──
            _buildInfoSection(context, appState, theme, locale, activeDhikr, isDark),

            // ── Center Content: Tam Dikey ve Yatay Ortalanmış Zikirmatik Alanı ──
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Hedefe Ulaşılınca Zikirmatiğin Üstünde Çıkan Başarıldı Rozeti
                        if (activeDhikr != null && activeDhikr.isCompleted && !_isEditing) ...[
                          _buildGoalCompletedBadge(activeDhikr, locale, isDark),
                          const SizedBox(height: 12),
                        ],

                        // SADECE Düzenleme Modunda Çıkan Stil Seçici (< Stil X >)
                        if (_isEditing && activeDhikr != null) ...[
                          _buildStyleSelector(context, appState, activeDhikr, isDark),
                          const SizedBox(height: 16),
                        ],

                        // Ortadaki Zikirmatik Cihazı (Tam Ortalanmış)
                        const CounterWidget(),

                        // SADECE Düzenleme Modunda Çıkan Renk Seçenekleri
                        if (_isEditing && activeDhikr != null) ...[
                          const SizedBox(height: 20),
                          _buildQuickColorPicker(appState, activeDhikr, isDark),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── Bottom Bar ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  const DhikrBar(),
                  // FAB (+)
                  FloatingActionButton(
                    onPressed: () {
                      SoundService().playUiClick();
                      _showAddDhikrDialog(context, appState, locale);
                    },
                    child: const Icon(Icons.add_rounded, size: 28),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Zikirmatiğin Tam Üstündeki "Başarıldı" Rozeti ──
  Widget _buildGoalCompletedBadge(Dhikr dhikr, String locale, bool isDark) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF00BFA6).withValues(alpha: isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF00BFA6).withValues(alpha: 0.6),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00BFA6).withValues(alpha: isDark ? 0.3 : 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.stars_rounded,
            color: Color(0xFF00BFA6),
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            AppLocalizations.translate('goalReached', locale),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF00BFA6),
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, AppState appState,
      ThemeData theme, String locale, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A24) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.06),
          ),
        ),
      ),
      child: Row(
        children: [
          // App title
          Text(
            AppLocalizations.translate('appTitle', locale),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.primary,
              letterSpacing: -0.5,
            ),
          ),
          const Spacer(),
          // Settings button
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                SoundService().playUiClick();
                _showSettings(context);
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.black.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.settings_rounded,
                  size: 20,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, AppState appState,
      ThemeData theme, String locale, Dhikr? activeDhikr, bool isDark) {
    if (activeDhikr == null) return const SizedBox(height: 16);

    final Color dhikrColor = Color(activeDhikr.colorValue);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Active dhikr name box + Pencil / Check icon at the right
          Expanded(
            child: Row(
              children: [
                // Title Box (Text or TextField)
                Flexible(
                  child: _isEditing
                      ? TextField(
                          controller: _nameEditController,
                          autofocus: true,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: dhikrColor,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: dhikrColor, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: dhikrColor, width: 2),
                            ),
                          ),
                          onSubmitted: (_) => _saveEditing(appState),
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: dhikrColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: dhikrColor.withValues(alpha: 0.25),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            activeDhikr.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: dhikrColor,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 8),
                // Kalem / Onay Tiki Butonu (Başlık kutusunun sağında)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      if (_isEditing) {
                        _saveEditing(appState);
                      } else {
                        _startEditing(activeDhikr.name);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: _isEditing
                            ? dhikrColor.withValues(alpha: 0.2)
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.06)
                                : Colors.black.withValues(alpha: 0.05)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _isEditing
                            ? Icons.check_rounded
                            : Icons.edit_rounded,
                        size: 18,
                        color: dhikrColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Target & Remaining
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildStatRow(
                theme,
                AppLocalizations.translate('target', locale),
                activeDhikr.target > 0
                    ? '${activeDhikr.target}'
                    : AppLocalizations.translate('noTarget', locale),
                dhikrColor,
              ),
              const SizedBox(height: 3),
              _buildStatRow(
                theme,
                AppLocalizations.translate('remaining', locale),
                activeDhikr.target > 0 ? '${activeDhikr.remaining}' : '-',
                dhikrColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Stil Seçici Oklar (< Stil X >) ──
  Widget _buildStyleSelector(
      BuildContext context, AppState appState, Dhikr activeDhikr, bool isDark) {
    final styleNames = [
      'Sade Yuvarlak',
      'Modern Parmak',
      'Klasik Tally',
      'Sevimli Kalp'
    ];
    final currentStyle = activeDhikr.style.clamp(1, 4);
    final Color dhikrColor = Color(activeDhikr.colorValue);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: dhikrColor.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Sol Ok
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded),
            iconSize: 22,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: () {
              SoundService().playUiClick();
              int prevStyle = currentStyle - 1;
              if (prevStyle < 1) prevStyle = 4;
              appState.updateActiveDhikrStyle(prevStyle);
            },
          ),
          // Stil Adı
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'Stil $currentStyle: ${styleNames[currentStyle - 1]}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: dhikrColor,
              ),
            ),
          ),
          // Sağ Ok
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded),
            iconSize: 22,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: () {
              SoundService().playUiClick();
              int nextStyle = currentStyle + 1;
              if (nextStyle > 4) nextStyle = 1;
              appState.updateActiveDhikrStyle(nextStyle);
            },
          ),
        ],
      ),
    );
  }

  // ── Zikirmatiğin Hemen Altındaki Hızlı Renk Seçici ──
  Widget _buildQuickColorPicker(AppState appState, Dhikr activeDhikr, bool isDark) {
    final activeColorVal = activeDhikr.colorValue;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: AppTheme.dhikrColors.map((color) {
          final isSelected = color.toARGB32() == activeColorVal;
          return GestureDetector(
            onTap: () {
              SoundService().playUiClick();
              appState.updateActiveDhikrColor(color.toARGB32());
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 5),
              width: isSelected ? 34 : 26,
              height: isSelected ? 34 : 26,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: isSelected
                    ? Border.all(
                        color: isDark ? Colors.white : Colors.black87,
                        width: 2.5,
                      )
                    : null,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.5),
                          blurRadius: 8,
                          spreadRadius: 1,
                        )
                      ]
                    : null,
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : null,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStatRow(
      ThemeData theme, String label, String value, Color accent) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: accent,
          ),
        ),
      ],
    );
  }

  void _showSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const SettingsDialog(),
    );
  }

  void _showAddDhikrDialog(
      BuildContext context, AppState appState, String locale) async {
    final result = await showDialog<Dhikr>(
      context: context,
      builder: (_) => AddDhikrDialog(locale: locale),
    );
    if (result != null) {
      appState.addDhikr(result);
    }
  }
}
