import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/blog_post.dart';
import 'package:myportofolio_mobile/screens/blog_post_detail_screen.dart';
import 'package:myportofolio_mobile/screens/blog_post_form.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:provider/provider.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

class BlogPostListScreen extends StatefulWidget {
  const BlogPostListScreen({super.key});

  @override
  State<BlogPostListScreen> createState() => _BlogPostListScreenState();
}

class _BlogPostListScreenState extends State<BlogPostListScreen> {
  late Future<List<BlogPost>> _postsFuture;

  @override
  void initState() {
    super.initState();
    _postsFuture = context.read<ApiClient>().getBlogPosts();
  }

  Future<void> _reload() async {
    final future = context.read<ApiClient>().getBlogPosts();
    setState(() {
      _postsFuture = future;
    });
    try {
      await future;
    } catch (_) {
      // FutureBuilder displays errors, including refresh failures.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Blog Post')),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah Blog Post',
        child: const Icon(Icons.add),
        onPressed: () async {
          final loggedIn = await ensureLoggedIn(context);
          if (!context.mounted || !loggedIn) return;
          final created = await Navigator.push<BlogPost>(
            context,
            MaterialPageRoute<BlogPost>(
              builder: (_) => const BlogPostFormPage(),
            ),
          );
          if (!context.mounted || created == null) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Blog Post "${created.title}" berhasil disimpan.'),
            ),
          );
          await _reload();
        },
      ),
      drawer: LeftDrawer(
        onHomeTap: () => Navigator.popUntil(context, (route) => route.isFirst),
        onBlogPostTap: () => Navigator.pop(context),
        onAddProjectTap: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const ProjectFormPage()),
          );
        },
      ),
      body: FutureBuilder<List<BlogPost>>(
        future: _postsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Gagal memuat tulisan. Silakan coba lagi.'),
                  ElevatedButton(
                    onPressed: _reload,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          final posts = snapshot.data ?? const <BlogPost>[];
          if (posts.isNotEmpty) {
            return RefreshIndicator(
              onRefresh: _reload,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: posts.length,
                itemBuilder: (context, index) => Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    title: Text(posts[index].title),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(posts[index].category),
                        const SizedBox(height: 4),
                        Text(posts[index].content),
                      ],
                    ),
                    isThreeLine: true,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            BlogPostDetailScreen(post: posts[index]),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(
                  height: 300,
                  child: Center(child: Text('Belum ada tulisan.')),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
