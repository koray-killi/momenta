import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../l10n/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, _) {
          return ListView(
            children: [
              const SizedBox(height: 16),
              
              // Theme Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  l10n.theme,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              
              ...AppThemeMode.values.map((mode) {
                final isSelected = settingsProvider.themeMode == mode;
                
                String getTitle() {
                  switch (mode) {
                    case AppThemeMode.dark:
                      return l10n.themeDark;
                    case AppThemeMode.amoled:
                      return l10n.themeAmoled;
                    case AppThemeMode.light:
                      return l10n.themeLight;
                    case AppThemeMode.colorful:
                      return l10n.themeColorful;
                  }
                }
                
                String getSubtitle() {
                  switch (mode) {
                    case AppThemeMode.dark:
                      return l10n.themeDarkDesc;
                    case AppThemeMode.amoled:
                      return l10n.themeAmoledDesc;
                    case AppThemeMode.light:
                      return l10n.themeLightDesc;
                    case AppThemeMode.colorful:
                      return l10n.themeColorfulDesc;
                  }
                }
                
                IconData getIcon() {
                  switch (mode) {
                    case AppThemeMode.dark:
                      return Icons.dark_mode;
                    case AppThemeMode.amoled:
                      return Icons.brightness_2;
                    case AppThemeMode.light:
                      return Icons.light_mode;
                    case AppThemeMode.colorful:
                      return Icons.palette;
                  }
                }
                
                return Card(
                  key: ValueKey('theme_$mode'),
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  color: isSelected 
                      ? Theme.of(context).colorScheme.primaryContainer
                      : null,
                  child: ListTile(
                    leading: Icon(
                      getIcon(),
                      color: isSelected 
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    title: Text(
                      getTitle(),
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : null,
                        color: isSelected 
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                    ),
                    subtitle: Text(getSubtitle()),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_circle,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () => settingsProvider.setThemeMode(mode),
                  ),
                );
              }).toList(),
              
              const Divider(height: 32),
              
              // Language Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  l10n.language,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              
              ...AppLanguage.values.map((language) {
                final isSelected = settingsProvider.language == language;
                
                String getFlag() {
                  switch (language) {
                    case AppLanguage.turkish:
                      return '🇹🇷';
                    case AppLanguage.english:
                      return '🇬🇧';
                    case AppLanguage.german:
                      return '🇩🇪';
                  }
                }
                
                String getTitle() {
                  switch (language) {
                    case AppLanguage.turkish:
                      return 'Türkçe';
                    case AppLanguage.english:
                      return 'English';
                    case AppLanguage.german:
                      return 'Deutsch';
                  }
                }
                
                return Card(
                  key: ValueKey('lang_$language'),
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  color: isSelected 
                      ? Theme.of(context).colorScheme.primaryContainer
                      : null,
                  child: ListTile(
                    leading: Text(
                      getFlag(),
                      style: const TextStyle(fontSize: 32),
                    ),
                    title: Text(
                      getTitle(),
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : null,
                        color: isSelected 
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_circle,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () => settingsProvider.setLanguage(language),
                  ),
                );
              }).toList(),
              
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }
}