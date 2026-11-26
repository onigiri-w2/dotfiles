# AWS CLI のシェル設定。毎回読み込む。未インストールのマシンでも壊れないようガードする。
#
# 前提: ~/.aws/config はマシン所有の実ファイル（このリポジトリでは管理しない）。
#   - dotfiles は公開リポジトリ。アカウント ID や SSO の URL は会社の情報なので置かない。
#   - 1 つの会社（IAM Identity Center）につき [sso-session <名前>] を 1 つ書き、
#     アカウントごとに [profile <名前>] を書いて sso_session で紐づける。
#     会社が増えたら sso-session を足すだけ。ログインは sso-session 単位で 1 回。
#   - default プロファイルは作らない。プロファイルを選ばない限りどこにも入れないようにする。
#
# 使い方:
#   awsp          プロファイルを fzf で選ぶ（このシェルだけに効く）
#   awsp dev      名前で選ぶ
#   awsp -        選択を外す
#   awsl          今のプロファイルの sso-session にログインする（鍵が切れたとき）

if command -v aws >/dev/null 2>&1; then
  # AWS_PROFILE は export するが、このシェルとその子だけに効く。別のタブには漏れない。
  awsp() {
    local profile="$1"
    if [[ "$profile" == "-" ]]; then
      unset AWS_PROFILE
      return
    fi
    if [[ -z "$profile" ]]; then
      profile=$(command aws configure list-profiles | fzf --height 40% --reverse --header="AWS profile")
      [[ -z "$profile" ]] && return 1
    fi
    if ! command aws configure list-profiles | grep -qxF -- "$profile"; then
      print "unknown profile: $profile" >&2
      return 1
    fi
    export AWS_PROFILE="$profile"
  }

  awsl() {
    if [[ -z "$AWS_PROFILE" ]]; then
      print "プロファイルが選ばれていません。先に awsp で選んでください。" >&2
      return 1
    fi
    command aws sso login --profile "$AWS_PROFILE"
  }

  # 右プロンプトに今のプロファイルを出す。名前に prod を含むときは赤くする。
  # pure は PROMPT だけを使うので RPROMPT は空いている。
  _aws_rprompt() {
    if [[ -z "$AWS_PROFILE" ]]; then
      RPROMPT=""
    elif [[ "$AWS_PROFILE" == *prod* ]]; then
      RPROMPT="%F{red}aws:${AWS_PROFILE}%f"
    else
      RPROMPT="%F{yellow}aws:${AWS_PROFILE}%f"
    fi
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd _aws_rprompt
fi
