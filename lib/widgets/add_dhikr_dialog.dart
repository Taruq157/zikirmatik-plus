import 'package:flutter/material.dart';
import '../models/dhikr.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../services/sound_service.dart';
import 'zikirmatik_device.dart';

class AddDhikrDialog extends StatefulWidget {
  final String locale;
  final Dhikr? existingDhikr;

  const AddDhikrDialog({
    super.key,
    required this.locale,
    this.existingDhikr,
  });

  @override
  State<AddDhikrDialog> createState() => _AddDhikrDialogState();
}

class _AddDhikrDialogState extends State<AddDhikrDialog> {
  late TextEditingController _nameController;
  late TextEditingController _targetController;
  int _selectedColorIndex = 0;
  int _selectedStyle = 2; // 1: Sade, 2: Modern, 3: Klasik, 4: Kalp
  bool _hasTarget = true; // Sınırsız / Hedefli anahtarı

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingDhikr?.name ?? '',
    );

    if (widget.existingDhikr != null) {
      _hasTarget = widget.existingDhikr!.target > 0;
      _targetController = TextEditingController(
        text: _hasTarget ? widget.existingDhikr!.target.toString() : '33',
      );
      final colorVal = widget.existingDhikr!.colorValue;
      _selectedColorIndex = AppTheme.dhikrColors
          .indexWhere((c) => c.toARGB32() == colorVal)
          .clamp(0, AppTheme.dhikrColors.length - 1);
      _selectedStyle = widget.existingDhikr!.style.clamp(1, 4);
    } else {
      _hasTarget = true;
      _targetController = TextEditingController(text: '33');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = widget.locale;
    final isEditing = widget.existingDhikr != null;
    final isDark = theme.brightness == Brightness.dark;
    final selectedColor = AppTheme.dhikrColors[_selectedColorIndex];
    final previewTarget = _hasTarget ? (int.tryParse(_targetController.text) ?? 33) : 0;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(24),
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title & Live Preview
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing
                        ? AppLocalizations.translate('editDhikr', l)
                        : AppLocalizations.translate('addDhikr', l),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                  // Birebir Canlı Mini Önizleme
                  Container(
                    width: 62,
                    height: 72,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.black.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selectedColor.withValues(alpha: 0.35),
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: ZikirmatikDevice(
                      style: _selectedStyle,
                      bodyColor: selectedColor,
                      count: previewTarget > 0 ? previewTarget : 0,
                      target: previewTarget,
                      isMini: true,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ── Stil Seçimi (4 Stil) ──
              Text(
                'Stil',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [1, 2, 3, 4].map((styleNum) {
                  final isSelected = _selectedStyle == styleNum;
                  final styleNames = ['Sade', 'Modern', 'Klasik', 'Kalp'];
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        SoundService().playUiClick();
                        setState(() => _selectedStyle = styleNum);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? selectedColor.withValues(alpha: 0.15)
                              : (isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.black.withValues(alpha: 0.03)),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? selectedColor
                                : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 44,
                              child: ZikirmatikDevice(
                                style: styleNum,
                                bodyColor: isSelected
                                    ? selectedColor
                                    : (isDark ? Colors.white38 : Colors.black38),
                                count: 0,
                                isMini: true,
                                isDark: isDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              styleNames[styleNum - 1],
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? selectedColor
                                    : theme.colorScheme.onSurface
                                        .withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Name field
              Text(
                AppLocalizations.translate('dhikrName', l),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: AppLocalizations.translate('enterName', l),
                  hintStyle: TextStyle(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
                  ),
                ),
                style: TextStyle(color: theme.colorScheme.onSurface),
              ),
              const SizedBox(height: 18),

              // ── Target Mode (Sınırsız / Hedefli Anahtarı) ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.translate('dhikrTarget', l),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      SoundService().playUiClick();
                      setState(() {
                        _hasTarget = !_hasTarget;
                        if (_hasTarget && _targetController.text.trim().isEmpty) {
                          _targetController.text = '33';
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _hasTarget
                            ? selectedColor.withValues(alpha: 0.15)
                            : (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05)),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _hasTarget ? selectedColor.withValues(alpha: 0.4) : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _hasTarget
                                ? AppLocalizations.translate('hasTarget', l)
                                : AppLocalizations.translate('unlimited', l),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _hasTarget
                                  ? selectedColor
                                  : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Switch.adaptive(
                            value: _hasTarget,
                            onChanged: (val) {
                              SoundService().playUiClick();
                              setState(() {
                                _hasTarget = val;
                                if (_hasTarget && _targetController.text.trim().isEmpty) {
                                  _targetController.text = '33';
                                }
                              });
                            },
                            activeTrackColor: selectedColor,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Eğer Hedefli ise Target TextField göster, Sınırsız ise Bilgi Kutusu
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 250),
                crossFadeState: _hasTarget
                    ? CrossFadeState.showFirst
                    : CrossFadeState.showSecond,
                firstChild: TextField(
                  controller: _targetController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.translate('enterTarget', l),
                    hintStyle: TextStyle(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
                    ),
                  ),
                  style: TextStyle(color: theme.colorScheme.onSurface),
                  onChanged: (_) => setState(() {}),
                ),
                secondChild: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.04)
                        : Colors.black.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? Colors.white10 : Colors.black12,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.all_inclusive_rounded,
                        size: 18,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${AppLocalizations.translate('unlimited', l)} (${AppLocalizations.translate('noTarget', l)})',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Color selector
              Text(
                AppLocalizations.translate('color', l),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(AppTheme.dhikrColors.length, (index) {
                  final color = AppTheme.dhikrColors[index];
                  final isSelected = _selectedColorIndex == index;
                  return GestureDetector(
                    onTap: () {
                      SoundService().playUiClick();
                      setState(() => _selectedColorIndex = index);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 36,
                      height: 36,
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
                                  color: color.withValues(alpha: 0.4),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                )
                              ]
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.white, size: 18)
                          : null,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 26),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        SoundService().playUiClick();
                        Navigator.pop(context);
                      },
                      child: Text(AppLocalizations.translate('cancel', l)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _onSave,
                      child: Text(AppLocalizations.translate('save', l)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onSave() {
    SoundService().playUiClick();
    final name = _nameController.text.trim();
    final targetText = _targetController.text.trim();
    if (name.isEmpty) return;

    // Eğer sınırsız seçilmişse hedef 0'dır, hedefli seçilmişse girilen sayıdır
    final target = _hasTarget ? (int.tryParse(targetText) ?? 33) : 0;
    final color = AppTheme.dhikrColors[_selectedColorIndex];

    if (widget.existingDhikr != null) {
      final updated = widget.existingDhikr!.copyWith(
        name: name,
        target: target,
        colorValue: color.toARGB32(),
        style: _selectedStyle,
      );
      Navigator.pop(context, updated);
    } else {
      final newDhikr = Dhikr(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        target: target,
        colorValue: color.toARGB32(),
        style: _selectedStyle,
      );
      Navigator.pop(context, newDhikr);
    }
  }
}
