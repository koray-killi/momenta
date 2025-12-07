import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../l10n/app_localizations.dart';
import '../widgets/christmas_decorative_widgets.dart';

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
                return Consumer<SettingsProvider>(
                  builder: (context, provider, child) {
                    final isSelected = provider.themeMode == mode;
                    final isChristmas = provider.themeMode == AppThemeMode.christmas;
                    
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
                        case AppThemeMode.christmas:
                          return l10n.themeChristmas;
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
                        case AppThemeMode.christmas:
                          return l10n.themeChristmasDesc;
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
                        case AppThemeMode.christmas:
                          return Icons.celebration;
                      }
                    }
                    
                    final cardContent = ListTile(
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
                      onTap: () => provider.setThemeMode(mode),
                    );
                    
                    final card = Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      color: isSelected 
                          ? Theme.of(context).colorScheme.primaryContainer
                          : null,
                      child: cardContent,
                    );
                    
                    return isChristmas
                        ? ChristmasCard(child: card)
                        : card;
                  },
                );
              }),
              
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
                return Consumer<SettingsProvider>(
                  builder: (context, provider, child) {
                    final isSelected = provider.language == language;
                    final isChristmas = provider.themeMode == AppThemeMode.christmas;
                    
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
                    
                    final cardContent = ListTile(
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
                      onTap: () => provider.setLanguage(language),
                    );
                    
                    final card = Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      color: isSelected 
                          ? Theme.of(context).colorScheme.primaryContainer
                          : null,
                      child: cardContent,
                    );
                    
                    return isChristmas
                        ? ChristmasCard(child: card)
                        : card;
                  },
                );
              }),
              
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }
}