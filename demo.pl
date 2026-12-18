/*  Prints a proctoring schedule for the sample week in examples.pl.

        swipl demo.pl
*/

:- initialization(main, main).
:- consult(ta_proctoring).
:- consult(examples).

main :-
    example_tas(TAs),
    example_teaching(Teaching),
    example_quizzes(Quizzes),
    (   assign_proctors(TAs, Quizzes, Teaching, Schedule)
    ->  format("Proctoring schedule~n~n"),
        forall(member(proctors(quiz(Course, Day, Slot, _), Proctors), Schedule),
               ( atomic_list_concat(Proctors, ', ', Names),
                 format("  ~w~t~10|~w, slot ~w~t~26|~w~n", [Course, Day, Slot, Names]) )),
        aggregate_all(count, assign_proctors(TAs, Quizzes, Teaching, _), Count),
        format("~n~D valid assignments in total.~n", [Count])
    ;   format("No valid assignment exists.~n")
    ).
