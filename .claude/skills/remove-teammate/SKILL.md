---
name: remove-teammate
description: Scoate din echipă pe cineva care pleacă din firmă: îi ia accesul de pe GitHub, îi marchează fișa ca plecat (fără s-o șteargă), întreabă cine îi preia proiectele și amintește de cheile și parolele de schimbat. Doar pentru owner-i. Folosește-l când userul scrie /remove-teammate sau spune că cineva pleacă din echipă.
---

# /remove-teammate — plecare din echipă

**Doar owner-i** (`reference/roluri.md`). Colegii noi se adaugă cu `/add-teammate`.

1. Întreb cine pleacă, dacă nu reiese deja. Cer confirmare explicită (AskUserQuestion) cu numele persoanei.
2. Scot accesul de pe GitHub (`gh api -X DELETE repos/<owner>/<repo>/collaborators/<utilizator>`), doar după confirmare.
3. În fișa lui pun `**Poate face push:** nu` și `**Stare:** a plecat` (nu șterg fișa: istoricul rămâne). Întreb cine preia proiectele și procesele pe care le deținea și actualizez legăturile.
4. Spun că orice cheie sau parolă la care avea acces trebuie schimbată.
