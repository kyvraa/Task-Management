import 'package:injectable/injectable.dart';
import 'package:task_management/core/utils/usecase.dart';
import 'package:task_management/domain/entities/workspace/collaboration_snapshot.dart';
import 'package:task_management/domain/entities/workspace/shared_project.dart';
import 'package:task_management/domain/entities/workspace/task_comment.dart';
import 'package:task_management/domain/entities/workspace/workspace.dart';
import 'package:task_management/domain/entities/workspace/workspace_history.dart';
import 'package:task_management/domain/repositories/workspace/collaboration_repository.dart';

/// Parameters for adding an access-bound comment.
typedef AddCommentParams = ({
  Workspace workspace,
  String authorId,
  String body,
  String? id,
  String? taskId,
  String? projectId,
  Iterable<SharedProject> projects,
  List<String> mentions,
  List<CommentAttachment> attachments,
  DateTime? at,
});

/// Validates, stores and records a comment; rejected comments write nothing.
@singleton
class AddTaskCommentUsecase
    implements Usecase<CommentCreationResult, AddCommentParams> {
  final CollaborationRepository _repository;
  const AddTaskCommentUsecase(this._repository);

  @override
  Future<CommentCreationResult> call({AddCommentParams? params}) async {
    final p = params!;
    final moment = p.at ?? DateTime.now();
    final result = createTaskComment(
      id: p.id ?? 'comment_${moment.microsecondsSinceEpoch}_${p.authorId}',
      workspace: p.workspace,
      authorId: p.authorId,
      body: p.body,
      taskId: p.taskId,
      projectId: p.projectId,
      projects: p.projects,
      mentions: p.mentions,
      attachments: p.attachments,
      at: moment,
    );
    if (!result.isSuccess) return result;
    final comment = result.comment!;
    await _repository.saveComment(comment);
    await _repository.appendHistory(
      recordCollaborationHistory(
        id: 'history_${comment.id}_added',
        action: CollaborationAction.commentAdded,
        actorId: p.authorId,
        targetId: comment.id,
        projectId: comment.projectId,
        taskId: comment.taskId,
        summary: 'Comment added',
        at: moment,
      ),
    );
    return result;
  }
}
