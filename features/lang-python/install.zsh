# lang-python を このPCにセットアップする
# パッケージ（uv）は Brewfile を参照。

# 仕事の Lambda（Python 3.13）に合わせて、uv で 3.13 を入れておく。
# プロジェクトごとの venv は、各 repo で `uv venv --python 3.13` で作る。
# `uv python install` は入っていれば何もしないので、何度走らせてもよい。
uv python install 3.13
