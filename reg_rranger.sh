rranger() {
  local tmp_file
  tmp_file="$(mktemp -t ranger_cd.XXXXXX)"
  command ranger --choosedir="$tmp_file" "$@"
  if [[ -s "$tmp_file" ]]; then
    local target_dir
    target_dir="$(<"$tmp_file")"
    if [[ -d "$target_dir" && "$target_dir" != "$PWD" ]]; then
      cd -- "$target_dir" || return
    fi
  fi
  rm -f -- "$tmp_file"
}