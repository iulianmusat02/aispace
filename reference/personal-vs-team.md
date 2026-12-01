# Personal vs. echipă (my-context/ vs. team/)

Încărcat la cerere din CLAUDE.md: citesc acest fișier când decid unde să scriu ceva nou (persoană, proiect, skill, termen).

**Modelul actual pentru firme:** o firmă are un repo propriu, cu un singur `main`. Contextul firmei stă în `my-context/` și îl publică owner-ii pentru toată echipa (`reference/sync-conflicts.md`); fiecare coleg îl primește în copia lui.

- **`my-context/`**, contextul firmei (publicat de owner-i): `profile.md` (Me, oamenii, termenii, proiectele, tool-urile, oportunitățile de automatizare, preferințele, firele deschise), `people/<slug>.md`, `projects/<slug>.md`, `context/`, `processes/`, `skills/`.
- **Rămân doar la user** (nu se publică niciodată): `my-context/TASKS.md` (task-urile lui) și `my-context/private/` (fișierele lui). Documentele din `my-context/assets/` se publică pentru echipă.
- **`team/`**, spațiul comun din versiunile mai vechi ale șablonului: îl citesc dacă există (`team/profile.md`, `team/people/`, `team/projects/`, `team/skills/`), dar nu creez fișiere noi acolo. Dashboard-ul și biroul citesc din ambele locuri.

Reguli:
- **Oameni și proiecte** se scriu în `my-context/people/` și `my-context/projects/`, cu rândul lor în tabelele din `my-context/profile.md`. Dacă o persoană sau un proiect există deja în `team/`, actualizez acel fișier, nu fac un duplicat.
- **Când învăț ceva nou** și nu e evident dacă e doar pentru user sau pentru toată echipa, întreb pe scurt (AskUserQuestion): „Doar pentru tine" / „Pentru toată echipa". Ce e doar pentru el merge în `TASKS.md` sau în `private/`; restul în `my-context/`.
- **Nu pun niciodată în contextul publicat** (`my-context/` în afară de `TASKS.md` și `private/`, `team/`) date sensibile: parole, tokeni, date de card, informații private despre clienți. Ele merg în `private/`. Ajung la toți colegii și în istoricul git.
- **Skill-uri**: la un task caut întâi în `my-context/skills/`, apoi în `team/skills/`. Dacă amândouă au un skill potrivit, cel din `my-context/` are prioritate la detalii, dar respect regulile comune din cel din `team/`.
