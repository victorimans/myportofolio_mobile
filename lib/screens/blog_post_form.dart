import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/blog_post.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class BlogPostFormPage extends StatefulWidget {
  const BlogPostFormPage({super.key});

  @override
  State<BlogPostFormPage> createState() => _BlogPostFormPageState();
}

class _BlogPostFormPageState extends State<BlogPostFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _content = TextEditingController();
  final _picture = TextEditingController();
  String _category = 'ai';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    _picture.dispose();
    super.dispose();
  }

  String? _requiredText(String? value) {
    final text = (value ?? '').replaceAll(RegExp(r'<[^>]*>'), '').trim();
    return text.isEmpty
        ? 'Wajib diisi, tidak boleh hanya spasi atau tag HTML.'
        : null;
  }

  Future<void> _save() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);
    try {
      final loggedIn = await ensureLoggedIn(context);
      if (!mounted || !loggedIn) return;
      final token = context.read<AuthState>().token;
      if (token == null) return;
      final picture = _picture.text.trim();
      final created = await context.read<ApiClient>().createBlogPost(
        BlogPost(
          title: _title.text.trim(),
          content: _content.text.trim(),
          category: _category,
          pictureLink: picture.isEmpty ? null : picture,
        ),
        token: token,
      );
      if (!mounted) return;
      Navigator.pop(context, created);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        try {
          await context.read<AuthState>().logout();
        } catch (_) {
          // AuthState clears the local token even if logout cannot reach the server.
        }
        if (!mounted) return;
        _showError('Sesi berakhir. Silakan login kembali.');
        await ensureLoggedIn(context);
        return;
      }
      _showError(
        error.statusCode == 403
            ? 'Anda tidak memiliki izin membuat Blog Post.'
            : 'Gagal menyimpan Blog Post. Silakan coba lagi.',
      );
    } catch (_) {
      if (mounted) _showError('Gagal menyimpan Blog Post. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Blog Post'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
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
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Judul'),
              validator: (value) =>
                  _requiredText(value) ??
                  ((value?.trim().length ?? 0) > 255
                      ? 'Judul maksimal 255 karakter.'
                      : null),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _content,
              decoration: const InputDecoration(labelText: 'Konten'),
              minLines: 5,
              maxLines: 12,
              validator: _requiredText,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: BlogPost.categories
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              validator: (value) => BlogPost.categories.contains(value)
                  ? null
                  : 'Pilih kategori yang valid.',
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _picture,
              decoration: const InputDecoration(
                labelText: 'URL Gambar (Opsional)',
              ),
              keyboardType: TextInputType.url,
              validator: (value) {
                if (value == null || value.trim().isEmpty) return null;
                final uri = Uri.tryParse(value.trim());
                return uri == null ||
                        ![
                          'http',
                          'https',
                          'ftp',
                          'ftps',
                        ].contains(uri.scheme.toLowerCase()) ||
                        uri.host.isEmpty ||
                        RegExp(r'\s').hasMatch(value.trim())
                    ? 'Masukkan URL gambar yang valid.'
                    : null;
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _save,
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
