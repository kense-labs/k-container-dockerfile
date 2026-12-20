---- MODULE Contract ----
\* sync: 0a5a80db1149b20189dfe60ec1b9ef752190acf6
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@0a5a80d
\* anchor accepted: verification/model.k:5@0a5a80d
\* anchor post: verification/model.k:5@0a5a80d
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,9,10,11,12,13,16}
Observed == {1,2,9,10,11,12,13,16}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@0a5a80d
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
