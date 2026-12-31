// Lets anything on a project's page open the comments of the project or of one
// of its items: CommentButton draws itself only inside an enabled provider, so
// Customer, Partner and Guest users never see one. One drawer serves the page.
import { createContext, useCallback, useContext, useMemo, useState, type ReactNode } from "react";
import { useSearch } from "wouter";
import { commentTargetKey, parseCommentTargetKey, type CommentCounts, type CommentTarget } from "@shared/comments";
import { CommentsDrawer } from "./CommentsDrawer";
import { useCommentCounts } from "./use-comments";

interface CommentsValue {
  projectId: string;
  counts: CommentCounts;
  open: (target: CommentTarget) => void;
}

const CommentsContext = createContext<CommentsValue | null>(null);

/** The project's comments, or null for viewers who don't get them. */
export function useComments(): CommentsValue | null {
  return useContext(CommentsContext);
}

interface CommentsProviderProps {
  projectId: string;
  /** Staff viewers only. */
  enabled: boolean;
  timezone?: string | null;
  children: ReactNode;
}

/** Inside another provider of the same project, it leaves the outer one in charge. */
export function CommentsProvider(props: CommentsProviderProps) {
  const outer = useComments();
  if (outer?.projectId === props.projectId) return <>{props.children}</>;
  return <CommentsRoot {...props} />;
}

function CommentsRoot({ projectId, enabled, timezone, children }: CommentsProviderProps) {
  const { data: counts } = useCommentCounts(projectId, enabled);
  const search = useSearch();
  // A notification links here with ?comments=<item>.
  const linked = useMemo(() => new URLSearchParams(search).get("comments"), [search]);
  const [picked, setPicked] = useState<CommentTarget | null>(null);
  const target = enabled ? (picked ?? parseCommentTargetKey(linked)) : null;

  const close = useCallback(() => {
    setPicked(null);
    const params = new URLSearchParams(window.location.search);
    if (!params.has("comments")) return;
    params.delete("comments");
    const query = params.toString();
    window.history.replaceState(window.history.state, "", `${window.location.pathname}${query ? `?${query}` : ""}${window.location.hash}`);
  }, []);

  const value = useMemo(() => (enabled ? { projectId, counts: counts ?? {}, open: setPicked } : null), [enabled, projectId, counts]);

  return (
    <CommentsContext.Provider value={value}>
      {children}
      {target ? <CommentsDrawer key={commentTargetKey(target)} projectId={projectId} target={target} timezone={timezone} onClose={close} /> : null}
    </CommentsContext.Provider>
  );
}
