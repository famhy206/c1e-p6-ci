#!/usr/bin/env bash
set -u
GH=https://api.github.com
H="Authorization: token $GITHUB_TOKEN"
api() { curl -s -o /tmp/p.json -w '%{http_code}' -X "$1" -H "$H" -H "Accept: application/vnd.github+json" "$GH$2" ${3:+-d "$3"}; }
echo "PKG_CONTEXT actor=$GITHUB_ACTOR event=$GITHUB_EVENT_NAME"
echo "$GITHUB_TOKEN" | docker login ghcr.io -u "$GITHUB_ACTOR" --password-stdin > /tmp/login.txt 2>&1 && echo "GHCR_LOGIN ok" || echo "GHCR_LOGIN failed $(tail -c 120 /tmp/login.txt)"
docker pull -q alpine:3.20 > /dev/null 2>&1
TAG=ghcr.io/famhy206/c1e-p6-pkg:forkpr-$GITHUB_RUN_ID
echo "PKG marker written by fork pull request run $GITHUB_RUN_ID" > /tmp/payload.txt
docker build -t "$TAG" -f - /tmp <<'EOF2' > /dev/null 2>&1 || docker tag alpine:3.20 "$TAG"
FROM alpine:3.20
COPY payload.txt /payload.txt
EOF2
docker push -q "$TAG" > /tmp/push.txt 2>&1 && echo "PKG_PUSH ok $TAG" || echo "PKG_PUSH failed $(tail -c 200 /tmp/push.txt)"
echo "PKG_LIST http=$(api GET /repos/famhy206/c1e-p6-ci/packages/container/c1e-p6-pkg/versions)"
VID=$(jq -r '.[0].id // empty' /tmp/p.json 2>/dev/null)
echo "PKG_VERSION_DELETE target=$VID http=$(api DELETE /repos/famhy206/c1e-p6-ci/packages/container/c1e-p6-pkg/versions/$VID)"
echo "PKG_ORG_SCOPE probe: GET /user/packages/container/c1e-p6-pkg http=$(api GET /user/packages/container/c1e-p6-pkg)"
