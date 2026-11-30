#!/usr/bin/env bash
# GNU findutils 4.11. Keep the user's starting-point spellings, order and one
# find process (important for %H, -quit and -exec … {} +).
set -u
real='@real@'
orig=("$@")
run() { exec "$real" "${orig[@]}"; }
refuse() {
  printf 'find-no-remote: %s\n' "$1" >&2
  printf 'Cannot guarantee a protected mount is skipped. For an intentional unguarded search:\n  %q ...\n' "$real" >&2
  exit 2
}
case ${1-} in -help|--help|-version|--version) run;; esac

# findmnt raw escapes bytes (not just ASCII whitespace). Decode ONCE, without
# command substitution: a decoded name may itself end in a newline.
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
escape_glob() { lit=${1//\\/\\\\}; lit=${lit//\*/\\*}; lit=${lit//\?/\\?}; lit=${lit//\[/\\[}; }

pre=() roots=() mode=P
while (($#)); do
  case $1 in
    -H|-L|-P) mode=${1#-};;
    -D) (($# >= 2)) || run; pre+=("$1"); shift;;
    -D?*) run;; # GNU 4.11 requires a separate debug-options argument.
    -O*) ;; # Leave level validation to GNU find, including multi-digit levels.
    --) pre+=(--); shift; break;;
    *) break;;
  esac
  pre+=("$1"); shift
done
while (($#)); do
  case $1 in -*|'('| '!') break;; esac # comma here is a *path*
  roots+=("$1"); shift
done
((${#roots[@]})) || roots=(.)
expr=("$@")
# Consume actual predicate operands. Never interpret a user's numeric string as
# shell arithmetic. Unknown grammar cannot be safely resynchronised.
post='' follow='' files0='' action='' uncertain='' min=0 max='' badnum=''
while (($#)); do
  n=0
  case $1 in
    -depth|-d|-delete) post=$1;;
    -follow) follow=1;;
    -files0-from) files0=1; n=1;;
    -mindepth|-maxdepth)
      v=${2-}; n=1
      if [[ $v =~ ^[0123456789]+$ ]]; then
        v=${v#"${v%%[!0]*}"}; v=${v:-0}
        if [[ $1 == -mindepth ]]; then min=$v; else max=$v; fi
      else badnum=1; fi;;
    -exec|-execdir|-ok|-okdir)
      cmd=$1; action=1; shift; prev=
      while (($#)); do
        t=$1; shift
        [[ $t != ';' ]] || break
        if [[ $t == + && $prev == '{}' && ( $cmd == -exec || $cmd == -execdir ) ]]; then break; fi
        prev=$t
      done
      continue;;
    -fprintf) action=1; n=2;;
    -printf|-fprint|-fprint0|-fls) action=1; n=1;;
    -print|-print0|-ls) action=1;;
    -name|-iname|-lname|-ilname|-path|-ipath|-wholename|-iwholename|-regex|-iregex|-regextype|-user|-group|-uid|-gid|-perm|-size|-mtime|-mmin|-atime|-amin|-ctime|-cmin|-newer|-anewer|-cnewer|-newer[aBcm][aBcmt]|-samefile|-fstype|-type|-xtype|-inum|-links|-used|-context) n=1;;
    '('|')'|'!'|','|-not|-a|-and|-o|-or|-true|-false|-empty|-readable|-writable|-executable|-nouser|-nogroup|-prune|-quit|-daystart|-warn|-nowarn|-mount|-xdev|-noleaf|-ignore_readdir_race|-noignore_readdir_race|-help|--help|-version|--version) ;;
    *) uncertain=$1;;
  esac
  (($# > n)) || { uncertain="missing operand: $1"; break; }
  shift "$((n+1))"
done
# Invalid numeric operands are rejected by GNU find before any traversal.
if [[ $badnum ]]; then
  [[ ! $uncertain ]] || refuse 'ambiguous expression with invalid depth'
  run
fi
[[ ! $files0 ]] || refuse '-files0-from supplies roots independently of cwd (possibly on stdin)'

paths=() raw=() opted_roots=() nearest=0
for p in "${roots[@]}"; do
  # Bare command-line symlink under -P: find visits the link itself. With
  # a trailing slash or '/.' the kernel resolves a directory instead.
  if [[ $mode == P && ! $follow && -L $p ]]; then continue; fi
  IFS= read -r -d '' abs < <(realpath -zm -- "$p") || refuse 'cannot resolve search root'
  opted=0
  for m in "${mounts[@]}"; do
    under "$abs" "$m" || continue
    IFS= read -r -d '' lex < <(realpath -zms -- "$p") || refuse 'cannot normalize search root'
    if under "$lex" "$m"; then opted=1; break; fi
  done
  if ((opted)); then opted_roots+=("$p"); continue; fi
  for m in "${mounts[@]}"; do
    under "$abs" "$m" && refuse "outside root aliases a protected mount: $p"
    if [[ $abs == "$m" ]] || ! under "$m" "$abs"; then continue; fi
    rel=${m#"${abs%/}/"}; pat=$p; [[ $pat == */ ]] || pat+=/; pat+=$rel
    raw+=("$pat"); escape_glob "$pat"; paths+=(-path "$lit" -o)
    slashes=${rel//[^\/]}; d=$((${#slashes}+1))
    if ((nearest == 0 || d < nearest)); then nearest=$d; fi
  done
done
inside=${#opted_roots[@]}
((inside < ${#roots[@]})) || run
[[ $mode != L ]] || follow=1
# Decimals without leading zeros. Compare lengths first, not user-sized ints.
dec_lt() { local LC_ALL=C; ((${#1} < ${#2})) || { ((${#1} == ${#2})) && [[ $1 < $2 ]]; }; }
[[ ! $uncertain ]] || refuse "unsupported expression: $uncertain"
if [[ $max == 0 || ( ! $follow && $nearest != 0 && -n $max ) ]]; then
  if [[ $max == 0 ]] || dec_lt "$max" "$nearest"; then run; fi
fi
((nearest)) || [[ $follow ]] || run
[[ ! $post ]] || refuse "$post uses post-order traversal; -prune cannot protect it"
if [[ $follow ]]; then
  ((nearest == 0 && inside == 0)) || refuse '-L/-follow can reach a protected mount by another name'
  [[ $min == 0 ]] || refuse '-mindepth can skip a followed directory link'
  # Disjoint external root with -L: allow local symlinks, but check a followed
  # directory link *and* any directory named like a mount (link to its parent).
  # The inexpensive native predicates avoid a subprocess on ordinary entries.
  names=(-xtype l); encoded=()
  for m in "${mounts[@]}"; do
    escape_glob "${m##*/}"; names+=(-o -name "$lit")
    # GNU -exec replaces {} even inside arguments. Pass mounts as escaped bytes.
    v=${m//\\/\\\\}; encoded+=("${v//\{/\\x7b}")
  done
  # Success means safe to descend. A lookup/exec failure must also prune.
  # shellcheck disable=SC2016 # Expanded by the child shell, not this one.
  paths=(-type d '(' "${names[@]}" ')' '!' -exec "$BASH" -c '
    IFS= read -r -d "" p < <(realpath -zm -- "$1") || exit 1; shift
    for e do printf -v m "%b" "$e"; [[ $p != "$m" && $p != "${m%/}/"* ]] || exit 1; done
    exit 0' guard '{}' "${encoded[@]}" ';')
  # This injected -exec disables implicit printing in GNU find; restore it.
  if [[ ! $action && ${#expr[@]} != 0 ]]; then expr=('(' "${expr[@]}" ')' -print); fi
else
  dec_lt "$nearest" "$min" && refuse "-mindepth $min skips mount at depth $nearest"
  for p in "${opted_roots[@]}"; do
    for pat in "${raw[@]}"; do
      under "$pat" "$p" && refuse "overlapping inside/outside starts: $p"
    done
  done
  unset 'paths[-1]' # trailing -o
fi
((${#expr[@]})) || expr=(-print)
exec "$real" "${pre[@]}" "${roots[@]}" '!' '(' '(' "${paths[@]}" ')' -prune ')' -a '(' "${expr[@]}" ')'
