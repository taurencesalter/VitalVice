import 'package:http/http.dart' as http;
import 'dart:convert';

class LinearService {
  final String apiKey;
  final String teamId;
  static const String baseUrl = 'https://api.linear.app/graphql';

  LinearService({
    required this.apiKey,
    required this.teamId,
  });

  /// Create a new issue in Linear
  Future<String?> createIssue({
    required String title,
    required String description,
    String priority = 'Medium',
    String? assigneeId,
  }) async {
    final query = '''
      mutation CreateIssue(\$input: IssueCreateInput!) {
        issueCreate(input: \$input) {
          issue {
            id
            identifier
            title
            url
          }
        }
      }
    ''';

    final variables = {
      'input': {
        'teamId': teamId,
        'title': title,
        'description': description,
        'priority': _priorityToInt(priority),
        if (assigneeId != null) 'assigneeId': assigneeId,
      }
    };

    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'query': query,
          'variables': variables,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['errors'] != null) {
          print('Linear API error: ${data['errors']}');
          return null;
        }
        return data['data']['issueCreate']['issue']['identifier'];
      } else {
        print('Failed to create Linear issue: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error creating Linear issue: $e');
      return null;
    }
  }

  /// Update an existing issue
  Future<bool> updateIssue({
    required String issueId,
    String? title,
    String? description,
    String? status,
  }) async {
    final query = '''
      mutation UpdateIssue(\$id: String!, \$input: IssueUpdateInput!) {
        issueUpdate(id: \$id, input: \$input) {
          issue {
            id
            title
          }
        }
      }
    ''';

    final updateInput = <String, dynamic>{};
    if (title != null) updateInput['title'] = title;
    if (description != null) updateInput['description'] = description;
    if (status != null) updateInput['stateId'] = status;

    final variables = {
      'id': issueId,
      'input': updateInput,
    };

    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'query': query,
          'variables': variables,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['errors'] == null;
      }
      return false;
    } catch (e) {
      print('Error updating Linear issue: $e');
      return false;
    }
  }

  /// Create a bug report from Sentry error
  Future<String?> createBugFromError({
    required String title,
    required String errorMessage,
    required String stackTrace,
    required String userId,
    String? appVersion,
  }) async {
    final description = '''
**Error Details**
- **User ID**: $userId
- **App Version**: ${appVersion ?? 'unknown'}
- **Error**: $errorMessage

**Stack Trace**
\`\`\`
$stackTrace
\`\`\`

**Steps to Reproduce**
(To be filled by team)

**Expected Behavior**
(To be filled by team)

**Actual Behavior**
Error occurred as described above.
    ''';

    return await createIssue(
      title: title,
      description: description,
      priority: 'High',
    );
  }

  /// Create a feature request
  Future<String?> createFeatureRequest({
    required String title,
    required String description,
    required String userId,
  }) async {
    final fullDescription = '''
**Feature Request**
- **Requested by**: $userId
- **Description**: $description

**Use Case**
(To be filled)

**Acceptance Criteria**
- [ ] Criterion 1
- [ ] Criterion 2
    ''';

    return await createIssue(
      title: title,
      description: fullDescription,
      priority: 'Medium',
    );
  }

  /// Get all issues for the team
  Future<List<Map<String, dynamic>>> getTeamIssues() async {
    final query = '''
      query GetTeamIssues(\$teamId: String!) {
        team(id: \$teamId) {
          issues(first: 50) {
            nodes {
              id
              identifier
              title
              description
              priority
              state {
                name
              }
              assignee {
                displayName
              }
              createdAt
            }
          }
        }
      }
    ''';

    final variables = {'teamId': teamId};

    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'query': query,
          'variables': variables,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['errors'] != null) {
          print('Linear API error: ${data['errors']}');
          return [];
        }
        final issues = data['data']['team']['issues']['nodes'];
        return List<Map<String, dynamic>>.from(issues);
      }
      return [];
    } catch (e) {
      print('Error fetching Linear issues: $e');
      return [];
    }
  }

  /// Convert priority string to Linear priority integer
  int _priorityToInt(String priority) {
    switch (priority.toLowerCase()) {
      case 'urgent':
      case 'critical':
        return 1;
      case 'high':
        return 2;
      case 'medium':
        return 3;
      case 'low':
        return 4;
      default:
        return 3;
    }
  }
}
