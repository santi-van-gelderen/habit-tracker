# LEARNING_LOG

> Plantilla per copiar a l'arrel de cada projecte (renombrant-la a `LEARNING_LOG.md`).
> Font de veritat: `training-plan/plantilla-LEARNING_LOG.md`.

## Com fer-lo servir

- Una entrada **per funcionalitat acabada** (no per dia).
- Les entrades noves van **a dalt**, les més antigues a sota.
- Claude Code **proposa** l'entrada i jo l'aprovo i la retoco. Les respostes a "Què n'he entès" les escric jo, amb les meves paraules.
- Aquest fitxer és el pont cap al Project mentor: en acabar una funcionalitat, enganxo l'entrada allà per fer-ne el repàs.
- De les entrades més sòlides sortiran els textos del portfolio.

---

## Plantilla d'entrada (copiar i omplir)

```markdown
### [Data] — [Nom de la funcionalitat]

**Què hem fet**
Resum en 2 o 3 línies.

**Problema que resolia**
Per què calia aquesta funcionalitat.

**Alternatives valorades**
- Opció A: avantatges / inconvenients.
- Opció B: avantatges / inconvenients.
- **Triada:** quina i per què.

**Conceptes nous**
- Concepte: explicació breu amb les meves paraules.

**Problemes trobats**
- Problema → com es va resoldre.

**Què n'he entès** (escrit per mi, sense mirar res)
Explicació breu de com funciona i per què està fet així.

**Pendent de repassar**
- Coses que encara no domino del tot.

**Candidat al portfolio?** Sí / No
Si és sí: quin repte il·lustra.
```

---

## Entrades

### 2026-11-28 — Esquema inicial de la base de dades i restriccions

**Què hem fet**
Hem creat `db/schema.sql` amb les taules `users`, `habits` i `habit_logs`, i `db/seed.sql` amb dades de prova (4 hàbits, 2 usuaris i casos de ratxa). Hem provat de violar les restriccions a propòsit i hem afegit un `CHECK` perquè el nom d'un hàbit no pugui estar buit.

**Problema que resolia**
Calia un model de dades que garantís la integritat per si mateix, sense dependre només de l'aplicació, i unes dades de prova amb casos útils per a les consultes de ratxa.

**Alternatives valorades**
- Com representar que un hàbit s'ha complert:
  - Existència de fila (triada): simple, i les consultes de ratxa i compliment són directes. Els altres tipus d'hàbit exigiran una migració.
  - Fila amb columna `completed`: distingeix "no fet" de "no registrat", però no aporta res si no es creen files buides.
  - Columna `value` genèrica: prepara els altres tipus, però complica el model abans d'hora.
- Esborrar hàbits amb registres:
  - Bloquejar (comportament per defecte), cascada o arxivar. **Triada:** arxivar amb `archived_at` per a l'ús normal, i bloqueig a la base de dades com a xarxa de seguretat.
- Validar el nom buit:
  - Només al formulari o també a la base de dades. **Triada:** `CHECK` a la base de dades, i validació al formulari més endavant.

**Conceptes nous**
- Les claus foranes fan que l'ordre de creació i d'esborrat de les taules importi (de fet, l'ordre dels `DROP` és l'invers).
- `UNIQUE (habit_id, log_date)` impedeix duplicats a nivell de base de dades.
- `CHECK` valida una condició arbitrària sobre cada fila.
- `NULL` i `''` són coses diferents: `NOT NULL` accepta una cadena buida.
- `now()` retorna l'hora d'inici de la transacció, no la de cada fila.

**Problemes trobats**
- A Git Bash, `Get-Content` no existeix: cal usar `<` per enviar un fitxer a `psql`.
- La primera execució de `schema.sql` no va mostrar res perquè el fitxer no estava desat.

**Què n'he entès** (escrit per mi, sense mirar res)
- Hem creat la taula d'hàbits amb "NOT NULL", però no n'hi havia prou perquè això et permetia crear un hàbit amb el nom buit. NOT NULL només rebutja el valor NULL ("no hi ha valor"), i una cadena buida '' sí que és un valor.
Per resoldre-ho hem creat una constraint a la taula: CONSTRAINT habits_name_not_blank CHECK (length(trim(name)) > 0)

- Un log d'hàbit té referència a un hàbit: habit_id   UUID NOT NULL REFERENCES habits(id)
La part REFERENCES habits(id) (la clau forana) fa que l'hàbit no es pugui eliminar si hi ha logs, cosa que és correcte perquè això evita problemes d'esborrat de dades per error. "CASCADE" permetria eliminar un hàbit amb registres, ja que eliminaria aquest i els registres que té relacionats. En aquest cas, preferim no fer-ho perquè això permetria eliminar logs per error.
Per treure un hàbit que ja no vol, l'usuari l'arxiva amb archived_at: desapareix d'"Avui" però conserva l'historial

**Pendent de repassar**
- `trim` només treu espais, no tabuladors ni salts de línia.
- Decidir què passa en esborrar un compte d'usuari (potser `CASCADE`).
- Substituir els `DROP` per migracions quan hi hagi dades que no es puguin perdre.
- Quan un usuari esborra el seu compte, què hauria de passar amb els seus hàbits i registres?

**Candidat al portfolio?** No, de moment
És una base sòlida, però encara no és un repte per si sol. Pot guanyar valor combinat amb la ratxa o amb les migracions.