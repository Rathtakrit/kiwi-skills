#!/usr/bin/env bash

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
    local url=$1
    url=${url%/}
    printf '%s' "${url%.git}"
}

wrong_repo() {
    fail "\"$repo\" is not a checkout of \"$repo_url\". Move the folder aside and run again."
}

get_repo() {
    local inside prefix origin expected actual branch base upstream status
    if ! exists "$repo"; then
        action "Clone \"$repo_url\" into \"$repo\"."
        if [ "$dry_run" = yes ]; then
            repo_missing=yes
            return
        fi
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
                # Git can record an absolute origin when cloning a relative local path.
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

check_dir() {
    if exists "$1" && { [ -L "$1" ] || [ ! -d "$1" ]; }; then
        fail "\"$1\" is not a regular directory. Move it aside and run again."
    fi
}

check_skill_dirs() {
    check_dir "$gemini_home"
    check_dir "$agents_home"
    check_dir "$gemini_skills"
    check_dir "$agents_skills"
}

make_dir() {
    local dir=$1 parent
    [ -d "$dir" ] && return 0
    parent=${dir%/*}
    if [ ! -d "$parent" ]; then
        action "Create directory \"$parent\"."
        if [ "$dry_run" = no ]; then
            mkdir "$parent" || fail "Could not create directory \"$parent\"."
        fi
    fi
    action "Create directory \"$dir\"."
    if [ "$dry_run" = no ]; then
        mkdir "$dir" || fail "Could not create directory \"$dir\"."
    fi
}

read_target() {
    # Keep trailing newlines in the link target, if any.
    target=$(readlink "$1" </dev/null && printf '.') || fail "Could not read the link \"$1\"."
    target=${target%$'\n.'}
}

is_our_link() {
    [ -L "$1" ] || return 1
    read_target "$1"
    [ "$target" = "$2" ]
}

skip_skill() {
    local path
    for path in "$@"; do
        if exists "$path"; then
            printf 'Skipping skill: leaving existing path "%s" untouched.\n' "$path" >&2
        fi
    done
    skipped=$((skipped + 1))
}

link_skill() {
    local src=$1 name=${1##*/} target g a gemini_ok=no
    g=$gemini_skills/$name
    a=$agents_skills/$name
    if is_our_link "$g" "$src" || is_our_link "$a" "$src"; then
        already=$((already + 1))
        return
    fi
    if exists "$g" || exists "$a"; then
        skip_skill "$g" "$a"
        return
    fi
    if [ "$have_gemini" = yes ]; then
        if [ "$dry_run" = yes ]; then
            make_dir "$gemini_skills"
            action "Ask Gemini to link \"$src\" at \"$g\"; if no link appears and both paths are free, link it at \"$a\"."
            linked=$((linked + 1))
            return
        fi
        make_dir "$gemini_skills"
        if exists "$g" || exists "$a"; then
            skip_skill "$g" "$a"
            return
        fi
        action "Ask Gemini to link \"$src\" at \"$g\"."
        if gemini skills link "$src" --consent </dev/null; then
            gemini_ok=yes
        fi
        check_skill_dirs
        if [ "$gemini_ok" = yes ] && exists "$g"; then
            linked=$((linked + 1))
            return
        fi
    fi
    if exists "$g" || exists "$a"; then
        skip_skill "$g" "$a"
        return
    fi
    if [ "$dry_run" = no ]; then
        make_dir "$agents_skills"
    fi
    action "Link \"$src\" at \"$a\"."
    if [ "$dry_run" = no ]; then
        if exists "$g" || exists "$a"; then
            skip_skill "$g" "$a"
            return
        fi
        ln -s "$src" "$a" || fail "Could not link \"$a\"."
    fi
    linked=$((linked + 1))
}

link_skills() {
    local skill path target
    check_skill_dirs
    if [ "$repo_missing" = yes ]; then
        action "Link the skills from \"$repo/skills\" into Gemini."
        return
    fi
    for skill in "$repo"/skills/*; do
        [ -f "$skill/SKILL.md" ] || continue
        link_skill "$skill"
    done
    for path in "$gemini_skills"/* "$agents_skills"/*; do
        [ -L "$path" ] || continue
        read_target "$path"
        case "$target" in
            "$repo/skills/"*)
                if [ ! -e "$target" ]; then
                    action "Remove the stale link \"$path\" to \"$target\"."
                    if [ "$dry_run" = no ]; then
                        rm "$path" || fail "Could not remove the stale link \"$path\"."
                    fi
                fi
                ;;
        esac
    done
}

update_config() {
    local js
    IFS= read -r -d '' js <<'NODE' || :
const fs = require('fs');
const path = require('path');
const { TextDecoder } = require('util');
const [home, source, dryRun, repoMissing] = process.argv.slice(1);
const dry = dryRun === 'yes';
const settingsPath = path.join(home, 'settings.json');
const rulesPath = path.join(home, 'kiwi-skills-rules.md');
const geminiPath = path.join(home, 'GEMINI.md');
const importLine = '@./kiwi-skills-rules.md';
let operation = '';

function action(message) {
    console.log((dry ? 'WOULD ' : '') + message);
}

function fileAt(name) {
    let stat;
    try {
        stat = fs.lstatSync(name);
    } catch (error) {
        if (error.code === 'ENOENT') return null;
        throw error;
    }
    if (!stat.isFile()) throw new Error(`"${name}" is not a regular file; leaving it alone.`);
    return { bytes: fs.readFileSync(name), stat };
}

function timestamp(date) {
    const pad = n => String(n).padStart(2, '0');
    return `${date.getFullYear()}${pad(date.getMonth() + 1)}${pad(date.getDate())}-` +
        `${pad(date.getHours())}${pad(date.getMinutes())}${pad(date.getSeconds())}`;
}

function backup(name) {
    const now = Date.now();
    for (let offset = 0; ; offset += 1000) {
        const dest = `${name}.bak-${timestamp(new Date(now + offset))}`;
        try {
            fs.copyFileSync(name, dest, fs.constants.COPYFILE_EXCL);
        } catch (error) {
            if (error.code === 'EEXIST') continue;
            throw error;
        }
        action(`Back up "${name}" to "${dest}".`);
        return;
    }
}

function replace(name, old, bytes, message) {
    if (dry) {
        if (old) action(`Back up "${name}".`);
        action(message);
        return;
    }
    try {
        fs.mkdirSync(home);
    } catch (error) {
        if (error.code !== 'EEXIST' || !fs.lstatSync(home).isDirectory()) throw error;
    }
    const dir = fs.mkdtempSync(path.join(home, '.kiwi-skills-'));
    const temp = path.join(dir, 'new');
    try {
        const fd = fs.openSync(temp, 'wx', old ? 0o600 : 0o666);
        try {
            fs.writeFileSync(fd, bytes);
            if (old) fs.fchmodSync(fd, old.stat.mode & 0o7777);
        } finally {
            fs.closeSync(fd);
        }
        if (old) {
            const current = fs.lstatSync(name);
            if (current.dev !== old.stat.dev || current.ino !== old.stat.ino ||
                current.ctimeMs !== old.stat.ctimeMs || current.size !== old.stat.size) {
                throw new Error(`"${name}" changed while it was being updated; leaving it alone.`);
            }
            backup(name);
            fs.renameSync(temp, name);
        } else {
            // Publish a new file without replacing a path created in the meantime.
            fs.linkSync(temp, name);
        }
        action(message);
    } finally {
        try {
            fs.unlinkSync(temp);
        } catch (error) {
            if (error.code !== 'ENOENT') throw error;
        }
        fs.rmdirSync(dir);
    }
}

function object(value) {
    return value !== null && typeof value === 'object' && !Array.isArray(value);
}

function updateSettings() {
    operation = `Could not update "${settingsPath}"`;
    const old = fileAt(settingsPath);
    let settings;
    try {
        settings = old ? JSON.parse(new TextDecoder('utf-8', { fatal: true, ignoreBOM: true }).decode(old.bytes)) : {};
        if (!object(settings)) throw new Error('the top level must be an object');
        if (settings.context === undefined) settings.context = {};
        if (!object(settings.context)) throw new Error('"context" must be an object');
        const value = settings.context.fileName;
        let names;
        if (value === undefined) names = [];
        else if (typeof value === 'string') names = [value];
        else if (Array.isArray(value)) names = value;
        else throw new Error('"context.fileName" must be a string or list');
        const missing = ['AGENTS.md', 'GEMINI.md'].filter(name => !names.includes(name));
        if (Array.isArray(value) && missing.length === 0) return;
        settings.context.fileName = names.concat(missing);
    } catch (error) {
        throw new Error(`${error.message}. The file was not changed. Edit it by hand: make it valid JSON and add ` +
            '"AGENTS.md" and "GEMINI.md" to the "context.fileName" list.');
    }
    replace(settingsPath, old, JSON.stringify(settings, null, 2) + '\n',
        `Set the context file names in "${settingsPath}".`);
}

function updateRules() {
    operation = `Could not update "${rulesPath}"`;
    const oldRules = fileAt(rulesPath);
    if (repoMissing === 'yes') {
        if (oldRules) action(`Back up "${rulesPath}" if the new rules differ.`);
        action(`Copy "${source}" to "${rulesPath}" if needed.`);
    } else {
        const rules = fs.readFileSync(source);
        if (!oldRules || !oldRules.bytes.equals(rules)) {
            replace(rulesPath, oldRules, rules, `Copy "${source}" to "${rulesPath}".`);
        }
    }

    operation = `Could not update "${geminiPath}"`;
    const oldGemini = fileAt(geminiPath);
    // Latin-1 lets us match a whole line without changing any other bytes.
    const text = oldGemini ? oldGemini.bytes.toString('latin1') : '';
    let found = false;
    const cleaned = text.replace(/[^\n]*\n|[^\n]+$(?![\s\S])/g, line => {
        if (line !== importLine && line !== importLine + '\n' && line !== importLine + '\r\n') return line;
        if (found) return '';
        found = true;
        return line;
    });
    if (found && cleaned === text) return;
    const next = found ? cleaned : text + (text && !text.endsWith('\n') ? '\n' : '') + importLine + '\n';
    replace(geminiPath, oldGemini, Buffer.from(next, 'latin1'),
        found ? `Remove duplicate rules imports from "${geminiPath}".` : `Add the rules import to "${geminiPath}".`);
}

try {
    updateSettings();
    updateRules();
} catch (error) {
    console.error(`${operation}: ${error.message}`);
    process.exitCode = 1;
}
NODE
    node -e "$js" -- "$gemini_home" "$repo/gemini/GEMINI.md" "$dry_run" "$repo_missing" </dev/null
}

main() {
    local dry_run=no repo_missing=no have_gemini=no linked=0 already=0 skipped=0
    local default_url=https://github.com/Rathtakrit/kiwi-skills repo_url repo
    local gemini_home agents_home gemini_skills agents_skills tool
    if [ "$#" -eq 1 ] && [ "$1" = --dry-run ]; then
        dry_run=yes
    elif [ "$#" -ne 0 ]; then
        printf 'Usage: setup.sh [--dry-run]\n' >&2
        exit 2
    fi
    set -u
    shopt -s nullglob dotglob
    for tool in git node; do
        command -v "$tool" >/dev/null || fail "Missing \"$tool\" on PATH."
    done
    [ -n "${HOME:-}" ] || fail 'HOME is not set.'
    repo_url=${KIWI_SKILLS_URL:-$default_url}
    repo=$HOME/kiwi-skills
    gemini_home=$HOME/.gemini
    agents_home=$HOME/.agents
    gemini_skills=$gemini_home/skills
    agents_skills=$agents_home/skills
    if command -v gemini >/dev/null; then
        have_gemini=yes
    fi

    get_repo
    link_skills
    update_config || exit 1
    if [ "$dry_run" = yes ]; then
        if [ "$repo_missing" = yes ]; then
            printf 'Skills: would link after cloning; counts are not available yet.\n'
        else
            printf 'Skills in the current checkout: %s would link, %s already linked, %s skipped.\n' "$linked" "$already" "$skipped"
        fi
    else
        printf 'Skills: %s linked now, %s already linked, %s skipped.\n' "$linked" "$already" "$skipped"
    fi
}

main "$@"
