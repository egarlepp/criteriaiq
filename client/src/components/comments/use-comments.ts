// Staff comments of a project: one item's thread, how many each item has, the
// people a comment can mention, and posting and deleting.
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { apiRequest } from "@/lib/queryClient";
import { showErrorToast } from "@/lib/toast-helper";
import {
  commentTargetKey,
  type CommentCounts,
  type CommentInput,
  type CommentPerson,
  type CommentTarget,
  type CommentThreadView,
} from "@shared/comments";

const REFRESH_MS = 30_000;

const commentsKey = (projectId: number) => ["/api/projects", projectId, "comments"] as const;

export function useCommentCounts(projectId: number, enabled: boolean) {
  return useQuery<CommentCounts>({
    queryKey: [...commentsKey(projectId), "counts"],
    queryFn: () => apiRequest("GET", `/api/projects/${projectId}/comments/counts`),
    enabled: enabled && projectId > 0,
  });
}

export function useCommentThread(projectId: number, target: CommentTarget | null) {
  return useQuery<CommentThreadView>({
    queryKey: [...commentsKey(projectId), "thread", target && commentTargetKey(target)],
    queryFn: () => apiRequest("GET", `/api/projects/${projectId}/comments?targetType=${target!.type}&targetId=${target!.id}`),
    enabled: target !== null,
    refetchInterval: REFRESH_MS,
    refetchIntervalInBackground: false,
  });
}

export function useCommentPeople(projectId: number, enabled: boolean) {
  return useQuery<CommentPerson[]>({
    queryKey: [...commentsKey(projectId), "people"],
    queryFn: () => apiRequest("GET", `/api/projects/${projectId}/comments/people`),
    enabled,
    staleTime: 5 * 60_000,
  });
}

export function usePostComment(projectId: number) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (input: CommentInput) => apiRequest("POST", `/api/projects/${projectId}/comments`, input),
    onSuccess: () => void queryClient.invalidateQueries({ queryKey: commentsKey(projectId) }),
    onError: () => showErrorToast("comments.postFailedTitle", "comments.postFailed"),
  });
}

export function useDeleteComment(projectId: number) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (commentId: number) => apiRequest("DELETE", `/api/projects/${projectId}/comments/${commentId}`),
    onSuccess: () => void queryClient.invalidateQueries({ queryKey: commentsKey(projectId) }),
    onError: () => showErrorToast("comments.deleteFailedTitle", "comments.deleteFailed"),
  });
}
