/*  Assigning teaching assistants to proctor quizzes.

    Data
      ta(Name, DayOff)            a TA and their weekly day off
      day(Day, Slots)             a teaching day; Slots lists, for each of the
                                  day's slots, the TAs teaching in it
      quiz(Course, Day, Slot, N)  a quiz that needs N proctors

    Main predicate
      assign_proctors(+AllTAs, +Quizzes, +TeachingSchedule, -ProctoringSchedule)

    A TA can proctor a quiz only if it is not their day off and they are not
    teaching in that slot. A TA can proctor at most one quiz per slot.
    ProctoringSchedule is a list of proctors(Quiz, TAs). On backtracking,
    every valid assignment is produced.
*/

%!  free_schedule(+AllTAs, +TeachingSchedule, -FreeSchedule)
%
%   For every day and slot, the TAs who are free: working that day and not
%   teaching in that slot. Each slot's list is a permutation of the free TAs,
%   so backtracking produces every ordering.
free_schedule(_, [], []).
free_schedule(AllTAs, [day(Day, Teaching) | Days], [day(Day, Free) | FreeDays]) :-
    working_on(Day, AllTAs, Working),
    free_slots(Working, Teaching, Free),
    free_schedule(AllTAs, Days, FreeDays).

%   The names of the TAs whose day off is not Day, in their original order.
working_on(Day, AllTAs, Names) :-
    findall(Name, (member(ta(Name, DayOff), AllTAs), DayOff \== Day), Names).

free_slots(_, [], []).
free_slots(Working, [Teaching | Slots], [Free | FreeSlots]) :-
    subtract(Working, Teaching, Available),
    permutation(Available, Free),
    free_slots(Working, Slots, FreeSlots).

%!  assign_quiz(+Quiz, +FreeSchedule, -AssignedTAs)
%
%   Chooses the quiz's number of proctors, in order, from the TAs free in its
%   day and slot. Fails if too few are free.
assign_quiz(quiz(_, Day, Slot, Count), FreeSchedule, AssignedTAs) :-
    memberchk(day(Day, FreeSlots), FreeSchedule),
    nth1(Slot, FreeSlots, Free),
    length(Free, Available),
    Available >= Count,
    length(AssignedTAs, Count),
    choose(AssignedTAs, Free).

%   choose(?Chosen, +From): Chosen is an ordered selection of distinct items of From.
choose([], _).
choose([X | Xs], From) :-
    select(X, From, Rest),
    choose(Xs, Rest).

%!  assign_quizzes(+Quizzes, +FreeSchedule, -ProctoringSchedule)
%
%   Assigns proctors quiz by quiz. Once TAs are assigned, they are no longer
%   free in that slot, so they cannot proctor a second quiz at the same time.
assign_quizzes([], _, []).
assign_quizzes([Quiz | Quizzes], FreeSchedule, [proctors(Quiz, TAs) | Rest]) :-
    assign_quiz(Quiz, FreeSchedule, TAs),
    Quiz = quiz(_, Day, Slot, _),
    mark_busy(Day, Slot, TAs, FreeSchedule, Updated),
    assign_quizzes(Quizzes, Updated, Rest).

%   mark_busy(+Day, +Slot, +TAs, +FreeSchedule, -Updated): removes TAs from
%   the free list of Day's Slot.
mark_busy(Day, Slot, TAs, FreeSchedule, Updated) :-
    selectchk(day(Day, Slots), FreeSchedule, day(Day, NewSlots), Updated),
    nth1(Slot, Slots, Free, OtherSlots),
    subtract(Free, TAs, StillFree),
    nth1(Slot, NewSlots, StillFree, OtherSlots).

%!  assign_proctors(+AllTAs, +Quizzes, +TeachingSchedule, -ProctoringSchedule)
%
%   The free schedule is fixed to its first ordering; the quiz assignments
%   then enumerate every valid choice of proctors.
assign_proctors(AllTAs, Quizzes, TeachingSchedule, ProctoringSchedule) :-
    free_schedule(AllTAs, TeachingSchedule, FreeSchedule),
    !,
    assign_quizzes(Quizzes, FreeSchedule, ProctoringSchedule).
