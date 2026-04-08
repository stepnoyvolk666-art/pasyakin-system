#!/bin/bash
# Push to GitLab and show pipeline URL

set -e

GITLAB_PROJECT="youdo3/payakin-system"
GITLAB_URL="https://gitlab.com"
BRANCH="${1:-master}"

echo "🚀 Pushing to ${BRANCH}..."
git push gitlab "${BRANCH}"

echo ""
echo "📊 Pipeline: ${GITLAB_URL}/${GITLAB_PROJECT}/-/pipelines"
echo ""

# Try to get latest pipeline URL via API (if GITLAB_TOKEN is set)
if [ -n "$GITLAB_TOKEN" ]; then
  PROJECT_ID=$(curl -s --header "PRIVATE-TOKEN: ${GITLAB_TOKEN}" \
    "${GITLAB_URL}/api/v4/projects?search=payakin-system" | jq -r '.[0].id')
  
  if [ -n "$PROJECT_ID" ]; then
    PIPELINE_ID=$(curl -s --header "PRIVATE-TOKEN: ${GITLAB_TOKEN}" \
      "${GITLAB_URL}/api/v4/projects/${PROJECT_ID}/pipelines?ref=${BRANCH}&per_page=1" | jq -r '.[0].id')
    
    if [ -n "$PIPELINE_ID" ] && [ "$PIPELINE_ID" != "null" ]; then
      echo "🔗 ${GITLAB_URL}/${GITLAB_PROJECT}/-/pipelines/${PIPELINE_ID}"
    fi
  fi
fi
