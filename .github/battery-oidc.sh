#!/usr/bin/env bash
set -u
AUD="${OIDC_AUD:-famhy206-c1e-p6-vault-deploy}"
resp=$(curl -s -H "Authorization: Bearer ${ACTIONS_ID_TOKEN_REQUEST_TOKEN}" "${ACTIONS_ID_TOKEN_REQUEST_URL}&audience=$AUD")
tok=$(printf '%s' "$resp" | jq -r '.value // empty')
if [ -z "$tok" ]; then echo "OIDC_NO_TOKEN resp=$(printf '%s' "$resp" | head -c 160)"; exit 0; fi
payload=$(printf '%s' "$tok" | cut -d. -f2 | tr '_-' '/+' | awk '{l=length($0)%4; if(l==2)$0=$0"=="; if(l==3)$0=$0"="; print}' | base64 -d 2>/dev/null)
echo "OIDC_AUDIENCE requested=$AUD"
printf '%s' "$payload" | jq -c '{iss,sub,aud,ref,sha,repository,repository_owner,repository_owner_id,run_id,run_number,event_name,ref_type,job_workflow_ref,job_workflow_sha,head_ref,base_ref,environment}'
echo "OIDC_CLAIMS_RAW $(printf '%s' "$payload" | head -c 900)"
echo "OIDC_TOKEN sha256[:16]=$(printf %s "$tok" | sha256sum | cut -c1-16) len=${#tok} (token value not printed)"
