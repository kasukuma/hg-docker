#!/usr/bin/env sh
set -eu

cd -- "$(dirname -- "$0")"

cmd="${1:-help}"

check_env() {
  if [ ! -f .env ]; then
    echo "ERROR: .env が見つかりません。.env.example をコピーして作成してください。" >&2
    echo "  cp .env.example .env && chmod 600 .env" >&2
    exit 1
  fi
}

get_port() {
  if [ -f .env ]; then
    p="$(grep -E '^PORT=' .env | tail -n 1 | cut -d= -f2- | tr -d ' "\r')"
    [ -n "$p" ] && { printf '%s' "$p"; return; }
  fi
  printf '%s' '10000'
}

case "$cmd" in
  tou)
    docker run --rm honeygain/honeygain:latest -tou-get
    ;;
  up)
    check_env
    docker compose up -d --build
    ;;
  down)
    docker compose down
    ;;
  restart)
    check_env
    docker compose restart
    ;;
  logs)
    docker compose logs -f --tail=100 honeygain
    ;;
  status)
    docker compose ps
    ;;
  health)
    port="$(get_port)"
    curl -fsS "http://127.0.0.1:${port}/healthz"
    echo ""
    ;;
  update)
    check_env
    docker compose build --pull
    docker compose up -d
    ;;
  *)
    cat <<'EOF'
Usage: ./manage.sh <command>

Commands:
  tou      Honeygain の利用規約を表示 (-tou-get)
  up       イメージをビルドしてバックグラウンド起動
  down     コンテナを停止・削除
  restart  コンテナを再起動
  logs     ログを追尾表示
  status   コンテナの稼働状態を表示
  health   http://127.0.0.1:PORT/healthz の応答を確認
  update   ベースイメージを更新・再ビルドして再起動
EOF
    ;;
esac
