import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/admin_service.dart';
import '../l10n/app_localizations.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _adminService = AdminService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔐 Admin Panel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              _adminService.logout();
              Navigator.pop(context);
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.people), text: 'Kullanıcılar'),
            Tab(icon: Icon(Icons.post_add), text: 'Gönderiler'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildUsersTab(),
          _buildPostsTab(),
        ],
      ),
    );
  }

  Widget _buildUsersTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _adminService.getAllUsers(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Hata: ${snapshot.error}'));
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final users = snapshot.data!.docs;

        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index].data() as Map<String, dynamic>;
            final userId = users[index].id;
            final isBanned = user['isBanned'] ?? false;
            final customBadge = user['customBadge'];

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundImage: user['photoURL'] != null
                      ? NetworkImage(user['photoURL'])
                      : null,
                  child: user['photoURL'] == null
                      ? Text(user['nickname']?[0] ?? '?')
                      : null,
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        user['nickname'] ?? 'Anonim',
                        style: TextStyle(
                          decoration: isBanned ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                    if (customBadge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(user['customBadgeIcon'] ?? '⭐'),
                            const SizedBox(width: 4),
                            Text(
                              customBadge,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user['email'] ?? ''),
                    if (isBanned)
                      Text(
                        '🚫 Banlı: ${user['banReason'] ?? 'Sebep belirtilmemiş'}',
                        style: const TextStyle(color: Colors.red),
                      ),
                  ],
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'badge':
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _showBadgeDialog(userId);
                        });
                        break;
                      case 'removeBadge':
                        _removeBadge(userId);
                        break;
                      case 'ban':
                        if (isBanned) {
                          _unbanUser(userId);
                        } else {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _showBanDialog(userId);
                          });
                        }
                        break;
                    }
                  },
                  itemBuilder: (menuContext) {
                    final l10n = AppLocalizations.of(menuContext)!;
                    return [
                      PopupMenuItem(
                        value: 'badge',
                        child: Text(l10n.giveBadge),
                      ),
                      if (customBadge != null)
                        PopupMenuItem(
                          value: 'removeBadge',
                          child: Text(l10n.removeBadge),
                        ),
                      PopupMenuItem(
                        value: 'ban',
                        child: Text(isBanned ? l10n.unban : l10n.ban),
                      ),
                    ];
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPostsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _adminService.getAllPosts(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Hata: ${snapshot.error}'));
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final posts = snapshot.data!.docs;

        return ListView.builder(
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index].data() as Map<String, dynamic>;
            final postId = posts[index].id;

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: post['imageUrl'] != null
                    ? Image.network(
                        post['imageUrl'],
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      )
                    : const Icon(Icons.article, size: 60),
                title: Text(post['caption'] ?? ''),
                subtitle: Text('Yazar: ${post['authorName'] ?? 'Bilinmiyor'}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _deletePost(postId, post['caption'] ?? 'Bu gönderi');
                    });
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showBadgeDialog(String userId) {
    if (!mounted) return;
    
    final nameController = TextEditingController();
    final iconController = TextEditingController();

    final l10n = AppLocalizations.of(context)!;
    
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.giveBadge),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: l10n.badgeName,
                hintText: 'VIP, Moderator, vb.',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: iconController,
              decoration: InputDecoration(
                labelText: l10n.badgeIcon,
                hintText: '⭐, 👑, 💎',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              nameController.dispose();
              iconController.dispose();
              Navigator.pop(dialogContext);
            },
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final name = nameController.text;
                final icon = iconController.text.isEmpty ? '⭐' : iconController.text;
                nameController.dispose();
                iconController.dispose();
                Navigator.pop(dialogContext);
                
                await _adminService.giveBadge(userId, name, icon);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.badgeGiven)),
                  );
                }
              }
            },
            child: Text(l10n.give),
          ),
        ],
      ),
    );
  }

  void _removeBadge(String userId) async {
    final l10n = AppLocalizations.of(context)!;
    await _adminService.removeBadge(userId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.badgeRemoved)),
      );
    }
  }

  void _showBanDialog(String userId) {
    if (!mounted) return;
    
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Kullanıcıyı Banla'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            labelText: 'Ban Sebebi',
            hintText: 'Uygunsuz içerik, spam, vb.',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () {
              reasonController.dispose();
              Navigator.pop(dialogContext);
            },
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () async {
              final reason = reasonController.text.isEmpty
                  ? 'Sebep belirtilmedi'
                  : reasonController.text;
              reasonController.dispose();
              Navigator.pop(dialogContext);
              
              await _adminService.banUser(userId, reason);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Kullanıcı banlandı!')),
                );
              }
            },
            child: const Text(
              'Banla',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _unbanUser(String userId) async {
    await _adminService.unbanUser(userId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ban kaldırıldı!')),
      );
    }
  }

  void _deletePost(String postId, String caption) {
    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Gönderiyi Sil'),
        content: Text('Bu gönderiyi silmek istediğinizden emin misiniz?\n\n"$caption"'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await _adminService.deletePost(postId);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Gönderi silindi!')),
                );
              }
            },
            child: const Text(
              'Sil',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
