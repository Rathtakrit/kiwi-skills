#!/usr/bin/env bash
set -u

fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

action() {
    if [ "$dry_run" = yes ]; then
        printf 'WOULD %s\n' "$*"
    else
        printf '%s\n' "$*"
    fi
}

exists() {
    [ -e "$1" ] || [ -L "$1" ]
}

normalize_url() {
    local url=${1%/}
    printf '%s' "${url%.git}"
}

wrong_repo() {
    fail "\"$repo\" is not a checkout of \"$repo_url\". Move the folder aside and run again."
}

get_repo() {
    local inside prefix origin expected actual branch base upstream status
    if ! exists "$repo"; then
        action "Clone \"$repo_url\" into \"$repo\"."
        [ "$dry_run" = no ] || return 0
        git clone -- "$repo_url" "$repo" </dev/null || fail "Could not clone into \"$repo\"."
    else
        [ -d "$repo" ] && [ ! -L "$repo" ] || wrong_repo
        inside=$(git -C "$repo" rev-parse --is-inside-work-tree </dev/null 2>/dev/null) || wrong_repo
        prefix=$(git -C "$repo" rev-parse --show-prefix </dev/null 2>/dev/null) || wrong_repo
        [ "$inside" = true ] && [ -z "$prefix" ] || wrong_repo
        origin=$(git -C "$repo" config --local --get-all remote.origin.url </dev/null 2>/dev/null) || wrong_repo
        expected=$(normalize_url "$repo_url")
        actual=$(normalize_url "$origin")
        if [ "$expected" != "$actual" ]; then
            if [ "$expected" = "$default_url" ] && [ "$actual" = 'git@github.com:Rathtakrit/kiwi-skills' ]; then
                :
            elif [ -d "$repo_url" ] && [ -d "$origin" ] && [ "${repo_url#/}" = "$repo_url" ]; then
                # Git can record an absolute origin for a relative local path.
                expected=$(cd -P -- "$repo_url" && pwd -P) || wrong_repo
                actual=$(cd -P -- "$origin" && pwd -P) || wrong_repo
                [ "$expected" = "$actual" ] || wrong_repo
            else
                wrong_repo
            fi
        fi
    fi

    action "Fetch \"origin\" in \"$repo\"."
    if [ "$dry_run" = yes ]; then
        action "Check shared history and fast-forward \"main\" from \"origin/main\" in \"$repo\"."
        return
    fi
    git -C "$repo" -c maintenance.auto=false -c gc.auto=0 fetch --no-write-fetch-head origin </dev/null || fail "Could not fetch \"origin\" in \"$repo\"."
    base=$(git -C "$repo" merge-base HEAD origin/main </dev/null)
    status=$?
    case "$status" in
        0) ;;
        1) fail "\"$repo\" is an old clone with a different history; do not push from it; move it aside (for example to \"$HOME/kiwi-skills-old\") and run again." ;;
        *) fail "Could not check shared history with \"origin/main\" in \"$repo\"." ;;
    esac
    branch=$(git -C "$repo" symbolic-ref --quiet --short HEAD </dev/null) || branch=
    [ "$branch" = main ] || fail "Check out \"main\" in \"$repo\" and run again."
    upstream=$(git -C "$repo" rev-parse --verify origin/main </dev/null) || fail "Could not read \"origin/main\" in \"$repo\"."
    # A no-op merge can still rewrite ORIG_HEAD.
    [ "$base" = "$upstream" ] && return 0
    action "Fast-forward \"main\" from \"origin/main\" in \"$repo\"."
    git -C "$repo" merge --ff-only --no-overwrite-ignore origin/main </dev/null || fail "Could not fast-forward \"$repo\"."
}

regular_dir() {
    [ -d "$1" ] && [ ! -L "$1" ]
}

make_dir() {
    regular_dir "$1" && return 0
    action "Create directory \"$1\"."
    [ "$dry_run" = yes ] || mkdir -p "$1" || fail "Could not create directory \"$1\"."
}

# Set link_state for the skill count; rules use the same link checks.
link_path() {
    local src=$1 dst=$2
    local skip_message=${3:-"Skip \"$dst\": leave the existing path untouched."}
    if [ -L "$dst" ] && [ "$dst" -ef "$src" ]; then
        action "Keep existing link \"$dst\"."
        link_state=already
    elif exists "$dst" && { [ "$dry_run" = no ] || ! stale_link "$dst"; }; then
        action "$skip_message"
        link_state=skipped
    else
        action "Link \"$src\" at \"$dst\"."
        [ "$dry_run" = yes ] || ln -sn "$src" "$dst" || fail "Could not link \"$dst\"."
        link_state=linked
    fi
}

# The old setup wrote absolute links to individual skill folders.
read_skill_target() {
    local name
    [ -L "$1" ] || return 1
    target=$(readlink "$1" && printf '.') || fail "Could not read the link \"$1\"."
    target=${target%$'\n.'}
    name=${target#"$repo/skills/"}
    case "$name" in ''|.|..|*/*) return 1 ;; esac
    [ "$target" = "$repo/skills/$name" ]
}

stale_link() {
    [ "${1%/*}" = "$skills" ] && read_skill_target "$1" && [ ! -f "$target/SKILL.md" ]
}

clean_links() {
    local dir=$1 path target
    regular_dir "${dir%/*}" && regular_dir "$dir" || return 0
    for path in "$dir"/*; do
        if [ "$dir" = "$skills" ]; then
            stale_link "$path" || continue
        else
            read_skill_target "$path" || continue
        fi
        action "Remove link \"$path\" to \"$target\"."
        [ "$dry_run" = yes ] || rm "$path" || fail "Could not remove link \"$path\"."
    done
}

main() {
    local dry_run=no linked=0 already=0 skipped=0 verb='linked now'
    local default_url=https://github.com/Rathtakrit/kiwi-skills repo_url repo
    local gemini config skills rule=kiwi-skills-rules.md rules_src rules_dst old_rules dir skill link_state target
    if [ "$#" -eq 1 ] && [ "$1" = --dry-run ]; then
        dry_run=yes
        verb='would link'
    elif [ "$#" -ne 0 ]; then
        printf 'Usage: setup.sh [--dry-run]\n' >&2
        exit 2
    fi
    shopt -s nullglob dotglob
    command -v git >/dev/null || fail 'Missing "git" on PATH.'
    [ -n "${HOME:-}" ] || fail 'HOME is not set.'
    repo_url=${KIWI_SKILLS_URL:-$default_url}
    repo=$HOME/kiwi-skills
    gemini=$HOME/.gemini
    config=$gemini/config
    skills=$config/skills
    rules_src=$repo/gemini/$rule
    rules_dst=$gemini/GEMINI.md
    old_rules=$config/rules/$rule

    get_repo
    if [ "$dry_run" = no ] && [ ! -f "$rules_src" ]; then
        fail "Missing rules file \"$rules_src\"."
    fi
    for dir in "$gemini" "$config" "$skills"; do
        if exists "$dir" && ! regular_dir "$dir"; then
            fail "\"$dir\" is not a regular directory. Move it aside and run again."
        fi
    done
    make_dir "$skills"
    if [ -d "$repo" ]; then
        clean_links "$skills"
        for skill in "$repo"/skills/*; do
            [ -f "$skill/SKILL.md" ] || continue
            link_path "$skill" "$skills/${skill##*/}"
            case "$link_state" in
                linked) linked=$((linked + 1)) ;;
                already) already=$((already + 1)) ;;
                skipped) skipped=$((skipped + 1)) ;;
            esac
        done
    else
        action "Link skills from \"$repo/skills\" after cloning; counts are not available yet."
    fi
    link_path "$rules_src" "$rules_dst" \
        "Skip \"$rules_dst\": add the rules by hand by appending the contents of \"$rules_src\" to it."
    if regular_dir "${old_rules%/*}" && [ -L "$old_rules" ] &&
        { [ "$old_rules" -ef "$rules_src" ] || [ "$(readlink "$old_rules" && printf '.')" = "$rules_src"$'\n.' ]; }; then
        action "Remove link \"$old_rules\" to \"$rules_src\"."
        [ "$dry_run" = yes ] || rm "$old_rules" || fail "Could not remove link \"$old_rules\"."
    fi
    clean_links "$HOME/.agents/skills"
    clean_links "$gemini/skills"
    if exists "$gemini/$rule" && ! { [ -L "$rules_dst" ] && [ "$rules_dst" -ef "$rules_src" ]; }; then
        printf 'You can delete "%s" and the @./%s line in "%s".\n' "$gemini/$rule" "$rule" "$rules_dst"
    fi
    printf 'Skills: %s %s, %s already linked, %s skipped.\n' "$linked" "$verb" "$already" "$skipped"
}

main "$@"
