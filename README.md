# Prolog Disease-Diagnosis System

Assignment 2 (KRR): an interactive expert system in SWI-Prolog that diagnoses
**malaria**, **typhoid** and **influenza** from the symptoms a user reports.

## Run it
```
swipl diagnosis.pl
?- start.
```
Answer each question with `yes.` or `no.` (include the full stop, because the
program uses `read/1`).

## Sample queries (screenshots go in `/screenshots`)

| # | Approach | Patient answers "yes" to | Result |
|---|----------|--------------------------|--------|
| 1 | Strict (all core symptoms) – success | chills, fatigue, fever, headache, nausea, sweating | `malaria` |
| 2 | Strict – failure | headache, nausea | No diagnosis |
| 3 | Certainty factor – success | chills, fatigue, fever, headache, muscle pain | malaria, 69% |
| 4 | Certainty factor – failure | headache, nausea | No diagnosis |
| 5 | Overlap | cough, chills, fatigue, fever, headache, muscle pain, runny nose, sore throat | influenza 100% beats malaria 69% |

## Write-up

**Diseases modelled and why.** Malaria, typhoid and influenza are all common
causes of fever in Kenya and share many symptoms (fever, headache, fatigue,
chills, nausea, muscle pain). That overlap forces the rules to *distinguish*
between diseases instead of always returning one answer.

**How the diagnosis works.**
- *Facts:* `symptom_cf(Disease, Symptom, CF)` links each symptom to a disease
  with a certainty factor between 0 and 1. Patient facts (`patient_has/1`) are
  not pre-loaded; `start/0` asks about every symptom with `read/1` and asserts
  the "yes" answers.
- *Approach 1 (all symptoms):* a disease's **core symptoms** are those with
  CF ≥ 0.7. `all_present/1` recurses down that list and succeeds only if the
  patient has every one. `diagnose_strict/1` returns every disease that passes.
- *Approach 2 (enough symptoms / certainty):* `weighted/3` recurses over the
  disease's symptom–CF pairs, adding up the CFs of symptoms the patient has.
  Certainty = matched CF ÷ total CF. A disease is diagnosed if certainty ≥ 0.6,
  and `best_diagnosis/2` ranks the candidates so overlapping diseases are
  separated by confidence.
- *Explanation facility:* `explain/1` lists the symptoms that supported a
  diagnosis (with CFs), those the patient did not report, and the final
  certainty. `start/0` offers it after each diagnosis.

**Limitation and how to address it.** The CF values are hand-picked estimates
and are simply summed, which treats symptoms as independent and ignores
important context (region, season, symptom duration, test results). It can
therefore over- or under-rate a disease. This can be improved by deriving CFs
from clinical data or literature, combining them with a proper method such as
MYCIN's CF combination or Bayesian probabilities, and asking follow-up
questions (travel history, duration, lab tests).

*This is a teaching demo, not medical advice.*
