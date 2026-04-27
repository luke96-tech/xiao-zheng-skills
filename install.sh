#!/bin/bash
# 小挣青年 Skill 包 — 一键安装脚本
# 用法：curl -fsSL https://raw.githubusercontent.com/luke96-tech/xiao-zheng-skills/main/install.sh | bash
# 或者：bash install.sh

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo ""
echo -e "${BLUE}🧅 小挣青年 Skill 包 安装器${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# 检测 AI Agent 平台
detect_platform() {
    if [ -d "$HOME/.hermes/skills" ]; then
        echo "hermes"
    elif [ -d "$HOME/.claude/skills" ]; then
        echo "claude"
    else
        echo "unknown"
    fi
}

# 获取脚本所在目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 如果是从 curl 执行的，需要先克隆仓库
if [ ! -f "$SCRIPT_DIR/README.md" ]; then
    echo -e "${YELLOW}📥 克隆仓库...${NC}"
    TEMP_DIR=$(mktemp -d)
    git clone https://github.com/luke96-tech/xiao-zheng-skills.git "$TEMP_DIR/xiao-zheng-skills"
    SCRIPT_DIR="$TEMP_DIR/xiao-zheng-skills"
fi

# 检测平台
PLATFORM=$(detect_platform)

case $PLATFORM in
    hermes)
        SKILLS_DIR="$HOME/.hermes/skills"
        echo -e "${GREEN}✅ 检测到 Hermes Agent${NC}"
        ;;
    claude)
        SKILLS_DIR="$HOME/.claude/skills"
        echo -e "${GREEN}✅ 检测到 Claude Code${NC}"
        ;;
    *)
        echo -e "${YELLOW}⚠️  未检测到已安装的 AI Agent 平台${NC}"
        echo -e "${YELLOW}   请手动指定安装目录，或先安装 Hermes Agent / Claude Code${NC}"
        echo ""
        read -p "请输入 skills 目录路径（回车使用 ~/.hermes/skills）: " CUSTOM_DIR
        SKILLS_DIR="${CUSTOM_DIR:-$HOME/.hermes/skills}"
        mkdir -p "$SKILLS_DIR"
        ;;
esac

echo ""
echo -e "${BLUE}📦 安装目录：${SKILLS_DIR}${NC}"
echo ""

# 安装 skill
install_skills() {
    local source_dir="$1"
    local target_dir="$2"
    local layer_name="$3"
    
    echo -e "${YELLOW}📋 安装${layer_name}...${NC}"
    
    if [ -d "$source_dir" ]; then
        # 遍历源目录中的所有 skill
        for skill_dir in "$source_dir"/*/; do
            if [ -d "$skill_dir" ]; then
                skill_name=$(basename "$skill_dir")
                target="$target_dir/$skill_name"
                mkdir -p "$target"
                cp -r "$skill_dir"* "$target/"
                echo -e "  ${GREEN}✅${NC} $skill_name"
            fi
        done
        # 如果源目录直接包含 SKILL.md（没有子目录）
        if [ -f "$source_dir/SKILL.md" ]; then
            skill_name=$(basename "$source_dir")
            target="$target_dir/$skill_name"
            mkdir -p "$target"
            cp "$source_dir/SKILL.md" "$target/"
            echo -e "  ${GREEN}✅${NC} $skill_name"
        fi
    fi
}

# 安装三层 skill
install_skills "$SCRIPT_DIR/diagnosis" "$SKILLS_DIR" "诊断层"
install_skills "$SCRIPT_DIR/training" "$SKILLS_DIR" "训练层"
install_skills "$SCRIPT_DIR/practice" "$SKILLS_DIR" "实战层"

echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}🎉 安装完成！${NC}"
echo ""
echo -e "${BLUE}📍 下一步：${NC}"
echo -e "  1. 启动你的 AI Agent"
echo -e "  2. 说：${YELLOW}「帮我做搞钱能力测评」${NC}"
echo -e "  3. 根据测评结果，开始训练"
echo ""
echo -e "${BLUE}💡 推荐路径：${NC}"
echo -e "  测评 → 针对性训练（1-2个） → 搭雷达 → 选一个实战场景 → 每周复盘"
echo ""
echo -e "${BLUE}🧅 小挣青年 — 先诊断，再训练，后实战${NC}"
echo ""

# 清理临时目录
if [ -n "$TEMP_DIR" ]; then
    rm -rf "$TEMP_DIR"
fi
