% facts.pl - knowledge base (diseases, symptoms, certainty factors)

:- dynamic patient_has/1.      % filled at run time from the user's answers

disease(malaria).
disease(typhoid).
disease(influenza).

% symptom_cf(Disease, Symptom, CertaintyFactor)
symptom_cf(malaria, fever,         0.9).
symptom_cf(malaria, chills,        0.9).
symptom_cf(malaria, sweating,      0.7).
symptom_cf(malaria, headache,      0.6).
symptom_cf(malaria, fatigue,       0.5).
symptom_cf(malaria, muscle_pain,   0.5).
symptom_cf(malaria, nausea,        0.4).
symptom_cf(malaria, vomiting,      0.4).

symptom_cf(typhoid, fever,            0.9).
symptom_cf(typhoid, abdominal_pain,   0.8).
symptom_cf(typhoid, loss_of_appetite, 0.7).
symptom_cf(typhoid, headache,         0.6).
symptom_cf(typhoid, diarrhoea,        0.5).
symptom_cf(typhoid, fatigue,          0.5).
symptom_cf(typhoid, nausea,           0.4).

symptom_cf(influenza, cough,        0.9).
symptom_cf(influenza, fever,        0.8).
symptom_cf(influenza, sore_throat,  0.7).
symptom_cf(influenza, muscle_pain,  0.7).
symptom_cf(influenza, runny_nose,   0.6).
symptom_cf(influenza, fatigue,      0.6).
symptom_cf(influenza, headache,     0.5).
symptom_cf(influenza, chills,       0.5).

core_threshold(0.7).   % CF >= 0.7  => core symptom (approach 1)
cert_threshold(0.6).   % certainty >= 0.6 => diagnosis (approach 2)

all_symptoms(Symptoms) :-
    setof(S, D^C^symptom_cf(D, S, C), Symptoms).