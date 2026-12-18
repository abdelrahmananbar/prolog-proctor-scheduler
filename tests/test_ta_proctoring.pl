/*  swipl -g run_tests -t halt tests/test_ta_proctoring.pl  */

:- use_module(library(plunit)).
:- prolog_load_context(directory, Dir),
   atom_concat(Dir, '/../ta_proctoring.pl', Main), consult(Main),
   atom_concat(Dir, '/../examples.pl', Examples), consult(Examples).

%   A TA is free for a quiz if it is not their day off and they are not teaching then.
free_for(TAs, Teaching, quiz(_, Day, Slot, _), TA) :-
    member(ta(TA, Off), TAs), Off \== Day,
    member(day(Day, Slots), Teaching), nth1(Slot, Slots, Busy),
    \+ memberchk(TA, Busy).

valid(TAs, Teaching, Schedule) :-
    forall(member(proctors(Quiz, Proctors), Schedule),
           ( Quiz = quiz(_, _, _, N),
             length(Proctors, N),
             sort(Proctors, Unique), length(Unique, N),
             forall(member(P, Proctors), free_for(TAs, Teaching, Quiz, P)) )),
    % nobody proctors two quizzes at the same time
    forall(( member(proctors(quiz(C1, D, S, _), P1), Schedule),
             member(proctors(quiz(C2, D, S, _), P2), Schedule), C1 @< C2 ),
           ( intersection(P1, P2, []) )).

:- begin_tests(free_schedule).

test(removes_day_off_and_teaching_tas) :-
    free_schedule([ta(a, sat), ta(b, sun), ta(c, mon)],
                  [day(sat, [[b], []]), day(sun, [[], [c]])], Free), !,
    Free == [day(sat, [[c], [b, c]]), day(sun, [[a, c], [a]])].

test(enumerates_orderings, [all(F == [[[a, b]], [[b, a]]])]) :-
    free_schedule([ta(a, mon), ta(b, mon)], [day(sat, [[]])], [day(sat, F)]).

:- end_tests(free_schedule).

:- begin_tests(assign_proctors).

test(sample_week_has_a_valid_schedule) :-
    example_tas(TAs), example_teaching(T), example_quizzes(Q),
    assign_proctors(TAs, Q, T, Schedule), !,
    valid(TAs, T, Schedule).

test(every_solution_is_valid) :-
    example_tas(TAs), example_teaching(T), example_quizzes(Q),
    forall(assign_proctors(TAs, Q, T, Schedule), valid(TAs, T, Schedule)).

test(counts_ordered_choices, [true(N == 6)]) :-
    % three free TAs, two proctors: 3 * 2 ordered choices
    aggregate_all(count,
        assign_proctors([ta(a, mon), ta(b, mon), ta(c, mon)], [quiz(x, sat, 1, 2)],
                        [day(sat, [[]])], _), N).

test(same_slot_quizzes_share_no_proctors, [nondet]) :-
    assign_proctors([ta(a, mon), ta(b, mon)], [quiz(x, sat, 1, 1), quiz(y, sat, 1, 1)],
                    [day(sat, [[]])], [proctors(_, [P1]), proctors(_, [P2])]),
    P1 \== P2.

test(fails_when_too_few_tas_are_free, [fail]) :-
    assign_proctors([ta(a, mon), ta(b, sat)], [quiz(x, sat, 1, 2)], [day(sat, [[]])], _).

test(fails_when_the_only_free_ta_is_taken, [fail]) :-
    assign_proctors([ta(a, mon)], [quiz(x, sat, 1, 1), quiz(y, sat, 1, 1)], [day(sat, [[]])], _).

:- end_tests(assign_proctors).
