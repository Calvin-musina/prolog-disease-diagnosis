% interface.pl - interactive questions using read/1

ask_all([]).
ask_all([S|Rest]) :-
    ask(S),
    ask_all(Rest).

ask(S) :-
    pretty(S, P),
    format("Do you have ~w? (yes./no.): ", [P]),
    read(Answer),
    (   Answer == yes -> assertz(patient_has(S))
    ;   Answer == no  -> true
    ;   format("Please answer yes. or no.~n"), ask(S)
    ).

start :-
    retractall(patient_has(_)),
    format("~n=== Disease Diagnosis System ===~n"),
    format("Answer with  yes.  or  no.  (include the full stop)~n~n"),
    all_symptoms(Symptoms),
    ask_all(Symptoms),
    report,
    format("~nWould you like an explanation? (yes./no.): "),
    read(Ans),
    (   Ans == yes -> explain_all ; true ),
    format("~nNote: this is a teaching demo, not medical advice.~n").

report :-
    format("~n--- Approach 1: all core symptoms present ---~n"),
    findall(D, diagnose_strict(D), Strict),
    (   Strict == []
    ->  format("No diagnosis: no disease has all its core symptoms present.~n")
    ;   forall(member(D, Strict), format("Diagnosis: ~w~n", [D]))
    ),
    format("~n--- Approach 2: certainty factors ---~n"),
    findall(C-D, diagnose_certain(D, C), Pairs),
    (   Pairs == []
    ->  format("No diagnosis: no disease reached the certainty threshold.~n")
    ;   keysort(Pairs, Asc), reverse(Asc, Desc),
        forall(member(C-D, Desc),
               ( Pct is round(C * 100),
                 format("Possible: ~w (certainty ~w%)~n", [D, Pct]) )),
        best_diagnosis(B, BC),
        BPct is round(BC * 100),
        format("Most likely: ~w (certainty ~w%)~n", [B, BPct])
    ).

% Optional helper for quick non-interactive checks
set_patient(List) :-
    retractall(patient_has(_)),
    forall(member(S, List), assertz(patient_has(S))).