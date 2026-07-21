#!/bin/bash

echo "⚡ Checking Vercel Ignored Build Step..."

# Compare the current commit against the previous commit for website, vercel.json, package.json, and package-lock.json
git diff --quiet HEAD^ HEAD -- website/ vercel.json package.json package-lock.json
diff_exit_code=$?

if [ $diff_exit_code -eq 0 ]; then
  echo "✓ No changes detected in 'website/' or project configuration. Cancelling Vercel build."
  exit 0
elif [ $diff_exit_code -eq 1 ]; then
  echo "⚡ Changes detected. Proceeding with Vercel build."
  exit 1
else
  echo "⚠️ Git diff command failed (exit code $diff_exit_code). Defaulting to proceed with build."
  exit 1
fi
