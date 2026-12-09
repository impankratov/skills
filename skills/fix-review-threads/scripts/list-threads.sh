#!/usr/bin/env bash
# list-threads.sh [MR/PR number | MR/PR URL] — dump unresolved review threads.
# No argument: open MR/PR of the current branch. Forge (GitLab/GitHub) is taken
# from the URL argument, else from the git remote of the repo at CWD. Read-only.
set -euo pipefail

command -v jq >/dev/null || { echo "error: jq not found" >&2; exit 1; }

input="${1:-}"
remote="$(git remote get-url origin 2>/dev/null || true)"

list_gitlab() {
    local iid="$1"
    local web_url me head
    web_url="$(glab api "projects/:id/merge_requests/$iid" | jq -r '.web_url')"
    me="$(glab api user | jq -r '.username')"
    head="$(git rev-parse HEAD)"

    glab api "projects/:id/merge_requests/$iid/discussions?per_page=100" | jq -r \
    --arg url "$web_url" --arg me "$me" --arg head "$head" '
        def line_of(p): p.new_line // p.old_line;
        def file_of($pos):
            if $pos == null then "-"
            elif $pos.line_range != null then
                (line_of($pos.line_range.start)) as $s
                | (line_of($pos.line_range.end)) as $e
                | "\($pos.new_path // $pos.old_path):" + (if $s == $e then "\($s)" else "\($s)-\($e)" end)
            else "\($pos.new_path // $pos.old_path):\(line_of($pos))"
            end;
        def indent: split("\n") | map("    " + .) | join("\n");

        [ .[]
            | select(.notes[0].resolvable == true)
            | select(.notes[0].resolved == false)
            | select(.notes[0].system == false)
        ]
        | sort_by(.notes[0].created_at)[]
        | . as $d
        | .notes[0] as $first
        | .notes[-1] as $last
        | ($first.position) as $pos
        | "### \($d.id)\n"
          + "- url: \($url)#note_\($first.id)\n"
          + "- file: \(file_of($pos))\n"
          + "- author: @\($first.author.username) · \($first.created_at[0:10])\n"
          + "- last: @\($last.author.username)\(if $last.author.username == $me then " (me)" else "" end) · \($last.created_at[0:10])\n"
          + "- stale-position: \(if $pos != null and $pos.head_sha != $head then "yes" else "no" end)\n"
          + "- first-note: |\n\($first.body | indent)\n"
          + (if $last.id != $first.id then "- last-note: |\n\($last.body | indent)\n" else "" end)
    '
}

list_github() {
    local owner="$1" repo="$2" number="$3"
    local me
    me="$(gh api user -q '.login')"

    gh api graphql --paginate \
    -F owner="$owner" -F repo="$repo" -F number="$number" -f query='
        query($owner: String!, $repo: String!, $number: Int!, $cursor: String) {
            repository(owner: $owner, name: $repo) {
                pullRequest(number: $number) {
                    reviewThreads(first: 100, after: $cursor) {
                        pageInfo { hasNextPage endCursor }
                        nodes {
                            id
                            isResolved
                            isOutdated
                            path
                            line
                            startLine
                            originalLine
                            originalStartLine
                            comments(first: 50) {
                                nodes { databaseId body createdAt author { login } url }
                            }
                        }
                    }
                }
            }
        }' | jq -rs --arg me "$me" '
        def ptr($t):
            if $t.line == null and $t.originalLine == null then "-"
            elif $t.startLine != null then "\($t.path):\($t.startLine)-\($t.line)"
            elif $t.line != null then "\($t.path):\($t.line)"
            elif $t.originalStartLine != null then "\($t.path):\($t.originalStartLine)-\($t.originalLine)"
            else "\($t.path):\($t.originalLine)"
            end;
        def indent: split("\n") | map("    " + .) | join("\n");

        [ .[].data.repository.pullRequest.reviewThreads.nodes[]
            | select(.isResolved == false)
        ]
        | sort_by(.comments.nodes[0].createdAt)[]
        | . as $t
        | .comments.nodes[0] as $first
        | .comments.nodes[-1] as $last
        | "### \($t.id)\n"
          + "- comment-id: \($first.databaseId)\n"
          + "- url: \($first.url)\n"
          + "- file: \(ptr($t))\n"
          + "- author: @\($first.author.login) · \($first.createdAt[0:10])\n"
          + "- last: @\($last.author.login)\(if $last.author.login == $me then " (me)" else "" end) · \($last.createdAt[0:10])\n"
          + "- stale-position: \(if $t.isOutdated then "yes" else "no" end)\n"
          + "- first-note: |\n\($first.body | indent)\n"
          + (if $last.databaseId != $first.databaseId then "- last-note: |\n\($last.body | indent)\n" else "" end)
    '
}

# --- resolve forge + target -------------------------------------------------

if [[ "$input" =~ github\.com/([^/]+)/([^/]+)/pull/([0-9]+) ]]; then
    command -v gh >/dev/null || { echo "error: gh not found" >&2; exit 1; }
    list_github "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}" "${BASH_REMATCH[3]}"
elif [[ "$input" =~ /merge_requests/([0-9]+) ]]; then
    command -v glab >/dev/null || { echo "error: glab not found" >&2; exit 1; }
    list_gitlab "${BASH_REMATCH[1]}"
elif [[ "$remote" == *github.com* ]]; then
    command -v gh >/dev/null || { echo "error: gh not found" >&2; exit 1; }
    if [[ "$input" =~ ^[0-9]+$ ]]; then
        number="$input"
    elif [[ -z "$input" ]]; then
        number="$(gh pr view --json number -q '.number')"
    else
        echo "error: unrecognized ref: $input" >&2
        exit 1
    fi
    owner_repo="$(gh repo view --json nameWithOwner -q '.nameWithOwner')"
    list_github "${owner_repo%/*}" "${owner_repo#*/}" "$number"
elif [[ -n "$remote" ]]; then
    command -v glab >/dev/null || { echo "error: glab not found" >&2; exit 1; }
    if [[ "$input" =~ ^[0-9]+$ ]]; then
        iid="$input"
    elif [[ -z "$input" ]]; then
        branch="$(git branch --show-current)"
        iid="$(glab api "projects/:id/merge_requests?source_branch=$branch&state=opened" | jq -r '.[0].iid // empty')"
        [[ -n "$iid" ]] || { echo "error: no open MR for branch $branch" >&2; exit 1; }
    else
        echo "error: unrecognized ref: $input" >&2
        exit 1
    fi
    list_gitlab "$iid"
else
    echo "error: no git remote to detect forge from; pass a full MR/PR URL" >&2
    exit 1
fi

