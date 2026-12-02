#!/usr/bin/env bash
# probe_bytecode.sh — 探测一个 Maven 构件的字节码 JDK 要求（发行版能跑在什么 JDK 上）
#
# 原理：class 文件第 7-8 字节是 major version。major 52=Java8, 55=Java11, 61=Java17, 65=Java21。
# 教训来源：checkstyle 13+ 发行版编译目标 Java 21，在 JDK 17 上 UnsupportedClassVersionError——
# 官网"最低 JDK 17"指的是 11.0 那一代，版本号会漂移，只有字节码不说谎。
#
# 用法：
#   bash probe_bytecode.sh <maven-central路径> <代表性class路径>
# 示例：
#   bash probe_bytecode.sh com/puppycrawl/tools/checkstyle/14.5.0/checkstyle-14.5.0.jar \
#        com/puppycrawl/tools/checkstyle/api/CheckstyleException.class
#
# 也可批量：把多组参数写进循环（参考 fetch_latest_versions.sh 输出的候选版本）。

set -eu

GAV_PATH="${1:?用法: probe_bytecode.sh <central路径/xxx.jar> <class路径>}"
CLASS_PATH="${2:?缺少代表性 class 路径（选一个稳定的 API 类）}"

PROBE_CACHE_DIR="${PROBE_CACHE_DIR:-/tmp}"
JAR="$PROBE_CACHE_DIR/probe-$(echo "$GAV_PATH" | tr '/' '_')"
DIR="$PROBE_CACHE_DIR/probe-x-$(echo "$GAV_PATH" | tr '/' '_' | sed 's/\.jar$//')"

if [ "${PROBE_NO_CACHE:-0}" = "1" ]; then rm -f "$JAR"; fi
if [ ! -f "$JAR" ]; then
  echo "下载 https://repo1.maven.org/maven2/$GAV_PATH"
  curl -sf --max-time 120 -o "$JAR.tmp" "https://repo1.maven.org/maven2/$GAV_PATH" || { rm -f "$JAR.tmp"; echo "下载失败，检查路径"; exit 1; }
  mv "$JAR.tmp" "$JAR"   # 下载成功才入缓存，防半截 jar 被下次信任
fi

rm -rf "$DIR"
unzip -o -q "$JAR" "$CLASS_PATH" -d "$DIR" 2>/dev/null || {
  if ! command -v unzip >/dev/null 2>&1; then echo "unzip 未安装——先装 unzip（如 choco install unzip / apt install unzip）"; exit 1; fi
  echo "jar 中未找到 $CLASS_PATH——jar 内候选（unzip -l 摘要）："; unzip -l "$JAR" 2>/dev/null | grep "\.class$" | head -8; echo "换一个代表性 class 再跑"; exit 1; }

CLASS_FILE="$(find "$DIR" -name '*.class' | head -1)"
set -- $(od -An -j6 -N2 -tu1 "$CLASS_FILE")
[ -n "${1:-}" ] && [ -n "${2:-}" ] || { echo "od 读取失败: $CLASS_FILE"; exit 1; }
MAJOR=$(( $1 * 256 + $2 ))
echo "$(basename "$JAR") -> class major $MAJOR = 需要 JDK $((MAJOR - 44))+"

# 附赠：探测指定 setter 是否存在（用于 checkstyle 属性名跨版本核对）
# 用法：JAVAP_GREP=setAccessModifiers bash probe_bytecode.sh ... （需本机有 JDK）
if [ -n "${JAVAP_GREP:-}" ]; then
  JAVAP="${JAVA_HOME:+$JAVA_HOME/bin/}javap"
  "$JAVAP" -p "$CLASS_FILE" 2>/dev/null | grep -iE "$JAVAP_GREP" || echo "未找到匹配 '$JAVAP_GREP' 的方法（支持 ERE 交替，如 'setA|setB'；注意大小写不敏感）"
fi
