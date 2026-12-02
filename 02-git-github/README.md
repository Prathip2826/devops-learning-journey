<div align="center">

# 🔀 Git & GitHub for DevOps

**Version control workflows, branching strategies, Git hooks and GitHub collaboration**

![Git](https://img.shields.io/badge/Git-F05032?logo=git&logoColor=white)
![GitHub](https://img.shields.io/badge/GitHub-181717?logo=github&logoColor=white)
![Bash](https://img.shields.io/badge/Hooks-Bash-4EAA25?logo=gnubash&logoColor=white)
![Status](https://img.shields.io/badge/Status-Completed-success)

</div>

---

## 📑 Table of Contents
1. [Why Git for DevOps](#-why-git-for-devops)
2. [Folder Structure](#-folder-structure)
3. [Setup & Authentication](#-setup--authentication)
4. [Git Internals: The 3 Areas](#-git-internals-the-3-areas)
5. [Command Reference](#-command-reference)
6. [Branching Strategies](#-branching-strategies)
7. [Practice Lab Script](#-practice-lab-script)
8. [Git Hooks: Shift-Left Security](#-git-hooks-shift-left-security)
9. [GitHub Collaboration Workflow](#-github-collaboration-workflow)
10. [Real-World Scenarios](#-real-world-scenarios)
11. [Screenshots](#-screenshots)
12. [Key Learnings](#-key-learnings)

---

## 💡 Why Git for DevOps
Everything in DevOps lives in Git: application code, Dockerfiles, CI/CD pipelines, Terraform and Kubernetes manifests. Git is the **single source of truth** and the trigger for automation (push → pipeline → deploy). This approach is called **GitOps**.

---

## 📁 Folder Structure
```
02-git-github/
├── README.md
├── gitconfig-aliases           # Productivity aliases (git lg, git undo, ...)
├── scripts/
│   └── git_practice_lab.sh     # Sandbox: merge, conflict, rebase, stash, revert, reflog
├── hooks/
│   ├── pre-commit              # Blocks secrets (AWS keys, tokens, .env) and large files
│   └── commit-msg              # Enforces Conventional Commits
└── screenshots/
```

---

## 🔐 Setup & Authentication
```bash
git config --global user.name "Prathip"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
git config --global core.autocrlf input        # avoid Windows/Linux line-ending issues

ssh-keygen -t ed25519 -C "you@example.com"     # create SSH key
cat ~/.ssh/id_ed25519.pub                      # add to GitHub → Settings → SSH keys
ssh -T git@github.com                          # "Hi <user>! You've successfully authenticated"
git config --list --show-origin                # verify config
```
✅ Configured SSH on **both Windows (PowerShell) and Ubuntu (WSL)**.

---

## 🧠 Git Internals: The 3 Areas
```
 Working Directory  ──git add──▶  Staging Area  ──git commit──▶  Local Repo  ──git push──▶  GitHub
        ▲                                                            │
        └──────────────────── git restore / checkout ◀───────────────┘
                                                git pull / fetch ◀── GitHub
```
| Area | Meaning |
|------|---------|
| Working directory | Files you are editing |
| Staging area (index) | Changes selected for the next commit |
| Local repository | Commit history in `.git/` |
| Remote | Shared copy on GitHub |

---

## 📘 Command Reference

### Basics
| Command | What it does |
|---------|--------------|
| `git init` / `git clone <url>` | Start / copy a repo |
| `git status -sb` | Short status with branch |
| `git add -p` | Stage changes piece by piece (interactive) |
| `git commit -m "feat: ..."` | Commit with message |
| `git commit --amend --no-edit` | Add to the last commit (before pushing) |
| `git push -u origin <branch>` | Push and set upstream |
| `git pull --rebase` | Pull without creating merge commits |
| `git fetch --prune` | Update remote refs, remove deleted branches |

### Branching & Merging
| Command | What it does |
|---------|--------------|
| `git switch -c feature/x` | Create and switch to a branch |
| `git branch -vv` | Branches with tracking info |
| `git merge feature/x` | Merge (fast-forward or 3-way) |
| `git merge --no-ff feature/x` | Always create a merge commit |
| `git rebase main` | Replay your commits on top of main |
| `git cherry-pick <sha>` | Copy one commit to the current branch |
| `git branch -d feature/x` | Delete a merged branch |
| `git push origin --delete feature/x` | Delete a remote branch |

### Inspecting History
| Command | What it does |
|---------|--------------|
| `git log --oneline --graph --all` | Visual history |
| `git log -p -- file` | Full change history of one file |
| `git log --author="Prathip" --since="1 week ago"` | Filter commits |
| `git diff` / `git diff --staged` | Unstaged / staged changes |
| `git diff main..feature/x` | Compare branches |
| `git show <sha>` | Details of a commit |
| `git blame file` | Who changed each line |
| `git bisect start/good/bad` | Binary-search the commit that introduced a bug |

### Undoing Things
| Situation | Command |
|-----------|---------|
| Discard local changes in a file | `git restore file` |
| Unstage a file | `git restore --staged file` |
| Undo last commit, keep changes | `git reset --soft HEAD~1` |
| Throw away last commit completely | `git reset --hard HEAD~1` |
| Undo a commit that's already pushed | `git revert <sha>` |
| Recover "lost" commits | `git reflog` → `git reset --hard HEAD@{n}` |
| Save work temporarily | `git stash push -m "msg"` → `git stash pop` |

> ⚠️ **reset vs revert:** `reset` rewrites history (local only). `revert` adds a new commit that undoes changes (safe on shared branches).

### Tags & Releases
```bash
git tag -a v1.0.0 -m "First release"   # annotated tag
git push origin v1.0.0                 # push one tag
git push origin --tags                 # push all tags
git tag -n                             # list with messages
```
Tags follow **Semantic Versioning**: `MAJOR.MINOR.PATCH` (breaking.feature.fix).

### Remotes
```bash
git remote -v
git remote add upstream <original-repo-url>   # for forks
git fetch upstream && git rebase upstream/main # sync fork with original
```

---

## 🌳 Branching Strategies

| Strategy | How it works | Used when |
|----------|--------------|-----------|
| **GitHub Flow** | `main` + short-lived feature branches → PR → merge → deploy | Small teams, continuous deployment |
| **GitFlow** | `main`, `develop`, `feature/*`, `release/*`, `hotfix/*` | Scheduled releases, versioned products |
| **Trunk-Based** | Everyone commits to `main` in small pieces, feature flags hide unfinished work | High-velocity DevOps teams |

```
GitFlow
main     ●───────────────●───────────●   (v1.0, v1.1)
          \             / \         /
develop    ●──●──●──●──●   ●──●──●─●
               \    /
feature/x       ●──●
```

**Merge vs Rebase**
| | Merge | Rebase |
|--|-------|--------|
| History | Keeps all branches, adds merge commit | Linear, clean history |
| Safety | Safe on shared branches | Never rebase commits others already pulled |
| Use | Merging PRs into main | Updating your feature branch with main |

---

## 🧪 Practice Lab Script
`scripts/git_practice_lab.sh` builds a sandbox repo in `/tmp/git-lab` and runs **10 real scenarios**, printing every command:

1. Init and first commit
2. Feature branch with fast-forward merge
3. Three-way merge
4. **Merge conflict** and resolution
5. Rebase
6. Stash
7. Cherry-pick
8. Revert
9. Reset and **reflog recovery**
10. Annotated release tag

```bash
cd scripts && chmod +x git_practice_lab.sh
./git_practice_lab.sh
cd /tmp/git-lab && git log --oneline --graph --all
```

---

## 🛡️ Git Hooks: Shift-Left Security
Hooks run automatically on Git events. They catch problems **before** code reaches GitHub.

### `pre-commit`: Secret & Large File Scanner
Rejects the commit if staged files contain:
- AWS access keys, GitHub tokens, private keys, hard-coded passwords
- `.env`, `.pem`, `.key` files
- Files larger than 5 MB

### `commit-msg`: Conventional Commits
Enforces messages like `feat(linux): add backup script` or `fix: correct port`.

```bash
cp hooks/pre-commit hooks/commit-msg .git/hooks/
chmod +x .git/hooks/pre-commit .git/hooks/commit-msg

# Test it
echo "password = test123" > secret.txt
git add secret.txt && git commit -m "feat: test"   # ❌ BLOCKED
git commit -m "added stuff"                         # ❌ invalid message
```

### Productivity Aliases
```bash
git config --global include.path "$(pwd)/gitconfig-aliases"
git lg        # pretty graph
git undo      # undo last commit, keep changes
git cleanup   # delete merged branches
```

---

## 🤝 GitHub Collaboration Workflow
```
Issue → Branch → Commits → Push → Pull Request → Review → CI checks → Merge → Delete branch
```
Practised on this repo:
- ✅ Feature branch → Pull Request → merge
- ✅ Release tags (`v0.1-linux-git`)
- ✅ Branch protection on `main` (require PR before merging)
- ✅ `.gitignore` to keep secrets and build files out

**Branch protection** (Settings → Branches → Add rule for `main`):
- Require a pull request before merging
- Require status checks to pass (CI, added later in the CI/CD module)
- Block force pushes

---

## 🔧 Real-World Scenarios

<details>
<summary><b>🔴 "I committed a secret by mistake"</b></summary>

```bash
# Not pushed yet:
git reset --soft HEAD~1 && git restore --staged .env && echo ".env" >> .gitignore
# Already pushed: ROTATE THE KEY IMMEDIATELY, then clean history (git filter-repo / BFG)
```
</details>

<details>
<summary><b>🔴 "Push rejected: remote has new commits"</b></summary>

```bash
git pull --rebase origin main
# fix conflicts if any → git add . → git rebase --continue
git push
```
</details>

<details>
<summary><b>🔴 "I committed on the wrong branch"</b></summary>

```bash
git switch -c correct-branch      # take the commit with you
git switch main
git reset --hard HEAD~1           # remove it from main (only if not pushed)
```
</details>

<details>
<summary><b>🔴 "I deleted a branch / lost commits"</b></summary>

```bash
git reflog                        # find the commit SHA
git switch -c recovered <sha>
```
</details>

<details>
<summary><b>🔴 "Which commit broke the build?"</b></summary>

```bash
git bisect start
git bisect bad                    # current commit is broken
git bisect good v1.0.0            # this version worked
# test each step, mark good/bad → Git finds the culprit
git bisect reset
```
</details>

---

## 📸 Screenshots

### 1. SSH Authentication
![SSH auth](screenshots/01-ssh-auth.png)

### 2. Practice Lab: Merge Conflict
![Merge conflict](screenshots/02-merge-conflict.png)

### 3. Practice Lab: Final Graph
![Git graph](screenshots/03-git-graph.png)

### 4. Reflog Recovery
![Reflog](screenshots/04-reflog.png)

### 5. Pre-commit Hook Blocking a Secret
![Pre-commit](screenshots/05-pre-commit-block.png)

### 6. Commit-msg Hook
![Commit msg](screenshots/06-commit-msg.png)

### 7. Pull Request on GitHub
![Pull request](screenshots/07-pull-request.png)

### 8. Branch Protection Rule
![Branch protection](screenshots/08-branch-protection.png)

---

## 🎯 Key Learnings
- Small, frequent commits with clear messages make history useful
- Use `revert` on shared branches, `reset` only locally
- `reflog` means almost nothing is truly lost in Git
- Rebase your own branch, merge into shared branches
- Hooks + branch protection stop mistakes before they reach production

---

<div align="center">

⬅️ [Linux](../01-linux/README.md) | [Back to Journey](../README.md) | Next: Docker 🐳 ➡️

</div>
