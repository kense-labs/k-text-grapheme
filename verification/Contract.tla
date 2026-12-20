---- MODULE Contract ----
\* sync: 3164569963018f8e6e4f2cda43c73c14bfb88b88
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@3164569
\* anchor accepted: verification/model.k:5@3164569
\* anchor post: verification/model.k:5@3164569
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,12,16}
Observed == {2,12,16}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@3164569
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
