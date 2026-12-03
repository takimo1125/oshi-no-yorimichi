#!/bin/bash
# Claude Code の PreToolUse フック。元に戻せない git コマンドを止める（exit 2）。
# 登録は .claude/settings.json。

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command')

# git の呼び出し。git とサブコマンドのあいだのオプション
# （-C <パス>、-c <設定>、--no-pager など）も含めて読む。
GIT='(^|[^A-Za-z0-9_.-])git( +(-C|-c|--git-dir|--work-tree|--namespace) +[^ ]+| +-[^ ]+)*'
# サブコマンドのあとの引数（同じコマンドの中だけ）
ARGS='( +[^;&|]*)?'
# 語の終わり
END='( |$|[;&|)"'\''])'

DANGEROUS_PATTERNS=(
  "$GIT +push$END"
  "$GIT +reset$ARGS --hard$END"
  "$GIT +clean$ARGS (-[a-zA-Z]*f[a-zA-Z]*|--force)$END"
  "$GIT +branch$ARGS -[a-zA-Z]*D[a-zA-Z]*$END"
  "$GIT +checkout$ARGS \\.$END"
  "$GIT +restore$ARGS \\.$END"
  "push --force"
  "reset --hard"
)

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qE -- "$pattern"; then
    echo "BLOCKED: '$COMMAND' matches a dangerous git pattern. The user has prevented you from doing this." >&2
    exit 2
  fi
done

exit 0
