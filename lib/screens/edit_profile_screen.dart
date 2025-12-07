import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../l10n/app_localizations.dart';
import '../providers/user_profile_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/christmas_decorative_widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  final _bioController = TextEditingController();
  DateTime? _selectedBirthdate;
  String? _selectedImagePath;
  String? _selectedBannerPath;
  bool _bannerDeleted = false;
  
  @override
  void initState() {
    super.initState();
    final provider = Provider.of<UserProfileProvider>(context, listen: false);
    final profile = provider.profile;
    
    if (profile != null) {
      _nicknameController.text = profile.nickname;
      _bioController.text = profile.bio;
      _selectedBirthdate = profile.birthdate;
    }
  }
  
  @override
  void dispose() {
    _nicknameController.dispose();
    _bioController.dispose();
    super.dispose();
  }
  
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    
    if (image != null) {
      setState(() {
        _selectedImagePath = image.path;
      });
    }
  }
  
  Future<void> _pickBanner() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 300,
      imageQuality: 70,
    );
    
    if (image != null) {
      setState(() {
        _selectedBannerPath = image.path;
        _bannerDeleted = false;
      });
    }
  }
  
  Future<void> _selectBirthdate() async {
    final l10n = AppLocalizations.of(context)!;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthdate ?? DateTime.now().subtract(const Duration(days: 365 * 20)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: l10n.selectBirthdate,
    );
    
    if (picked != null) {
      setState(() {
        _selectedBirthdate = picked;
      });
    }
  }
  
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedBirthdate == null) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.selectBirthdate)),
      );
      return;
    }
    
    final provider = Provider.of<UserProfileProvider>(context, listen: false);
    
    // Compress and encode banner if selected
    String? bannerBase64;
    if (_selectedBannerPath != null && _selectedBannerPath!.isNotEmpty) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );
      
      bannerBase64 = await provider.compressAndEncodeBanner(_selectedBannerPath!);
      
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
      }
      
      if (bannerBase64 == null) {
        if (mounted) {
          final l10n = AppLocalizations.of(context)!;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.bannerUploadFailed)),
          );
        }
        return;
      }
    } else if (_bannerDeleted) {
      // Banner deleted
      bannerBase64 = '';
    }
    
    await provider.updateProfile(
      nickname: _nicknameController.text.trim(),
      birthdate: _selectedBirthdate,
      profilePhotoUrl: _selectedImagePath,
      bannerUrl: bannerBase64,
      bio: _bioController.text.trim(),
    );
    
    if (mounted) {
      Navigator.pop(context);
    }
  }
  
  int _calculateAge(DateTime birthdate) {
    final now = DateTime.now();
    int age = now.year - birthdate.year;
    if (now.month < birthdate.month || 
        (now.month == birthdate.month && now.day < birthdate.day)) {
      age--;
    }
    return age;
  }
  
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<UserProfileProvider>(context);
    final profile = provider.profile;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.editProfile),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveProfile,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),
              
              // Banner Image
              GestureDetector(
                onTap: _pickBanner,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    children: [
                      // Banner Image Display
                      if (_selectedBannerPath != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(_selectedBannerPath!),
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        )
                      else if (!_bannerDeleted && profile?.bannerUrl != null && profile!.bannerUrl!.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: profile.bannerUrl!.startsWith('data:image')
                              ? Image.memory(
                                  base64Decode(profile.bannerUrl!.split(',')[1]),
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                )
                              : Image.network(
                                  profile.bannerUrl!,
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                        ),
                      
                      // Placeholder
                      if (_selectedBannerPath == null && (_bannerDeleted || profile?.bannerUrl == null || profile!.bannerUrl!.isEmpty))
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image, size: 48, color: Colors.grey[600]),
                              const SizedBox(height: 8),
                              Text(
                                l10n.addBanner('800', '300'),
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                      
                      // Camera Icon
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                        ),
                      ),
                      
                      // Delete Button
                      if (_selectedBannerPath != null || (!_bannerDeleted && profile?.bannerUrl != null && profile!.bannerUrl!.isNotEmpty))
                        Positioned(
                          left: 8,
                          top: 8,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedBannerPath = null;
                                _bannerDeleted = true;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.delete, size: 20, color: Colors.white),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Profile Photo
              Builder(
                builder: (context) {
                  final settingsProvider = Provider.of<SettingsProvider>(context);
                  final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;
                  
                  final photoSection = Stack(
                    children: [
                      GestureDetector(
                        onTap: _pickImage,
                        child: CircleAvatar(
                          radius: 60,
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          backgroundImage: _selectedImagePath != null
                              ? FileImage(File(_selectedImagePath!))
                              : (profile?.profilePhotoUrl != null && profile!.profilePhotoUrl!.isNotEmpty
                                  ? (profile.profilePhotoUrl!.startsWith('http')
                                      ? NetworkImage(profile.profilePhotoUrl!)
                                      : FileImage(File(profile.profilePhotoUrl!)) as ImageProvider)
                                  : null),
                          child: (_selectedImagePath == null && 
                                  (profile?.profilePhotoUrl == null || profile!.profilePhotoUrl!.isEmpty))
                              ? const Icon(Icons.person, size: 60, color: Colors.white)
                              : null,
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                        ),
                      ),
                      // Remove photo button
                      if (_selectedImagePath != null || (profile?.profilePhotoUrl != null && profile!.profilePhotoUrl!.isNotEmpty))
                        Positioned(
                          left: 0,
                          bottom: 0,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedImagePath = '';
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.delete, size: 20, color: Colors.white),
                            ),
                          ),
                        ),
                    ],
                  );
                  
                  return isChristmas
                      ? ChristmasCard(child: photoSection)
                      : photoSection;
                },
              ),
              
              const SizedBox(height: 40),
              
              // Nickname Field
              Builder(
                builder: (context) {
                  final settingsProvider = Provider.of<SettingsProvider>(context);
                  final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;
                  
                  final nicknameField = TextFormField(
                controller: _nicknameController,
                decoration: InputDecoration(
                  labelText: l10n.nickname,
                  prefixIcon: const Icon(Icons.person_outline),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.enterNickname;
                  }
                  if (value.trim().length < 2) {
                    return 'Nickname must be at least 2 characters';
                  }
                      return null;
                    },
                  );
                  
                  return isChristmas
                      ? ChristmasCard(child: nicknameField)
                      : nicknameField;
                },
              ),
              
              const SizedBox(height: 20),
              
              // Bio Field
              Builder(
                builder: (context) {
                  final settingsProvider = Provider.of<SettingsProvider>(context);
                  final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;
                  
                  final bioField = TextFormField(
                controller: _bioController,
                decoration: const InputDecoration(
                  labelText: 'Hakkında',
                  prefixIcon: Icon(Icons.info_outline),
                  border: OutlineInputBorder(),
                  hintText: 'Kendiniz hakkında birkaç şey yazın...',
                ),
                maxLines: 3,
                maxLength: 150,
                validator: (value) {
                  if (value != null && value.trim().length > 150) {
                    return 'Bio maksimum 150 karakter olabilir';
                  }
                      return null;
                    },
                  );
                  
                  return isChristmas
                      ? ChristmasCard(child: bioField)
                      : bioField;
                },
              ),
              
              const SizedBox(height: 20),
              
              // Birthdate Field
              Builder(
                builder: (context) {
                  final settingsProvider = Provider.of<SettingsProvider>(context);
                  final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;
                  
                  final birthdateField = InkWell(
                    onTap: _selectBirthdate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.birthdate,
                        prefixIcon: const Icon(Icons.cake_outlined),
                        border: const OutlineInputBorder(),
                      ),
                      child: Text(
                        _selectedBirthdate != null
                            ? '${_selectedBirthdate!.day}/${_selectedBirthdate!.month}/${_selectedBirthdate!.year}'
                            : l10n.selectBirthdate,
                        style: TextStyle(
                          color: _selectedBirthdate != null
                              ? Theme.of(context).textTheme.bodyLarge?.color
                              : Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.5),
                        ),
                      ),
                    ),
                  );
                  
                  return isChristmas
                      ? ChristmasCard(child: birthdateField)
                      : birthdateField;
                },
              ),
              
              const SizedBox(height: 20),
              
              // Age Display
              if (_selectedBirthdate != null)
                Builder(
                  builder: (context) {
                    final settingsProvider = Provider.of<SettingsProvider>(context);
                    final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;
                    
                    final ageContainer = Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${l10n.age}: ${_calculateAge(_selectedBirthdate!)}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    );
                    
                    return isChristmas
                        ? ChristmasCard(child: ageContainer)
                        : ageContainer;
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
