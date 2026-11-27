import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/blog_post.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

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

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final picture = _picture.text.trim();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ringkasan Blog Post'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Judul: ${_title.text.trim()}'),
              const SizedBox(height: 12),
              Text('Konten: ${_content.text.trim()}'),
              const SizedBox(height: 12),
              Text('Kategori: $_category'),
              const SizedBox(height: 12),
              Text(
                'URL Gambar: ${picture.isEmpty ? 'Tidak dicantumkan' : picture}',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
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
              validator: _requiredText,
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
            ElevatedButton(onPressed: _save, child: const Text('Simpan')),
          ],
        ),
      ),
    );
  }
}
