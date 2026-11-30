import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  for (final detail in [false, true]) {
    test(
      'GET ${detail ? 'detail' : 'list'} reports non-success responses',
      () async {
        final api = ApiClient(
          client: MockClient((_) async => http.Response('Unavailable', 503)),
        );
        addTearDown(api.close);
        await expectLater(
          detail ? api.getBlogPost(42) : api.getBlogPosts(),
          throwsA(
            isA<ApiException>()
                .having((error) => error.statusCode, 'status', 503)
                .having((error) => error.message, 'message', 'Unavailable'),
          ),
        );
      },
    );
  }

  test('GET blog detail reads a public object by integer ID', () async {
    final api = ApiClient(
      baseUrl: 'https://example.com',
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/blog-posts/42/');
        expect(request.headers.containsKey('Authorization'), isFalse);
        return http.Response(
          '{"id":42,"title":"Detail","content":"Full content"}',
          200,
        );
      }),
    );
    addTearDown(api.close);
    final post = await api.getBlogPost(42);
    expect(post.id, 42);
    expect(post.content, 'Full content');
  });

  test('GET blog list reads a public array in server order', () async {
    final api = ApiClient(
      baseUrl: 'https://example.com/',
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(
          request.url.toString(),
          'https://example.com/api/v1/blog-posts/',
        );
        expect(request.headers['Accept'], 'application/json');
        expect(request.headers.containsKey('Authorization'), isFalse);
        return http.Response(
          '[{"id":2,"title":"Alpha","content":"First","category":"dsa"},'
          '{"id":1,"title":"Beta","content":"Second"}]',
          200,
        );
      }),
    );
    addTearDown(api.close);

    final posts = await api.getBlogPosts();
    expect(posts.map((post) => post.id), [2, 1]);
    expect(posts.first.title, 'Alpha');
    expect(posts.first.content, 'First');
    expect(posts.first.category, 'dsa');
  });
}
