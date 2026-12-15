% rules.pl - diagnosis rules (both approaches) + explanation

% ---------- Approach 1: ALL core symptoms present ----------
core_symptoms(Disease, Core) :-
    core_threshold(T),
    findall(S, (symptom_cf(Disease, S, CF), CF >= T), Core).

all_present([]).
all_present([S|Rest]) :-
    patient_has(S),
    all_present(Rest).

diagnose_strict(Disease) :-
    disease(Disease),
    core_symptoms(Disease, Core),
    all_present(Core).

% ---------- Approach 2: certainty factor ----------
weighted([], 0, 0).
weighted([S-CF|Rest], Matched, Total) :-
    weighted(Rest, M0, T0),
    Total is T0 + CF,
    (   patient_has(S) -> Matched is M0 + CF ; Matched = M0 ).

certainty(Disease, Certainty) :-
    findall(S-CF, symptom_cf(Disease, S, CF), Pairs),
    weighted(Pairs, Matched, Total),
    Certainty is Matched / Total.

diagnose_certain(Disease, Certainty) :-
    disease(Disease),
    certainty(Disease, Certainty),
    cert_threshold(T),
    Certainty >= T.

best_diagnosis(Disease, Certainty) :-
    findall(C-D, diagnose_certain(D, C), Pairs),
    Pairs \== [],
    keysort(Pairs, Sorted),
    last(Sorted, Certainty-Disease).

% ---------- Explanation facility ----------
pretty(Symptom, Pretty) :-
    atomic_list_concat(Parts, '_', Symptom),
    atomic_list_concat(Parts, ' ', Pretty).

explain(Disease) :-
    disease(Disease),
    format("~nWhy ~w?~n", [Disease]),
    format("  Symptoms you have that support it:~n"),
    (   \+ ( symptom_cf(Disease, S, _), patient_has(S) )
    ->  format("    (none)~n")
    ;   forall(( symptom_cf(Disease, S, CF), patient_has(S) ),
               ( pretty(S, P), format("    - ~w (CF ~2f)~n", [P, CF]) ))
    ),
    format("  Symptoms of ~w you did not report:~n", [Disease]),
    (   \+ ( symptom_cf(Disease, S, _), \+ patient_has(S) )
    ->  format("    (none)~n")
    ;   forall(( symptom_cf(Disease, S, CF), \+ patient_has(S) ),
               ( pretty(S, P), format("    - ~w (CF ~2f)~n", [P, CF]) ))
    ),
    certainty(Disease, C),
    Pct is round(C * 100),
    format("  Overall certainty: ~w%~n", [Pct]).

explain_all :-
    findall(D, ( diagnose_strict(D) ; diagnose_certain(D, _) ), Ds0),
    sort(Ds0, Ds),
    (   Ds == [] -> format("Nothing to explain: no diagnosis was made.~n")
    ;   forall(member(D, Ds), explain(D))
    ).