#!/usr/bin/env bash
# fd 10.5.2. Preserve the original argv and run ONE fd: splitting a search
# changes -q, --max-results, -x/-X, ordering and exit status.
set -u
real='@real@'
orig=("$@")
run() { exec "$real" "${orig[@]}"; }
refuse() {
  printf 'fd-no-remote: %s\n' "$1" >&2
  printf 'Cannot guarantee a protected mount is skipped. For an intentional unguarded search:\n  %q ...\n' "$real" >&2
  exit 2
}
case ${1-} in -h|--help|-V|--version) run;; esac

table=$(findmnt -rno TARGET,FSTYPE) || refuse 'cannot read mount table'
mounts=()
while read -r target type junk; do
  [[ -n $target ]] || continue
  [[ $target == /* && -n $type && -z $junk ]] || refuse 'invalid raw mount table'
  case $type in fuse|fuse.*|nfs|nfs4|cifs|smbfs|smb3|9p|sshfs)
    printf -v m '%b' "$target"; mounts+=("$m");;
  esac
done <<< "$table"
((${#mounts[@]})) || run
under() { [[ $1 == "$2" || $1 == "${2%/}"/* ]]; }

# Based on fd --help AND fd --gen-completions fish (includes hidden flags).
# Refuse unknown syntax instead of silently excluding unrelated basenames.
base=. follow=0 pos=() spaths=()
while (($#)); do
  a=$1; shift; cmd=0
  case $a in
    --) pos+=("$@"); break;;
    --*)
      opt=${a%%=*}
      case $opt in
        --exec|--exec-batch)
          # With an attached value Clap consumes only that value as the
          # template (--exec=echo PATTERN ROOT). Separate values run until ';'.
          if [[ $a == "$opt" ]]; then cmd=1; fi;;
        --strip-cwd-prefix|--hyperlink) ;; # optional value requires '='
        --gen-completions) run;; # fd prints completions instead of searching
        --and|--max-depth|--min-depth|--exact-depth|--exclude|--ignore-file|--color|--threads|--size|--changed-within|--changed-before|--changed-after|--change-newer-than|--newer|--change-older-than|--older|--owner|--format|--type|--extension|--batch-size|--ignore-contain|--base-directory|--path-separator|--max-results|--max-buffer-time|--search-path)
          if [[ $a == *=* ]]; then v=${a#*=}; else (($#)) || refuse "missing value for $opt"; v=$1; shift; fi
          case $opt in --search-path) spaths+=("$v");; --base-directory) base=$v;; esac;;
        --follow) follow=1;; --no-follow) follow=0;;
        --hidden|--no-hidden|--no-ignore|--ignore|--no-ignore-vcs|--ignore-vcs|--no-ignore-parent|--ignore-parent|--no-require-git|--require-git|--no-global-ignore-file|--unrestricted|--case-sensitive|--ignore-case|--glob|--regex|--fixed-strings|--exact|--absolute-path|--relative-path|--list-details|--full-path|--print0|--prune|--one-file-system|--mount|--xdev|--quiet|--has-results|--show-errors|--help|--version) ;;
        *) refuse "unrecognized fd option: $opt";;
      esac;;
    -?*)
      cl=${a#-}
      while [[ -n $cl ]]; do
        c=${cl:0:1}; cl=${cl:1}
        case $c in
          x|X) if [[ -z $cl ]]; then cmd=1; fi; break;;
          L) follow=1;;
          d|E|c|j|S|o|t|e|C)
            if [[ -n $cl ]]; then v=${cl#=}; else (($#)) || refuse "missing value for -$c"; v=$1; shift; fi
            if [[ $c == C ]]; then base=$v; fi
            break;;
          H|I|u|s|i|g|F|a|l|p|0|1|q|h|V) ;;
          *) refuse "unrecognized fd short option: -$c";;
        esac
      done;;
    *) pos+=("$a");;
  esac
  if ((cmd)); then
    while (($#)) && [[ $1 != ';' ]]; do shift; done
    (($#)) || break
    shift # fd options/roots resume after the command terminator
  fi
done
roots=("${pos[@]:1}")
if ((${#spaths[@]})); then
  ((${#roots[@]} == 0)) || refuse '--search-path conflicts with positional paths'
  roots=("${spaths[@]}")
fi
((${#roots[@]})) || roots=(.)
extra=() inside=0
for r in "${roots[@]}"; do
  spec=$r; [[ $r == /* ]] || spec=$base/$r
  IFS= read -r -d '' abs < <(realpath -zm -- "$spec") || refuse 'cannot resolve search root'
  opted=0
  for m in "${mounts[@]}"; do
    under "$abs" "$m" || continue
    IFS= read -r -d '' lex < <(realpath -zms -- "$spec") || refuse 'cannot normalize search root'
    if under "$lex" "$m"; then opted=1; break; fi
  done
  if ((opted)); then ((++inside)); continue; fi
  for m in "${mounts[@]}"; do
    under "$abs" "$m" && refuse "outside root aliases a protected mount: $r"
    under "$m" "$abs" || continue
    rel=${m#"${abs%/}/"}; v=${rel//\\/\\\\}; v=${v//\*/\\*}; v=${v//\?/\\?}
    v=${v//\[/\\[}; v=${v//\{/\\\{}; v=${v//\}/\\\}}
    extra+=(-E "/$v/")
  done
done
((inside < ${#roots[@]})) || run
((!follow)) || refuse '-L/--follow can reach a mount even from a disjoint external root'
((${#extra[@]})) || run
((${#roots[@]} == 1)) || refuse 'fd cannot scope these exclusions to individual search roots'
exec "$real" "${extra[@]}" "${orig[@]}"
