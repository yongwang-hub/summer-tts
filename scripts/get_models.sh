#!/usr/bin/env sh
# 下载 SummerTTS 运行所需的模型文件到 models/ 目录。
# 模型共约 375 MB，不随仓库分发，存放在 GitHub Release 附件中。
# 已存在且 SHA256 校验通过的文件会被跳过，可重复执行。
#
# 用法：
#   ./scripts/get_models.sh
#   BASE_URL=https://镜像地址 ./scripts/get_models.sh
#   TAG=v1.0.1 ./scripts/get_models.sh

set -eu

TAG="${TAG:-v1.0.0}"
REPO="yongwang-hub/summer-tts"
BASE_URL="${BASE_URL:-https://github.com/$REPO/releases/download/$TAG}"
DEST="${DEST:-$(cd "$(dirname "$0")/.." && pwd)/models}"

mkdir -p "$DEST"

download() {
    name="$1"
    sha="$2"
    out="$DEST/$name"

    if [ -f "$out" ]; then
        if echo "$sha  $out" | sha256sum -c - >/dev/null 2>&1; then
            echo "skip   $name"
            return 0
        fi
        echo "warn   $name 已存在但校验不一致，重新下载"
    fi

    echo "get    $name"
    curl -fL --retry 3 --retry-delay 2 -o "$out.part" "$BASE_URL/$name"

    if ! echo "$sha  $out.part" | sha256sum -c - >/dev/null 2>&1; then
        rm -f "$out.part"
        echo "error  $name 校验失败" >&2
        exit 1
    fi

    mv "$out.part" "$out"
    echo "ok     $name"
}

download multi_speakers.bin              15d24b35a7f2f8ecb94eae82e911e8f9c49d62fc54766e9d99b5f3def5189b9d
download single_speaker_mid.bin          dcc8d8c573cb1bace38dd5e992304a4f5dca8f1fab7beac7ef521ba72c6068b5
download single_speaker_fast.bin         87b774813258a3636b3f1d9adddd3652ede503b4e8f4eb3c39065cba2a4951c4
download single_speaker_english.bin      2c08f863bd9b9fba638d8996d8f8ac1d9ddf13c91db46a682946212e1bba611b
download single_speaker_english_fast.bin 1370b4ea3f13a20e7579ebf5d452dfdd0719aa14827b4af9e88c53be3417f6ba

echo "模型已就绪：$DEST"
