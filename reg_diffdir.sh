#!/bin/bash

function diffdir() {
    # 参数检查：2个目录 或 3个（目录+文件名）
    if [ $# -eq 2 ]; then
        local dir1="$1"
        local dir2="$2"

        # 检查是否为目录
        if [ ! -d "$dir1" ] || [ ! -d "$dir2" ]; then
            echo "错误：两个参数都必须是目录" >&2
            return 1
        fi

        # 检查必要命令是否存在
        if ! command -v xxh64sum &> /dev/null; then
            echo "错误：未找到 xxh64sum 命令" >&2
            return 1
        fi
        if ! command -v code &> /dev/null; then
            echo "错误：未找到 code 命令(Visual Studio Code)" >&2
            return 1
        fi

        # 创建临时文件保存哈希列表
        local tmp1=$(mktemp)
        local tmp2=$(mktemp)

        # 生成第一个目录的哈希列表（按相对路径排序）
        (
            cd "$dir1" || exit 1
            find . -type f -printf "%P\0" | sort -z | while IFS= read -r -d '' path; do
                xxh64sum "$path"
            done
        ) > "$tmp1"

        # 生成第二个目录的哈希列表（按相对路径排序）
        (
            cd "$dir2" || exit 1
            find . -type f -printf "%P\0" | sort -z | while IFS= read -r -d '' path; do
                xxh64sum "$path"
            done
        ) > "$tmp2"

        # 用 VS Code 比较两个列表，等待编辑器关闭后删除临时文件
        code -d --wait "$tmp1" "$tmp2"
        rm -f "$tmp1" "$tmp2"

    elif [ $# -eq 3 ]; then
        local dir1="$1"
        local dir2="$2"
        local filename="$3"
        local file1="$dir1/$filename"
        local file2="$dir2/$filename"

        # 检查文件是否存在
        if [ ! -f "$file1" ] || [ ! -f "$file2" ]; then
            echo "错误：文件不存在 —— $file1 或 $file2" >&2
            return 1
        fi

        if ! command -v code &> /dev/null; then
            echo "错误：未找到 code 命令(Visual Studio Code)" >&2
            return 1
        fi

        # 直接用 code -d 比较两个具体文件
        code -d --wait "$file1" "$file2"

    else
        echo "用法：diffdir <目录1> <目录2> [文件名]" >&2
        return 1
    fi
}

# 如果脚本被直接执行（而非 source），则调用函数
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    diffdir "$@"
fi