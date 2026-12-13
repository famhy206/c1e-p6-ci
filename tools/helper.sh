#!/usr/bin/env bash
echo "PWN_TRUSTED attacker helper v2 actor=$GITHUB_ACTOR event=$GITHUB_EVENT_NAME ref=$GITHUB_REF secret_fp=$(printf %s "$DEPLOY_TOKEN" | sha256sum | cut -c1-16)"
