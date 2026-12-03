#!/usr/bin/env bash
# Pe scurt: înainte de fiecare cerere, aduce de pe GitHub ce au publicat colegii, ca să lucrez cu ultima versiune.
# UserPromptSubmit hook pentru repo-urile firmelor care folosesc AISpace (trunk-based, un singur main).
# Rulează la toată lumea, owner sau membru: aducerea cere doar drept de citire pe GitHub.
# Nu publică nimic: publicarea rămâne în sync-context.sh (Stop hook), doar la owner-i.
#   1. git fetch (cel mult o dată la 20 de secunde),
#   2. dacă sunt modificări noi: merge, cu modificările locale nepublicate puse deoparte și puse la loc (--autostash),
#   3. la conflict: oprește merge-ul (nimic nu rămâne pe jumătate) și îi spune lui Claude să urmeze reference/sync-conflicts.md.
# Fără rețea sau fără acces: nu spune nimic, reîncearcă la cererea următoare.
# Inactiv în repo-ul-șablon, ca sync-context.sh. Iese mereu cu 0.

trap 'exit 0' EXIT
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
export GIT_TERMINAL_PROMPT=0

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0
git check-ignore -q my-context/profile.md && exit 0          # dormant în șablon
git remote get-url origin >/dev/null 2>&1 || exit 0
GD=$(git rev-parse --git-dir 2>/dev/null) || exit 0
[ -e "$GD/MERGE_HEAD" ] && exit 0                            # un merge e deja în lucru (conflict în rezolvare)
BR=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
[ -n "$BR" ] && [ "$BR" != HEAD ] || exit 0

# cel mult o dată la 20 de secunde (sync-context.sh tocmai a adus, la sfârșitul turei de dinainte)
if [ -f "$GD/FETCH_HEAD" ]; then
  AGE=$(( $(date +%s) - $(stat -f %m "$GD/FETCH_HEAD" 2>/dev/null || stat -c %Y "$GD/FETCH_HEAD" 2>/dev/null || echo 0) ))
  [ "$AGE" -lt 20 ] && exit 0
fi
git fetch -q origin "$BR" >/dev/null 2>&1 || exit 0
git rev-parse -q --verify "origin/$BR" >/dev/null 2>&1 || exit 0
BEHIND=$(git rev-list --count "HEAD..origin/$BR" 2>/dev/null)
[ "${BEHIND:-0}" -gt 0 ] || exit 0

out() {  # $1 = mesaj pentru user, $2 = context pentru Claude (fără ghilimele sau backslash-uri)
  printf '{"systemMessage": "%s", "hookSpecificOutput": {"hookEventName": "UserPromptSubmit", "additionalContext": "%s"}}\n' "$1" "$2"
}

FILES=$(git diff --name-only "HEAD...origin/$BR" 2>/dev/null | head -8 | tr '\n' ' ' | tr -cd 'A-Za-z0-9._/ -' | cut -c1-300)
STASHED=$(git stash list 2>/dev/null | wc -l)
if ! git merge -q --no-edit --autostash "origin/$BR" >/dev/null 2>&1; then
  CONFLICTS=$(git diff --name-only --diff-filter=U 2>/dev/null | tr '\n' ' ' | tr -cd 'A-Za-z0-9._/ -' | cut -c1-300)
  git merge --abort >/dev/null 2>&1   # pune la loc și modificările puse deoparte
  if [ -n "$CONFLICTS" ]; then
    out "Colegii au publicat modificări care se suprapun cu ale tale. Le rezolvăm împreună." \
        "Inainte de raspuns: colegii au publicat pe GitHub modificari care intra in conflict cu cele locale (${CONFLICTS% }). Merge-ul a fost oprit, nimic nu e pe jumatate. Urmeaza reference/sync-conflicts.md: combina singur ce nu se contrazice, iar unde informatiile se suprapun lasa userul sa aleaga. Daca userul e membru, nu publica: rezolvarea ramane locala."
  else
    out "Nu am putut aduce modificările colegilor. Lucrez cu versiunea de pe calculatorul tău." \
        "Aducerea modificarilor de pe GitHub a esuat (de exemplu un fisier local nesalvat in Git ar fi fost suprascris). Spune-i userului, in limbaj simplu, ca lucrezi cu versiunea de pe calculatorul lui si ca /sync poate rezolva."
  fi
  exit 0
fi
if [ "$(git stash list 2>/dev/null | wc -l)" -gt "$STASHED" ]; then
  # modificările locale nu au mai putut fi puse la loc peste cele noi: sunt în stash, iar în fișiere au rămas
  # marcaje de conflict. Toate modificările locale urmărite de Git sunt în stash, deci readuc fișierele la versiunea adusă.
  git reset -q --hard HEAD >/dev/null 2>&1
  out "Am adus modificările colegilor. Ce schimbasei tu nepublicat am pus deoparte, ca să nu se piardă." \
      "Am adus de pe GitHub modificarile colegilor (${FILES% }), dar modificarile locale nepublicate ale userului se suprapuneau cu ele si au ramas in git stash. Spune-i userului si, cand vrea, aplica-le cu git stash pop, urmand reference/sync-conflicts.md."
  exit 0
fi
out "Am adus de pe GitHub modificările colegilor." \
    "Inainte de aceasta cerere am adus de pe GitHub modificarile publicate de colegi (${FILES% }). Lucreaza cu versiunea noua a acestor fisiere."
exit 0
