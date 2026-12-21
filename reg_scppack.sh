scppack() {
    if [ $# -lt 2 ]; then
        echo "usage: scppack server:/path file1 [file2 ...]" >&2
        return 1
    fi

    local dest=$1
    shift
    local server=${dest%%:*}
    local rpath=${dest#*:}

    if [ "$server" = "$dest" ] || [ -z "$rpath" ]; then
        echo "scppack: destination must be like server:/path" >&2
        return 1
    fi

    local f
    for f in "$@"; do
        if [ ! -e "$f" ]; then
            echo "scppack: no such file or directory: $f" >&2
            return 1
        fi
    done

    # 每个输入用 -C <所在目录> <文件名> 打包，避免 tar 内出现绝对路径
    local targs=()
    for f in "$@"; do
        targs+=( -C "$(dirname -- "$f")" "$(basename -- "$f")" )
    done

    # 一次 SSH：建目录 → 接 tar 流 → 直接解压
    set -o pipefail
    tar czf - "${targs[@]}" \
        | ssh "$server" "mkdir -p $(_sq "$rpath") && cd $(_sq "$rpath") && tar xzf -"
    local rc=$?
    set +o pipefail

    if [ $rc -ne 0 ]; then
        echo "scppack: failed (rc=$rc)" >&2
    fi
    return $rc
}