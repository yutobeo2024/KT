# Issue tracker: GitHub

Issues and PRDs for this repo live as GitHub issues at https://github.com/yutobeo2024/KT. Use the `gh` CLI for all operations.

## Prerequisites (CHƯA hoàn tất lúc setup — cần xử lý trước khi dùng)

1. **Cài `gh` CLI** — https://cli.github.com/ → sau đó `gh auth login`.
2. **Init git local + link remote:**
   ```bash
   git init
   git remote add origin https://github.com/yutobeo2024/KT.git
   git fetch origin
   # Nếu remote đã có content: git pull --rebase origin main
   # Nếu remote rỗng: git add . && git commit -m "initial" && git push -u origin main
   ```
3. **(Tùy chọn) Tạo trước 5 triage labels** trên GitHub (xem `triage-labels.md`). Nếu không, skill `triage` sẽ tự tạo khi gặp issue đầu tiên.

## Conventions

- **Create an issue**: `gh issue create --title "..." --body "..."`. Use a heredoc for multi-line bodies.
- **Read an issue**: `gh issue view <number> --comments`, filtering comments by `jq` and also fetching labels.
- **List issues**: `gh issue list --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments: [.comments[].body]}]'` with appropriate `--label` and `--state` filters.
- **Comment on an issue**: `gh issue comment <number> --body "..."`
- **Apply / remove labels**: `gh issue edit <number> --add-label "..."` / `--remove-label "..."`
- **Close**: `gh issue close <number> --comment "..."`

Infer the repo from `git remote -v` — `gh` does this automatically when run inside a clone.

## When a skill says "publish to the issue tracker"

Create a GitHub issue.

## When a skill says "fetch the relevant ticket"

Run `gh issue view <number> --comments`.
