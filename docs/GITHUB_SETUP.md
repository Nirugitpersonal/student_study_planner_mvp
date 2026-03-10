# GitHub Setup (First Publish)

## 1) Initialize local git repository
From project root:
- `git init`
- `git add .`
- `git commit -m "Initial commit"`

## 2) Create remote repository on GitHub
Option A (Web):
1. Go to https://github.com/new
2. Repository name: `student_study_planner_mvp`
3. Keep it empty (do not add README/.gitignore/license)
4. Create repository

Option B (GitHub CLI):
- `gh repo create student_study_planner_mvp --private --source=. --remote=origin --push`

## 3) Connect local repo and push (if created via web)
- `git branch -M main`
- `git remote add origin https://github.com/<your-username>/student_study_planner_mvp.git`
- `git push -u origin main`

## 4) Recommended repository settings
- Enable branch protection on `main`
- Require pull request for merges (for team use)
- Enable Dependabot security updates
- Add Secrets if CI/CD is configured

## 5) Do not commit
- Local machine absolute paths
- Secrets/private keys
- Generated build outputs
