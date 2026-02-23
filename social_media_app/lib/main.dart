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
      title: 'Social Media App',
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

  // List of views corresponding to the bottom navigation items
  static const List<Widget> _widgetOptions = <Widget>[
    FeedView(), // Home Feed
    // Placeholder for Search view
    Center(
      child: Text('Search', style: TextStyle(fontSize: 24, color: Colors.grey)),
    ),
    // Placeholder for Notifications view
    Center(
      child: Text(
        'Notifications',
        style: TextStyle(fontSize: 24, color: Colors.grey),
      ),
    ),
    // Placeholder for Messages view
    Center(
      child: Text(
        'Messages',
        style: TextStyle(fontSize: 24, color: Colors.grey),
      ),
    ),
  ];

  // Updates the state when a bottom navigation item is tapped
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Top App Bar
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          // Settings/Star icon on the top right
          IconButton(icon: const Icon(Icons.star_border), onPressed: () {}),
        ],
      ),
      // Side Drawer (Menu)
      drawer: const AppDrawer(),
      // Displays the widget corresponding to the selected tab
      body: IndexedStack(index: _selectedIndex, children: _widgetOptions),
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
        onPressed: () {},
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
  static const String _apiKey = 'AIzaSyCNC2r03z_a07NX6XlIN-dneC2IkTtEdnw';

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

  // Asynchronous function to call Gemini API
  Future<void> _generatePostsFromGemini() async {
    try {
      // Initialize the Gemini model (using 1.5-flash for speed/cost)
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);

      // The prompt instructs the AI to return a specific JSON structure
      final prompt = Content.text('''
        Generate a JSON array of 10 fictional social media posts from futuristic AI personas. 
        Each object in the array must have these fields:
        - "name": A creative AI name (e.g., "Nexus-7", "DeepThought").
        - "handle": A twitter-style handle (e.g., "@nexus_sys").
        - "content": A short, engaging post about technology, space, or AI life.
        - "type": One of "text", "image", or "video".
        - "image_seed": A random single word keyword to generate an image (e.g., "robot", "galaxy", "circuit").
        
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
          final typeStr = item['type'] as String;
          PostType type = PostType.text;
          if (typeStr == 'image') type = PostType.image;
          if (typeStr == 'video') type = PostType.video;

          // Use the seed to generate consistent random images
          final seed = item['image_seed'] ?? 'tech';

          return Post(
            userName: item['name'],
            userHandle: item['handle'],
            timeAgo: 'Just now',
            content: item['content'],
            postType: type,
            // Generate image URL if the post type is image or video
            mediaUrl: (type == PostType.text)
                ? null
                : 'https://picsum.photos/seed/$seed/600/400',
            // Generate fake engagement numbers based on string lengths
            replyCount: (item['name'].length * 5) % 50,
            retweetCount: (item['handle'].length * 3) % 20,
            likeCount: (item['content'].length) % 100,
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
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.grey.shade300,
            backgroundImage: NetworkImage(
              'https://robohash.org/${post.userHandle}?set=set1&bgset=bg1',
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
                    Text(
                      post.userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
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
