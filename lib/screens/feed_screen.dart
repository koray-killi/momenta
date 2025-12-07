import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/post_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/user_profile_provider.dart';
import '../models/post.dart';
import '../widgets/user_avatar.dart';
import '../widgets/christmas_decorative_widgets.dart';
import '../widgets/christmas_appbar_decoration.dart';
import '../widgets/christmas_decoration.dart';
import 'add_post_screen.dart';
import 'post_detail_screen.dart';
import 'user_profile_screen.dart';
import 'package:timeago/timeago.dart' as timeago;

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  @override
  void initState() {
    super.initState();
    // Load posts when screen loads
    Future.microtask(() {
      context.read<PostProvider>().loadPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;
    
    final scaffold = Scaffold(
      backgroundColor: isChristmas ? Colors.transparent : null,
      extendBodyBehindAppBar: false,
      appBar: isChristmas
          ? PreferredSize(
              preferredSize: const Size.fromHeight(kToolbarHeight),
              child: ChristmasAppBarDecoration(
                appBar: AppBar(
                  title: Text(l10n.feed),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddPostScreen(),
                          ),
                        );
                        // Reload posts if a new post was created
                        if (result == true && mounted) {
                          context.read<PostProvider>().loadPosts();
                        }
                      },
                    ),
                  ],
                ),
              ),
            )
          : AppBar(
              title: Text(l10n.feed),
              actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddPostScreen(),
                ),
              );
              // Reload posts if a new post was created
              if (result == true && mounted) {
                context.read<PostProvider>().loadPosts();
              }
            },
          ),
        ],
      ),
      body: Consumer<PostProvider>(
        builder: (context, postProvider, child) {
          if (postProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (postProvider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    postProvider.errorMessage!,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => postProvider.loadPosts(),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }

          if (postProvider.posts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.feed_outlined, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noPostsYet,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.beTheFirstToPost,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddPostScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: Text(l10n.createPost),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => postProvider.loadPosts(),
            child: ListView.builder(
              itemCount: postProvider.posts.length,
              itemBuilder: (context, index) {
                final post = postProvider.posts[index];
                return _PostCard(post: post);
              },
            ),
          );
        },
      ),
    );
    
    if (isChristmas) {
      return Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: ChristmasDecoration(child: scaffold),
      );
    }
    return scaffold;
  }
}

class _PostCard extends StatelessWidget {
  final Post post;

  const _PostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final currentUserId = authProvider.user?.uid ?? '';
    
    // Use Consumer to rebuild when post changes
    return Consumer<PostProvider>(
      builder: (context, postProvider, _) {
        // Get the latest post data
        final updatedPost = postProvider.posts.firstWhere(
          (p) => p.id == post.id,
          orElse: () => post,
        );
        final isLiked = updatedPost.likes.contains(currentUserId);

        return _buildPostCard(context, updatedPost, isLiked, currentUserId, postProvider);
      },
    );
  }

  Widget _buildPostCard(BuildContext context, Post post, bool isLiked, String currentUserId, PostProvider postProvider) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isChristmas = settingsProvider.themeMode == AppThemeMode.christmas;
    final userProfileProvider = Provider.of<UserProfileProvider>(context);
    
    // Get current profile photo for the current user's posts
    final displayPhotoUrl = post.userId == currentUserId 
        ? userProfileProvider.profile?.profilePhotoUrl 
        : post.userPhotoUrl;

    final cardChild = InkWell(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PostDetailScreen(post: post),
          ),
        );
        // Reload posts after returning from detail screen
        postProvider.loadPosts();
      },
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User info header
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UserProfileScreen(
                          userId: post.userId,
                          userNickname: post.userNickname,
                          userPhotoUrl: displayPhotoUrl,
                        ),
                      ),
                    );
                  },
                  child: UserAvatar(
                    photoUrl: displayPhotoUrl,
                    userName: post.userNickname,
                    radius: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => UserProfileScreen(
                            userId: post.userId,
                            userNickname: post.userNickname,
                            userPhotoUrl: post.userPhotoUrl,
                          ),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              post.userNickname,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            if (post.customBadge != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      post.customBadgeIcon ?? '⭐',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      post.customBadge!,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          timeago.format(post.createdAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Delete button for own posts
                if (post.userId == currentUserId)
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final l10n = AppLocalizations.of(context)!;
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(l10n.deletePost),
                          content: Text(l10n.deletePostConfirm),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: Text(l10n.cancel),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: Text(l10n.delete),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await postProvider.deletePost(post.id);
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Habit badge if exists
            if (post.habitTitle != null && post.habitTitle!.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white.withOpacity(0.15)
                      : Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white.withOpacity(0.3)
                        : Theme.of(context).primaryColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.emoji_events,
                      size: 18,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white.withOpacity(0.9)
                          : Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      post.habitTitle!,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white.withOpacity(0.7)
                            : Theme.of(context).primaryColor.withOpacity(0.8),
                      ),
                    ),
                    if (post.habitStreak > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.orange.withOpacity(0.3)
                              : Colors.orange.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '🔥 ${post.habitStreak} gün',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.orange.shade300
                                : Colors.orange.shade700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            
            // Post content
            Text(
              post.content,
              style: const TextStyle(fontSize: 15),
            ),
            
            // Post image if exists
            if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _buildPostImage(post.imageUrl!),
                ),
              ),
            
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 4),
            
            // Action buttons
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    isLiked ? Icons.favorite : Icons.favorite_border,
                    color: isLiked ? Colors.red : null,
                  ),
                  onPressed: () => postProvider.toggleLike(post.id),
                ),
                Text('${post.likes.length}'),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(Icons.comment_outlined),
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PostDetailScreen(post: post),
                      ),
                    );
                    // Reload posts after returning from detail screen
                    postProvider.loadPosts();
                  },
                ),
                Text('${post.commentCount}'),
              ],
            ),
          ],
        ),
      ),
    );
    
    if (isChristmas) {
      return ChristmasCard(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: cardChild,
      );
    }
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: cardChild,
    );
  }

  Widget _buildPostImage(String imageUrl) {
    // Check if it's a base64 image (data URL)
    if (imageUrl.startsWith('data:image')) {
      try {
        final base64String = imageUrl.split(',')[1];
        final bytes = base64Decode(base64String);
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          width: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              height: 200,
              color: Colors.grey[200],
              child: const Center(
                child: Icon(Icons.broken_image, size: 48),
              ),
            );
          },
        );
      } catch (e) {
        return Container(
          height: 200,
          color: Colors.grey[200],
          child: const Center(
            child: Icon(Icons.broken_image, size: 48),
          ),
        );
      }
    } else {
      // Regular network image URL
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 200,
            color: Colors.grey[200],
            child: const Center(
              child: Icon(Icons.broken_image, size: 48),
            ),
          );
        },
      );
    }
  }
}
