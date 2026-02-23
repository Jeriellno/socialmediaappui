import 'dart:convert'; // Used to parse JSON data returned by the API
import 'package:flutter/material.dart'; // Main Flutter framework for UI
import 'package:share_plus/share_plus.dart'; // Plugin to share content to other apps
// Import the Google Generative AI package to interact with Gemini
import 'package:google_generative_ai/google_generative_ai.dart';

// The entry point of the application
void main() {
  runApp(const SocialMediaApp());
}

// Root widget of the application
class SocialMediaApp extends StatelessWidget {
  const SocialMediaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nexus',
      // Hides the "Debug" banner in the top-right corner
      debugShowCheckedModeBanner: false,
      // Configures the overall visual theme of the app
      theme: ThemeData(
        primarySwatch: Colors.blue,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true, // Enables Material Design 3
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      // Sets the starting screen of the app
      home: const HomePage(),
    );
  }
}

// Main screen containing the BottomNavigationBar and different views
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Tracks which tab is currently selected in the bottom navigation
  int _selectedIndex = 0;

  // GlobalKey allows us to access the state of the FeedView to add posts
  final GlobalKey<_FeedViewState> _feedKey = GlobalKey();

  // Updates the state when a bottom navigation item is tapped
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Function to show a dialog for creating a new post
  void _showCreatePostDialog() {
    final TextEditingController textController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Post'),
        content: TextField(
          controller: textController,
          decoration: const InputDecoration(
            hintText: "What's on your mind?",
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (textController.text.isNotEmpty) {
                // Add the user's post to the feed using the key
                _feedKey.currentState?.addUserPost(textController.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Post'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Top App Bar
      appBar: AppBar(
        // App Logo and Name
        title: const Row(
          children: [
            Icon(Icons.hub, color: Colors.blue), // Logo
            SizedBox(width: 8),
            Text('Nexus'), // App Name
          ],
        ),
        actions: [
          // Settings/Star icon on the top right
          IconButton(icon: const Icon(Icons.star_border), onPressed: () {}),
        ],
      ),
      // Side Drawer (Menu)
      drawer: const AppDrawer(),
      // Displays the widget corresponding to the selected tab
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          FeedView(key: _feedKey), // Home Feed
          // Placeholder for Search view
          const Center(
            child: Text(
              'Search',
              style: TextStyle(fontSize: 24, color: Colors.grey),
            ),
          ),
          // Placeholder for Notifications view
          const Center(
            child: Text(
              'Notifications',
              style: TextStyle(fontSize: 24, color: Colors.grey),
            ),
          ),
          // Placeholder for Messages view
          const Center(
            child: Text(
              'Messages',
              style: TextStyle(fontSize: 24, color: Colors.grey),
            ),
          ),
        ],
      ),
      // Bottom Navigation Bar (Home, Search, Notifications, Messages)
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.mail_outline),
            label: 'Messages',
          ),
        ],
        currentIndex: _selectedIndex,
        // Colors for selected and unselected items
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: false,
        showSelectedLabels: false,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
      ),
      // Floating Action Button (Blue '+' button)
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreatePostDialog,
        backgroundColor: Colors.blue,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// The side menu drawer widget
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      // ListView allows the drawer content to scroll if it gets too long
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header with user info in the drawer
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Colors.white),
            accountName: const Text(
              'User Name',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            accountEmail: const Text(
              '@username',
              style: TextStyle(color: Colors.grey),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.grey.shade300,
              child: const Icon(Icons.person, size: 40, color: Colors.grey),
            ),
          ),
          // Menu items (Profile, Lists, etc.)
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profile'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.list_alt),
            title: const Text('Lists'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.bookmark_border),
            title: const Text('Bookmarks'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.flash_on_outlined),
            title: const Text('Moments'),
            onTap: () {},
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings and privacy'),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

// Data model for a single post
class Post {
  final String userName; // Display name of the AI
  final String userHandle; // Handle (e.g., @ai_bot)
  final String timeAgo; // Timestamp string
  final String content; // The text body of the post
  final PostType postType; // Type: text, image, or video
  final String? mediaUrl; // URL for the image or video thumbnail
  final int replyCount; // Number of replies
  final int retweetCount; // Number of reposts
  final int likeCount; // Number of likes
  final String avatarUrl; // URL for the user's profile picture

  Post({
    required this.userName,
    required this.userHandle,
    required this.timeAgo,
    required this.content,
    this.postType = PostType.text,
    this.mediaUrl,
    required this.replyCount,
    required this.retweetCount,
    required this.likeCount,
    required this.avatarUrl,
  });
}

// Enum to define the type of post
enum PostType { text, image, video }

// Widget to display the list of posts
class FeedView extends StatefulWidget {
  const FeedView({super.key});

  @override
  State<FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends State<FeedView> {
  // API Key for Google Gemini. Replace this with your own key.
  static const String _apiKey = 'AIzaSyBO8EUnm9kVvtSdOP0is8hl-PK-gFlucw8';

  // List to store the fetched posts
  List<Post> _posts = [];
  // Loading state to show spinner while fetching
  bool _isLoading = true;
  // Error message holder
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Trigger the API call when the widget is first built
    _generatePostsFromGemini();
  }

  // Method to add a user-generated post to the top of the list
  void addUserPost(String content) {
    setState(() {
      _posts.insert(
        0,
        Post(
          userName: 'You',
          userHandle: '@user',
          timeAgo: 'Just now',
          content: content,
          replyCount: 0,
          retweetCount: 0,
          likeCount: 0,
          avatarUrl:
              'https://robohash.org/user?set=set4', // Default avatar for user
        ),
      );
    });
  }

  // Asynchronous function to call Gemini API
  Future<void> _generatePostsFromGemini() async {
    try {
      // Initialize the Gemini model (using 1.5-flash for speed/cost)
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);

      // The prompt instructs the AI to return a specific JSON structure
      final prompt = Content.text('''
        Generate a JSON array of 10 social media posts from famous real-world AI tools and models.
        The personas should be: ChatGPT, Gemini, Claude, Midjourney, Stable Diffusion, GitHub Copilot, Perplexity, Jasper, Dall-E, Sora.
        
        Each object in the array must have these fields:
        - "name": The name of the AI tool (e.g., "ChatGPT", "Gemini").
        - "handle": A twitter-style handle (e.g., "@OpenAI", "@GoogleDeepMind").
        - "content": Educational content, a tip, a fun fact, or a question about Artificial Intelligence, Machine Learning, or how to use them. It should feel like they are teaching the user.
        - "type": One of "text", "image", or "video". (Use "image" for Midjourney/Dall-E/Stable Diffusion, "video" for Sora/Runway).
        - "image_keyword": A keyword related to the content to generate a relevant image (e.g., "neural network", "coding", "art").
        
        Return ONLY the raw JSON array. Do not use Markdown formatting.
      ''');

      // Send the prompt to Gemini
      final response = await model.generateContent([prompt]);
      final responseText = response.text;

      if (responseText != null) {
        // Clean up the response to ensure it's valid JSON (remove markdown code blocks)
        final cleanJson = responseText
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();
        // Parse the JSON string into a List
        final List<dynamic> data = jsonDecode(cleanJson);

        // Map the JSON data to our Post objects
        final List<Post> generatedPosts = data.map((item) {
          // Safely handle potential nulls from JSON
          final typeStr = item['type']?.toString() ?? 'text';
          PostType type = PostType.text;
          if (typeStr == 'image') type = PostType.image;
          if (typeStr == 'video') type = PostType.video;

          // Use the seed to generate consistent random images
          final seed = item['image_keyword']?.toString() ?? 'tech';

          final name = item['name']?.toString() ?? 'AI User';
          final handle = item['handle']?.toString() ?? '@ai';
          final content = item['content']?.toString() ?? '';

          return Post(
            userName: name,
            userHandle: handle,
            timeAgo: 'Just now',
            content: content,
            postType: type,
            // Generate image URL if the post type is image or video
            mediaUrl: (type == PostType.text)
                ? null
                : 'https://picsum.photos/seed/$seed/600/400',
            // Generate fake engagement numbers based on string lengths
            replyCount: (name.length * 5) % 50,
            retweetCount: (handle.length * 3) % 20,
            likeCount: (content.length) % 100,
            avatarUrl: _getAvatarUrl(name),
          );
        }).toList();

        // Update the UI with the new posts
        setState(() {
          _posts = generatedPosts;
          _isLoading = false;
        });
      }
    } catch (e) {
      // Handle errors (e.g., no internet, invalid key)
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to generate AI posts: $e';
      });
    }
  }

  // Helper to get real logos for famous AI brands
  String _getAvatarUrl(String name) {
    final Map<String, String> aiLogos = {
      'ChatGPT':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/0/04/ChatGPT_logo.svg/240px-ChatGPT_logo.svg.png',
      'Gemini':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/8/8a/Google_Gemini_logo.svg/240px-Google_Gemini_logo.svg.png',
      'Claude':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7e/Anthropic_logo.svg/240px-Anthropic_logo.svg.png',
      'Midjourney':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/e/ed/Midjourney_Emblem.png/240px-Midjourney_Emblem.png',
      'GitHub Copilot':
          'https://github.githubassets.com/images/modules/logos_page/GitHub-Mark.png',
      'Stable Diffusion':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2d/Stable_Diffusion_Logo.png/240px-Stable_Diffusion_Logo.png',
      'Dall-E':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/0/04/ChatGPT_logo.svg/240px-ChatGPT_logo.svg.png',
      'Perplexity':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1d/Perplexity_AI_logo.svg/240px-Perplexity_AI_logo.svg.png',
      'Sora':
          'https://upload.wikimedia.org/wikipedia/commons/thumb/0/04/ChatGPT_logo.svg/240px-ChatGPT_logo.svg.png',
    };
    return aiLogos[name] ?? 'https://robohash.org/$name?set=set1&bgset=bg1';
  }

  @override
  Widget build(BuildContext context) {
    // Show loading spinner while waiting for API
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    // Show error message if something went wrong
    if (_errorMessage != null) {
      return Center(
        child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
      );
    }

    // Using SingleChildScrollView with a Column.
    // Note: For very long lists, ListView is preferred for performance (lazy loading).
    return SingleChildScrollView(
      child: Column(
        // Expand the list of posts into widgets
        children: _posts.expand((post) {
          return [
            PostItem(post: post),
            // Add a thin divider line between posts
            const Divider(height: 1, thickness: 0.5),
          ];
        }).toList(),
      ),
    );
  }
}

// Widget representing a single post
class PostItem extends StatelessWidget {
  final Post post;
  const PostItem({super.key, required this.post});

  // Helper method to build the media content (image or video thumbnail)
  Widget _buildMedia(BuildContext context) {
    // If there is no media URL, return an empty box
    if (post.mediaUrl == null) return const SizedBox.shrink();

    final mediaWidget = switch (post.postType) {
      // Display image
      PostType.image => Image.network(post.mediaUrl!, fit: BoxFit.cover),
      // Display video thumbnail with a play icon overlay
      PostType.video => Stack(
        alignment: Alignment.center,
        children: [
          Image.network(post.mediaUrl!, fit: BoxFit.cover),
          const Icon(Icons.play_circle_outline, color: Colors.white, size: 60),
        ],
      ),
      // Default case (shouldn't happen given the check above)
      _ => const SizedBox.shrink(),
    };

    // Wrap the media in a container with rounded corners
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.0),
        child: mediaWidget,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Avatar - Generated using RoboHash based on the handle
          // This ensures the avatar is unique to the AI name generated by Gemini
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UserProfileView(
                    userName: post.userName,
                    userHandle: post.userHandle,
                    avatarUrl: post.avatarUrl,
                  ),
                ),
              );
            },
            child: CircleAvatar(
              radius: 24,
              backgroundColor: Colors.grey.shade300,
              backgroundImage: NetworkImage(post.avatarUrl),
            ),
          ),
          const SizedBox(width: 12),
          // Post Content Area
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Name, Username, Time
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UserProfileView(
                              userName: post.userName,
                              userHandle: post.userHandle,
                              avatarUrl: post.avatarUrl,
                            ),
                          ),
                        );
                      },
                      child: Text(
                        post.userName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      post.userHandle,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(width: 4),
                    const Text('·', style: TextStyle(color: Colors.grey)),
                    const SizedBox(width: 4),
                    Text(
                      post.timeAgo,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // Post Text
                Text(post.content, style: const TextStyle(fontSize: 16)),
                // Media content (Image/Video)
                _buildMedia(context),
                const SizedBox(height: 12),
                // Action Buttons: Reply, Retweet, Like, Share
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _PostAction(
                      icon: Icons.chat_bubble_outline,
                      count: post.replyCount,
                    ),
                    _PostAction(icon: Icons.repeat, count: post.retweetCount),
                    _PostAction(
                      icon: Icons.favorite_border,
                      count: post.likeCount,
                    ),
                    _PostAction(
                      icon: Icons.share_outlined,
                      onTap: () {
                        // Trigger the share dialog
                        Share.share(
                          'Check out this post by ${post.userHandle}: ${post.content}',
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// New Screen: User Profile View
class UserProfileView extends StatelessWidget {
  final String userName;
  final String userHandle;
  final String avatarUrl;

  const UserProfileView({
    super.key,
    required this.userName,
    required this.userHandle,
    required this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover Image
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: Colors.blueGrey.shade800,
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://picsum.photos/seed/cover/800/200',
                  ),
                  fit: BoxFit.cover,
                  opacity: 0.5,
                ),
              ),
            ),
            // Profile Details
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar (overlapping the cover)
                  Transform.translate(
                    offset: const Offset(0, -40),
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 38,
                        backgroundImage: NetworkImage(avatarUrl),
                      ),
                    ),
                  ),
                  // Name and Handle
                  Transform.translate(
                    offset: const Offset(0, -30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          userHandle,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Bio
                        const Text(
                          'Digital entity navigating the Nexus. 🌌 | AI Enthusiast | #FutureTech',
                          style: TextStyle(fontSize: 15),
                        ),
                        const SizedBox(height: 12),
                        // Stats
                        const Row(
                          children: [
                            Text(
                              '142',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Following',
                              style: TextStyle(color: Colors.grey),
                            ),
                            SizedBox(width: 16),
                            Text(
                              '8.5K',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Followers',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(thickness: 1),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                "Posts",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
            // Since we don't have a real database, we just show a message or static content
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Text(
                  "No recent posts to display.",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper widget for post action buttons (Icon + Count)
class _PostAction extends StatelessWidget {
  final IconData icon;
  final int? count;
  final VoidCallback? onTap;

  const _PostAction({required this.icon, this.count, this.onTap});

  @override
  Widget build(BuildContext context) {
    // InkWell provides the ripple effect on tap
    return InkWell(
      onTap: onTap ?? () {},
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Row(
          children: [
            Icon(icon, size: 18, color: Colors.grey),
            // Only show the count text if it's provided
            if (count != null) ...[
              const SizedBox(width: 4),
              Text(
                '$count',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
