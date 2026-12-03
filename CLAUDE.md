# CLAUDE.md

@AGENTS.md

## Claude Code 固有

- 共通の行動原則・ルーティングは上記 AGENTS.md が正本。このファイルには Claude Code 固有のことだけを書く
- Skill は Codex 等と共有するため .claude/skills/ ではなくリポジトリ直下の .agents/skills/ に置いている。.claude/skills は .agents/skills へのシンボリックリンク
- git push・git reset --hard などは、.agents/hooks/block-dangerous-git.sh が止める（.claude/settings.json の PreToolUse に登録）。止められたら、そのコマンドはユーザーに頼む
