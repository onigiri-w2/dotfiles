# AWS CLI をこのPCにセットアップする
# パッケージは Brewfile を参照。
#
# ~/.aws/config は作らない・リンクしない（理由は shell.zsh の先頭）。
# 新しいマシンでは手で書くか `aws configure sso` で作る。

mkdir -p "$HOME/.aws"

# Claude Code に aws を実行させない（冪等）。
# 鍵の置き場所（sso/cli の cache）も読ませない。~/.aws/config は秘密を含まないので読める。
# ~/.claude/settings.json 実体は手動管理なので、上書きせず deny に足りない分だけ足す。
settings="$HOME/.claude/settings.json"
mkdir -p "$HOME/.claude"
[[ -f "$settings" ]] || echo '{}' > "$settings"
tmp="$(mktemp)"
if jq '.permissions.deny = ((.permissions.deny // []) + [
        "Bash(aws)",
        "Bash(aws *)",
        "Read(~/.aws/sso/cache/**)",
        "Read(~/.aws/cli/cache/**)"
      ] | unique)' "$settings" > "$tmp"; then
  mv "$tmp" "$settings"
else
  rm -f "$tmp"
  echo "⚠️  $settings への aws の deny マージに失敗しました（jq を確認してください）"
fi
