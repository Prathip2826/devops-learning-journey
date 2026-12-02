#!/usr/bin/env bash
# =============================================================================
# git_practice_lab.sh - Creates a sandbox repo and walks through real Git workflows
# Usage  : ./git_practice_lab.sh [lab_dir]      (default: /tmp/git-lab)
# Covers : branching, merge (fast-forward & 3-way), merge conflict, rebase,
#          stash, cherry-pick, revert, reset, tags, reflog recovery
# Safe   : works only inside the lab folder, never touches your real repos
# =============================================================================
set -euo pipefail

LAB=${1:-/tmp/git-lab}
BLUE="\e[34m"; GREEN="\e[32m"; RESET="\e[0m"
step() { echo -e "\n${BLUE}### $*${RESET}"; }
run()  { echo -e "${GREEN}\$ $*${RESET}"; eval "$@"; }

rm -rf "$LAB" && mkdir -p "$LAB" && cd "$LAB"

step "1. Init repo and first commit"
run git init -q -b main
run git config user.name "'Lab User'"
run git config user.email "lab@example.com"
echo "# Demo App" > README.md
printf 'port=8080\nenv=dev\n' > app.conf
run git add .
run git commit -q -m "'feat: initial commit'"

step "2. Feature branch + fast-forward merge"
run git switch -q -c feature/login
echo "login page" > login.html
run git add login.html
run git commit -q -m "'feat: add login page'"
run git switch -q main
run git merge -q feature/login
run git log --oneline

step "3. Three-way merge (both branches changed)"
run git switch -q -c feature/logging
echo "log_level=info" >> app.conf
run git commit -qam "'feat: add log level'"
run git switch -q main
echo "Setup: run ./start.sh" >> README.md
run git commit -qam "'docs: setup steps'"
run git merge -q --no-edit feature/logging
run git log --oneline --graph --all

step "4. Merge CONFLICT and how to resolve it"
run git switch -q -c hotfix/port
sed -i 's/port=8080/port=9090/' app.conf
run git commit -qam "'fix: change port to 9090'"
run git switch -q main
sed -i 's/port=8080/port=3000/' app.conf
run git commit -qam "'fix: change port to 3000'"
echo "Merging hotfix/port into main (this will conflict)..."
git merge hotfix/port || true
run cat app.conf
echo "Resolving: keep port=9090 and remove conflict markers"
printf 'port=9090\nenv=dev\nlog_level=info\n' > app.conf
run git add app.conf
run git commit -q -m "'merge: resolve port conflict'"

step "5. Rebase a branch on top of main"
run git switch -q -c feature/api HEAD~2
echo "api v1" > api.txt
run git add api.txt
run git commit -q -m "'feat: add api'"
run git rebase -q main
run git log --oneline -3

step "6. Stash unfinished work"
echo "WIP change" >> api.txt
run git stash push -m "'half-done api work'"
run git status -s
run git stash list
run git stash pop
run git checkout -- api.txt

step "7. Cherry-pick one commit into main"
run git switch -q main
run git cherry-pick feature/api
run git log --oneline -2

step "8. Revert a bad commit (safe for shared branches)"
echo "bug" > bug.txt
run git add bug.txt
run git commit -q -m "'feat: buggy change'"
run git revert --no-edit HEAD
run git log --oneline -3

step "9. Reset (local history only) + reflog recovery"
echo "temp" > temp.txt
run git add temp.txt
run git commit -q -m "'chore: temp commit'"
run git reset --hard HEAD~1
echo "Oops! Recovering with reflog..."
run git reflog -3
run git reset --hard 'HEAD@{1}'
run git log --oneline -2

step "10. Tag a release"
run git tag -a v1.0.0 -m "'First release'"
run git tag -n

step "Final history"
run git log --oneline --graph --all --decorate
echo -e "\nLab finished. Explore it yourself: cd $LAB"
