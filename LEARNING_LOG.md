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

### 2026-01-15 — Exemple: registrar el progrés d'un hàbit de tipus quantitat

**Què hem fet**
Hem afegit un endpoint per registrar el progrés diari d'un hàbit de quantitat (per exemple, aigua beguda) i una taula `habit_logs` que desa una fila per hàbit i dia.

**Problema que resolia**
Els hàbits de tipus quantitat no es poden modelar com un simple complert/no complert: cal desar un valor i comparar-lo amb l'objectiu.

**Alternatives valorades**
- Una taula per cada tipus d'hàbit: model molt explícit, però duplica estructura i complica les consultes.
- Una sola taula `habit_logs` amb una columna `value` numèrica: més senzilla i fàcil d'agregar, però el significat del valor depèn del tipus d'hàbit.
- **Triada:** una sola taula, perquè simplifica les consultes d'historial i estadístiques, i el tipus d'hàbit ja viu a la taula `habits`.

**Conceptes nous**
- Constraint `UNIQUE (habit_id, date)`: evita dos registres per al mateix hàbit i dia a nivell de base de dades, no només a l'aplicació.
- Validació de l'entrada amb un esquema: es rebutgen valors negatius abans d'arribar a la base de dades.

**Problemes trobats**
- Vaig desar la data amb la zona horària del servidor i els registres de la nit sortien el dia següent → s'ha decidit desar el dia com a `DATE` calculat segons la zona de l'usuari.

**Què n'he entès**
_(Aquí escriuria jo, de memòria, com funciona i per què està fet així.)_

**Pendent de repassar**
- Com tractar canvis d'horari d'estiu en els càlculs de ratxa.

**Candidat al portfolio?** Sí
Repte: modelar hàbits de tipus diferents amb un esquema únic i dates segons la zona de l'usuari.