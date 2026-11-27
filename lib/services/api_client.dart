import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/models/project.dart';

/// Exception thrown when an API request returns a non-2xx status code.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Session credentials obtained separately from the backend's session login.
/// The DRF token endpoint does not issue these credentials.
class ProjectSession {
  const ProjectSession({required this.sessionId, required this.csrfToken});

  final String sessionId;
  final String csrfToken;
}

/// HTTP client for the MyPortfolio Django REST Framework backend.
class ApiClient {
  ApiClient({
    http.Client? client,
    this.baseUrl = apiBaseUrl,
    this.projectSession,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  /// Set after session login; clear when that session is logged out.
  /// On Flutter web, use a client configured to send browser credentials;
  /// browsers manage the Cookie header themselves.
  ProjectSession? projectSession;

  void close() => _client.close();

  Uri _uri(String path) =>
      Uri.parse('${baseUrl.replaceFirst(RegExp(r'/+$'), '')}$path');

  Map<String, String> _projectHeaders({bool write = false}) {
    final session = projectSession;
    if (write && session == null) {
      throw const ApiException(
        403,
        'Project changes require session authentication and CSRF. '
        'A DRF login token alone is not supported by this endpoint.',
      );
    }
    return {
      'Accept': 'application/json',
      if (write) 'Content-Type': 'application/json; charset=UTF-8',
      if (session != null)
        'Cookie':
            'sessionid=${session.sessionId}; csrftoken=${session.csrfToken}',
      if (write && session != null) ...{
        'X-CSRFToken': session.csrfToken,
        'Referer': '${baseUrl.replaceFirst(RegExp(r'/+$'), '')}/',
      },
    };
  }

  Future<List<Project>> getProjects({String? title}) async {
    final query = title?.trim();
    final response = await _client.get(
      _uri('/api/v1/projects/').replace(
        queryParameters: query == null || query.isEmpty
            ? null
            : {'title': query},
      ),
      headers: _projectHeaders(),
    );
    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => Project.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Project> createProject(
    Project project, {
    // Retained for source compatibility. Project endpoints ignore token auth.
    String? token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/projects/'),
      headers: _projectHeaders(write: true),
      body: jsonEncode(project.toJson()),
    );
    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return Project.fromJson(decoded);
  }

  Future<Project> getProject(String id) async {
    final response = await _client.get(
      _uri('/api/v1/projects/${Uri.encodeComponent(id)}/'),
      headers: _projectHeaders(),
    );
    return _projectResponse(response);
  }

  /// Replaces all writable fields (PUT). Server-owned fields are excluded.
  Future<Project> updateProject(String id, Project project) async {
    final response = await _client.put(
      _uri('/api/v1/projects/${Uri.encodeComponent(id)}/'),
      headers: _projectHeaders(write: true),
      body: jsonEncode(project.toJson()),
    );
    return _projectResponse(response);
  }

  /// Updates only supplied writable fields (PATCH).
  Future<Project> patchProject(
    String id, {
    String? title,
    String? description,
    String? techStack,
    String? projectUrl,
    String? projectImageUrl,
  }) async {
    final response = await _client.patch(
      _uri('/api/v1/projects/${Uri.encodeComponent(id)}/'),
      headers: _projectHeaders(write: true),
      body: jsonEncode({
        if (title != null) 'title': title,
        if (description != null) 'description': description,
        if (techStack != null) 'tech_stack': techStack,
        if (projectUrl != null) 'project_url': projectUrl,
        if (projectImageUrl != null) 'project_image_url': projectImageUrl,
      }),
    );
    return _projectResponse(response);
  }

  Future<void> deleteProject(String id) async {
    final response = await _client.delete(
      _uri('/api/v1/projects/${Uri.encodeComponent(id)}/'),
      headers: _projectHeaders(write: true),
    );
    // A successful delete returns 204 with no JSON body.
    _ensureSuccess(response);
  }

  Future<Project> toggleProjectStar(String id) async {
    final response = await _client.post(
      _uri('/api/v1/projects/${Uri.encodeComponent(id)}/star/'),
      headers: _projectHeaders(write: true),
    );
    return _projectResponse(response);
  }

  Project _projectResponse(http.Response response) {
    _ensureSuccess(response);
    return Project.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<String> obtainToken(String username, String password) async {
    final response = await _client.post(
      _uri('/api/v1/auth/token/'),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode({'username': username, 'password': password}),
    );
    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return decoded['token'] as String;
  }

  Future<void> logout({required String token}) async {
    final response = await _client.post(
      _uri('/api/v1/auth/logout/'),
      headers: {'Authorization': 'Token $token'},
    );
    _ensureSuccess(response);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw ApiException(response.statusCode, response.body);
  }
}
