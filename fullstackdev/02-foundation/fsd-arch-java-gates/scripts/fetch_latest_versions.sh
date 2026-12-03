#!/usr/bin/env bash
# fetch_latest_versions.sh — 12 个质量门禁的最新版本双源交叉验证（官网人工抽查为第三源）
#
# 数据源优先级（教训：search.maven.org 搜索索引滞后不可信）：
#   1. Maven Central maven-metadata.xml 的 <release>（稳定版；<latest> 可能含里程碑/RC，不信）
#   2. GitHub Releases API（archunit/pitest/find-sec-bugs/spotbugs 等发版快的项目交叉验证）
#   3. 官网首页版本号（人工抽查，脚本不覆盖）
#
# 用法：bash fetch_latest_versions.sh
# 输出：门禁名 | Maven Central 版本 | GitHub 版本 | 一致性(MATCH/MISMATCH/N/A)
# 注意：版本一致 ≠ 兼容你的 JDK，拿到版本后必须再跑 probe_bytecode.sh 验证字节码要求。
# 限速：GitHub API 无鉴权 60 次/小时，限速时 export GITHUB_TOKEN=... 即自动带鉴权头（脚本已内置）。

set -u

mc() { # Maven Central metadata -> <release> version
  curl -s --max-time 30 --fail "https://repo1.maven.org/maven2/$1/maven-metadata.xml" \
    | grep -oE '<release>[^<]+</release>' | head -1 | sed -E 's/<[^>]+>//g'
}

gh() { # GitHub latest release tag（归一化前缀后返回）
  curl -s --max-time 30 --fail ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} "https://api.github.com/repos/$1/releases/latest" \
    | grep -oE '"tag_name"[^,]*' | head -1 | sed -E 's/.*:\s*"//; s/"$//' \
    | sed -E 's/^(checkstyle-|version-|v)//'
}

row() { # name central github —— 第四列做一致性判定
  local verdict="N/A"
  if [ -n "${3:-}" ] && [ "${3:-}" != "-" ] && [ -n "${2:-}" ] && [ "${2:-}" != "FAILED" ]; then
    if [ "$2" = "$3" ]; then verdict="MATCH"; else verdict="MISMATCH"; fi
  fi
  printf '%s | MC: %s | GH: %s | %s\n' "$1" "${2:-FAILED}" "${3:--}" "$verdict"
}

echo "=== 构建/静态检查 ==="
row "maven-enforcer-plugin"      "$(mc org/apache/maven/plugins/maven-enforcer-plugin)"
row "maven-checkstyle-plugin"    "$(mc org/apache/maven/plugins/maven-checkstyle-plugin)"
row "checkstyle(core)"           "$(mc com/puppycrawl/tools/checkstyle)"            "$(gh checkstyle/checkstyle)"
row "maven-pmd-plugin"           "$(mc org/apache/maven/plugins/maven-pmd-plugin)"
row "p3c-pmd(锁PMD6,已停更)"      "$(mc com/alibaba/p3c/p3c-pmd)"
row "spotbugs-maven-plugin"      "$(mc com/github/spotbugs/spotbugs-maven-plugin)"
row "spotbugs(core)"             "$(mc com/github/spotbugs/spotbugs)"               "$(gh spotbugs/spotbugs)"
row "findsecbugs-plugin"         "$(mc com/h3xstream/findsecbugs/findsecbugs-plugin)" "$(gh find-sec-bugs/find-sec-bugs)"

echo "=== 测试/覆盖率 ==="
row "archunit-junit5"            "$(mc com/tngtech/archunit/archunit-junit5)"       "$(gh TNG/ArchUnit)"
row "maven-surefire-plugin"      "$(mc org/apache/maven/plugins/maven-surefire-plugin)"
row "maven-failsafe-plugin"      "$(mc org/apache/maven/plugins/maven-failsafe-plugin)"
row "jacoco-maven-plugin"        "$(mc org/jacoco/jacoco-maven-plugin)"

echo "=== 按需门禁 ==="
row "dependency-check-maven"     "$(mc org/owasp/dependency-check-maven)"           "$(gh jeremylong/DependencyCheck)"
row "pitest-maven"               "$(mc org/pitest/pitest-maven)"                    "$(gh hcoles/pitest)"
row "pitest-junit5-plugin"       "$(mc org/pitest/pitest-junit5-plugin)"

echo
echo "后续动作："
echo "1. 上表版本 ≠ 可用版本。对每个候选版本跑: bash probe_bytecode.sh <central路径> <入口class> 确认 JDK 字节码要求（代表性 class 见 version-matrix.md 速查）"
echo "2. 表中 MC 最新版不等于取用版：skill 快照的取用值与理由见 version-matrix.md（如 maven-pmd-plugin 锁 3.21.2=PMD6 线）"
echo "3. 脚本不覆盖载体与基础插件（Spring Boot / maven-compiler / maven-shade）及测试依赖（junit-jupiter / junit-bom / jackson-annotations），需人工补查 Central——compiler 版本影响 release 语义，务必查；junit 与 archunit-junit5 同用须 import junit-bom 统一 platform"
echo "4. MISMATCH 判读：GH release 标签常滞后于 Central（如实测 dependency-check MC 13.0.0 / GH 12.1.0），以 Central <release> 为准并记录差异"
echo "5. checkstyle 属性名随大版本漂移，一律 javap 实测：JavadocMethod 用 accessModifiers/allowedAnnotations（9.3+ 均存在，无 scope 属性）；ImportControl 用 file(URI)（9.3+ 均存在，5.x/6.x 的 url 已移除）。用 JAVAP_GREP=... 复核，见 version-matrix.md"
echo "6. 插件与核心的兼容：maven-checkstyle-plugin 需用插件 dependencies 覆盖 checkstyle 版本；maven-pmd-plugin 3.22.0 起内置 PMD7（与 p3c-pmd 互斥）"
