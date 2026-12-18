# TA proctor scheduler in Prolog

Assigns teaching assistants to proctor quizzes around their teaching timetable and days off. You give it the TAs, the weekly teaching schedule and the quizzes. Prolog's backtracking does the search, and every valid assignment comes back as a separate solution.

This was a team project (Team 127) for a programming‑languages course at the German University in Cairo, spring 2024.

```
$ swipl demo.pl
Proctoring schedule

  csen403 sat, slot 2     bassem, dina
  csen401 sat, slot 2     hana
  math203 mon, slot 3     amina, farid, hana
  dmet502 wed, slot 4     dina, farid

144,000 valid assignments in total.
```

## The problem

Each TA has one day off a week. Each teaching day has five slots, and in each slot some TAs are teaching. Each quiz has a day, a slot and a number of proctors it needs. A valid assignment respects three rules:

- A TA never proctors on their day off.
- A TA never proctors during a slot they teach.
- A TA proctors at most one quiz in any slot.

## Representation

| Term | Meaning |
|---|---|
| `ta(Name, DayOff)` | A TA and their day off |
| `day(Day, [Slot1, …, Slot5])` | The TAs teaching in each slot of a day |
| `quiz(Course, Day, Slot, Count)` | A quiz needing `Count` proctors |
| `proctors(Quiz, TAs)` | One line of the answer |

```prolog
?- assign_proctors(AllTAs, Quizzes, TeachingSchedule, ProctoringSchedule).
```

## How it works

1. **`free_schedule/3`** turns the teaching schedule into a free schedule. For each day it keeps the TAs who are working (`findall` over the TAs whose day off is different). Then, for each slot, it removes the TAs who are teaching (`subtract/3`).
2. **`assign_quiz/3`** looks up the quiz's day and slot, checks that enough TAs are free, and picks an ordered selection of them with repeated `select/3`. Backtracking into it enumerates every choice.
3. **`assign_quizzes/3`** assigns the quizzes one by one. After each one, **`mark_busy/5`** removes the chosen TAs from that day and slot, so a later quiz at the same time can't use them.
4. **`assign_proctors/4`** builds the free schedule once, with a cut so that alternative orderings of the free lists don't produce duplicate answers, then runs the assignment.

If a quiz can't be staffed, the query fails. On backtracking you get every valid assignment, which is how the demo counts them with `aggregate_all(count, …)`.

## Run it

Install [SWI‑Prolog](https://www.swi-prolog.org/), then:

```bash
swipl demo.pl                                          # print a schedule for the sample week
swipl -g run_tests -t halt tests/test_ta_proctoring.pl # run the tests
```

Or load it and query it yourself:

```prolog
?- consult(ta_proctoring), consult(examples).
?- example_tas(T), example_teaching(S), example_quizzes(Q), assign_proctors(T, Q, S, P).
```

## Tests

The plunit suite checks the following:

- The free schedule drops TAs on their day off and TAs who are teaching.
- Every one of the sample week's 144,000 solutions obeys all three rules.
- Three free TAs and a quiz needing two give exactly 6 ordered answers.
- Two quizzes in the same slot never share a proctor.
- The query fails when too few TAs are free.

GitHub Actions runs the suite on every push. The first commit in this repository is the original submission. The current version has the same predicates and gives the same answers, in the same order, on the sample week and on 40 random quiz sets, with clearer names and comments.

## Files

```
ta_proctoring.pl             the scheduler
examples.pl                  sample TAs, teaching schedule and quizzes
demo.pl                      prints a schedule for the sample week
tests/test_ta_proctoring.pl  plunit tests
```
