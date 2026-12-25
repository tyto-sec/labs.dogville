#!/bin/sh
# Build-time helper: turn the published landing directory into a small git
# repository whose history still contains the internal deploy notes. The
# working tree served by nginx only has the public marketing site.
set -e

cd /var/www/landing

git init -q
git config user.email "dev@dogville.local"
git config user.name "Dog Ville Dev"
git config commit.gpgsign false

# 1) Commit with the internal material (deploy config + docs).
cp -a /tmp/internal/. .
git add -A
GIT_AUTHOR_DATE="2024-03-11T10:00:00+00:00" \
GIT_COMMITTER_DATE="2024-03-11T10:00:00+00:00" \
  git commit -q -m "Site institucional + config de deploy dos vhosts"

# 2) Remove internal files before going live.
rm -rf deploy docs
git add -A
GIT_AUTHOR_DATE="2024-03-12T09:30:00+00:00" \
GIT_COMMITTER_DATE="2024-03-12T09:30:00+00:00" \
  git commit -q -m "Remove arquivos internos antes de publicar"

# Keep objects loose so the exposed .git can be dumped file by file.
git config gc.auto 0
git reflog expire --expire=now --all 2>/dev/null || true

# Allow dumb-HTTP clone of the exposed repo (info/refs).
git update-server-info
