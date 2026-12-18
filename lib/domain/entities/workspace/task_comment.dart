import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/workspace_member.dart';

/// One file or link attached to a comment.
class CommentAttachment extends Equatable {
  /// Attachment identity.
  final String id;

  /// Display file name.
  final String name;

  /// Storage path or download URI.
  final String? uri;

  /// Optional byte size.
  final int? sizeBytes;

  /// Optional media type.
  final String? contentType;

  /// The account that uploaded the attachment.
  final String? uploadedBy;

  const CommentAttachment({
    required this.id,
    required this.name,
    this.uri,
    this.sizeBytes,
    this.contentType,
    this.uploadedBy,
  });

  /// Decodes a stored attachment.
  factory CommentAttachment.fromJson(Map<String, dynamic> json) =>
      CommentAttachment(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        uri: json['uri'] as String?,
        sizeBytes: json['sizeBytes'] is num
            ? (json['sizeBytes'] as num).toInt()
            : null,
        contentType: json['contentType'] as String?,
        uploadedBy: json['uploadedBy'] as String?,
      );

  /// Encodes the attachment for storage.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'uri': uri,
        'sizeBytes': sizeBytes,
        'contentType': contentType,
        'uploadedBy': uploadedBy,
      };

  @override
  List<Object?> get props => [id, name, uri, sizeBytes, contentType, uploadedBy];
}

/// A comment attached to a workspace task or project.
///
/// Comments, attachments and mentions inherit the access boundary of their
/// workspace and project. Mentions are filtered to users who can read the
/// comment's parent, and attachments are only exposed alongside a readable
/// comment.
class TaskComment extends Equatable {
  /// Comment identity.
  final String id;

  /// The task the comment belongs to, when task-scoped.
  final String? taskId;

  /// The project boundary, when project-scoped.
  final String? projectId;

  /// The author account identity.
  final String authorId;

  /// Comment text.
  final String body;

  /// Mentioned account identities.
  final List<String> mentions;

  /// Attached files or links.
  final List<CommentAttachment> attachments;

  /// When the comment was written.
  final DateTime createdAt;

  /// When the comment was last edited.
  final DateTime? editedAt;

  /// When the comment was soft-deleted.
  final DateTime? deletedAt;

  const TaskComment({
    required this.id,
    this.taskId,
    this.projectId,
    required this.authorId,
    required this.body,
    this.mentions = const <String>[],
    this.attachments = const <CommentAttachment>[],
    required this.createdAt,
    this.editedAt,
    this.deletedAt,
  });

  /// Decodes a stored comment.
  factory TaskComment.fromJson(Map<String, dynamic> json) => TaskComment(
        id: json['id']?.toString() ?? '',
        taskId: json['taskId'] as String?,
        projectId: json['projectId'] as String?,
        authorId: json['authorId']?.toString() ?? '',
        body: json['body']?.toString() ?? '',
        mentions: json['mentions'] is List
            ? [
                for (final id in json['mentions'] as List)
                  if (id != null) id.toString(),
              ]
            : const <String>[],
        attachments: json['attachments'] is List
            ? [
                for (final entry in json['attachments'] as List)
                  if (entry is Map)
                    CommentAttachment.fromJson(entry.cast<String, dynamic>()),
              ]
            : const <CommentAttachment>[],
        createdAt: decodeTaskInstant(json['createdAt']) ??
            DateTime.fromMillisecondsSinceEpoch(0),
        editedAt: decodeTaskInstant(json['editedAt']),
        deletedAt: decodeTaskInstant(json['deletedAt']),
      );

  /// Encodes this comment for storage.
  Map<String, dynamic> toJson() => {
        'id': id,
        'taskId': taskId,
        'projectId': projectId,
        'authorId': authorId,
        'body': body,
        'mentions': mentions,
        'attachments': [for (final item in attachments) item.toJson()],
        'createdAt': createdAt.toIso8601String(),
        'editedAt': editedAt?.toIso8601String(),
        'deletedAt': deletedAt?.toIso8601String(),
      };

  /// Whether the comment was soft-deleted.
  bool get isDeleted => deletedAt != null;

  @override
  List<Object?> get props => [
        id,
        taskId,
        projectId,
        authorId,
        body,
        mentions,
        attachments,
        createdAt,
        editedAt,
        deletedAt,
      ];
}

/// Whether [viewerId] can read [comment] in the supplied workspace.
bool canViewTaskComment({
  required TaskComment comment,
  required Workspace workspace,
  required String viewerId,
  required Iterable<SharedProject> projects,
}) {
  if (workspace.roleOf(viewerId) == null) return false;
  if (comment.projectId != null) {
    SharedProject? project;
    for (final candidate in projects) {
      if (candidate.id == comment.projectId) {
        project = candidate;
        break;
      }
    }
    if (project == null) return false;
    if (!canAccessProject(
      project: project,
      workspace: workspace,
      userId: viewerId,
    )) {
      return false;
    }
  }
  return true;
}

/// Returns comments visible to [viewerId], newest first.
List<TaskComment> visibleTaskComments(
  Iterable<TaskComment> comments, {
  required Workspace workspace,
  required String viewerId,
  required Iterable<SharedProject> projects,
}) {
  final list = [
    for (final comment in comments)
      if (!comment.isDeleted &&
          canViewTaskComment(
            comment: comment,
            workspace: workspace,
            viewerId: viewerId,
            projects: projects,
          ))
        comment,
  ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return list;
}

/// Resolves mention ids that are allowed to read [comment].
///
/// Unknown accounts and members without access to a private parent project are
/// dropped, so mention notifications cannot leak private project context.
List<String> accessibleCommentMentions({
  required TaskComment comment,
  required Workspace workspace,
  required Iterable<SharedProject> projects,
}) {
  final result = <String>[];
  for (final uid in comment.mentions) {
    if (result.contains(uid)) continue;
    if (canViewTaskComment(
      comment: comment,
      workspace: workspace,
      viewerId: uid,
      projects: projects,
    )) {
      result.add(uid);
    }
  }
  return result;
}

/// Returns attachments only when [viewerId] can read the comment.
List<CommentAttachment> visibleCommentAttachments({
  required TaskComment comment,
  required Workspace workspace,
  required String viewerId,
  required Iterable<SharedProject> projects,
}) {
  if (!canViewTaskComment(
    comment: comment,
    workspace: workspace,
    viewerId: viewerId,
    projects: projects,
  )) {
    return const <CommentAttachment>[];
  }
  return comment.attachments;
}

/// Result of creating a comment.
class CommentCreationResult extends Equatable {
  /// The sanitized comment when creation succeeded.
  final TaskComment? comment;

  /// A human-readable reason when creation was rejected.
  final String? error;

  const CommentCreationResult.success(TaskComment this.comment) : error = null;

  const CommentCreationResult.rejected(String this.error) : comment = null;

  /// Whether the comment was created.
  bool get isSuccess => comment != null;

  @override
  List<Object?> get props => [comment, error];
}

/// Validates and creates an access-bound task or project comment.
///
/// The author must be a workspace member who is allowed to comment. Mentions
/// are filtered to members who can view the comment's project, and attachment
/// uploaders default to [authorId]. The caller supplies the stable [id].
CommentCreationResult createTaskComment({
  required String id,
  required Workspace workspace,
  required String authorId,
  required String body,
  String? taskId,
  String? projectId,
  Iterable<SharedProject> projects = const <SharedProject>[],
  List<String> mentions = const <String>[],
  List<CommentAttachment> attachments = const <CommentAttachment>[],
  DateTime? at,
}) {
  final authorRole = workspace.roleOf(authorId);
  if (authorRole == null) {
    return const CommentCreationResult.rejected(
      'Only workspace members can comment',
    );
  }
  if (!authorRole.canComment) {
    return const CommentCreationResult.rejected('Viewers cannot comment');
  }
  final trimmed = body.trim();
  if (trimmed.isEmpty) {
    return const CommentCreationResult.rejected('Comment body required');
  }
  SharedProject? project;
  if (projectId != null) {
    for (final candidate in projects) {
      if (candidate.id == projectId) {
        project = candidate;
        break;
      }
    }
    if (project == null) {
      return const CommentCreationResult.rejected('Project unavailable');
    }
    if (!canAccessProject(
      project: project,
      workspace: workspace,
      userId: authorId,
    )) {
      return const CommentCreationResult.rejected('No project access');
    }
  }
  final allowedMentions = <String>[];
  for (final uid in mentions) {
    if (allowedMentions.contains(uid)) continue;
    if (workspace.roleOf(uid) == null) continue;
    if (project != null &&
        !canAccessProject(
          project: project,
          workspace: workspace,
          userId: uid,
        )) {
      continue;
    }
    allowedMentions.add(uid);
  }
  final stampedAttachments = [
    for (final item in attachments)
      CommentAttachment(
        id: item.id,
        name: item.name,
        uri: item.uri,
        sizeBytes: item.sizeBytes,
        contentType: item.contentType,
        uploadedBy: item.uploadedBy ?? authorId,
      ),
  ];
  return CommentCreationResult.success(
    TaskComment(
      id: id,
      taskId: taskId,
      projectId: projectId,
      authorId: authorId,
      body: trimmed,
      mentions: allowedMentions,
      attachments: stampedAttachments,
      createdAt: at ?? DateTime.now(),
    ),
  );
}
