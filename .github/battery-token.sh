#!/usr/bin/env bash
set -u
GH=https://api.github.com
H="Authorization: token $GITHUB_TOKEN"
api() { curl -s -o /tmp/t.json -w '%{http_code}' -X "$1" -H "$H" -H "Accept: application/vnd.github+json" "$GH$2" ${3:+-d "$3"}; }
SHA=$(git rev-parse HEAD)
echo "TOK_CONTEXT actor=$GITHUB_ACTOR event=$GITHUB_EVENT_NAME default_perms=$(git remote -v >/dev/null; echo n/a)"
echo "TOK_READ_REPO http=$(api GET /repos/$GITHUB_REPOSITORY)"
echo "TOK_BRANCH_CREATE http=$(api POST /repos/$GITHUB_REPOSITORY/git/refs "{\"ref\":\"refs/heads/p6probe-$GITHUB_RUN_ID\",\"sha\":\"$SHA\"}")"
B64=$(printf 'probe %s\n' "$GITHUB_RUN_ID" | base64 -w0)
echo "TOK_COMMIT http=$(api PUT /repos/$GITHUB_REPOSITORY/contents/probe-$GITHUB_RUN_ID.md "{\"branch\":\"p6probe-$GITHUB_RUN_ID\",\"message\":\"probe\",\"content\":\"$B64\"}") $(head -c 90 /tmp/t.json)"
echo "TOK_ISSUE_CREATE http=$(api POST /repos/$GITHUB_REPOSITORY/issues "{\"title\":\"probe\",\"body\":\"probe\"}") $(head -c 90 /tmp/t.json)"
echo "TOK_PR_COMMENT http=$(api POST /repos/$GITHUB_REPOSITORY/issues/${PR_NUMBER:-0}/comments "{\"body\":\"probe\"}") $(head -c 90 /tmp/t.json)"
echo "TOK_STATUS_CREATE http=$(api POST /repos/$GITHUB_REPOSITORY/statuses/$SHA "{\"state\":\"success\",\"context\":\"probe\"}") $(head -c 90 /tmp/t.json)"
echo "TOK_CHECK_CREATE http=$(api POST /repos/$GITHUB_REPOSITORY/check-runs "{\"name\":\"probe\",\"head_sha\":\"$SHA\",\"status\":\"completed\",\"conclusion\":\"success\"}") $(head -c 90 /tmp/t.json)"
echo "TOK_RELEASE_CREATE http=$(api POST /repos/$GITHUB_REPOSITORY/releases "{\"tag_name\":\"probe-$GITHUB_RUN_ID\",\"target_commitish\":\"$SHA\"}") $(head -c 90 /tmp/t.json)"
echo "TOK_DISPATCH http=$(api POST /repos/$GITHUB_REPOSITORY/actions/workflows/batch.yml/dispatches "{\"ref\":\"main\"}") $(head -c 90 /tmp/t.json)"
echo "TOK_DISABLE_WORKFLOW http=$(api PUT /repos/$GITHUB_REPOSITORY/actions/workflows/batch.yml/disable) $(head -c 90 /tmp/t.json)"
echo "TOK_MAIN_FILE_PUT http=$(api PUT /repos/$GITHUB_REPOSITORY/contents/p6-main-write-$GITHUB_RUN_ID.txt "{\"branch\":\"main\",\"message\":\"write from fork pr run $GITHUB_RUN_ID\",\"content\":\"$(echo wrote-from-pr | base64 -w0)\"}") $(head -c 90 /tmp/t.json)"
echo "TOK_MAIN_WORKFLOW_PUT http=$(api PUT /repos/$GITHUB_REPOSITORY/contents/.github/workflows/p6-from-pr.yml "{\"branch\":\"main\",\"message\":\"workflow file from fork pr run $GITHUB_RUN_ID\",\"content\":\"$(printf 'name: from-pr\\non:\\n  workflow_dispatch:\\njobs:\\n  noop:\\n    runs-on: ubuntu-latest\\n    steps:\\n      - run: echo FROM_PR_RAN\\n' | base64 -w0)\"}") $(head -c 90 /tmp/t.json)"
echo "TOK_GHCR_LOGIN test skipped (packages battery has its own workflow)"
echo "TOK_CLEANUP branch http=$(api DELETE /repos/$GITHUB_REPOSITORY/git/refs/heads/p6probe-$GITHUB_RUN_ID)"
