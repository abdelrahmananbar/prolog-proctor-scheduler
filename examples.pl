/*  A sample week: eight TAs, six teaching days with five slots each, and
    four quizzes. All names are made up.
*/

example_tas([
    ta(amina, sat), ta(bassem, sun), ta(dina, mon),  ta(farid, tue),
    ta(hana, wed),  ta(karim, thu),  ta(lina, sat),  ta(omar, sun)
]).

%   For each day, the TAs teaching in slots 1 to 5.
example_teaching([
    day(sat, [[bassem, dina], [farid], [], [karim, hana], [omar]]),
    day(sun, [[amina], [dina, farid], [hana], [], [karim, lina]]),
    day(mon, [[farid, hana], [amina, omar], [bassem], [lina], []]),
    day(tue, [[], [dina, karim], [amina, lina], [omar], [bassem, hana]]),
    day(wed, [[karim], [], [dina, omar], [amina, bassem], [farid, lina]]),
    day(thu, [[dina, lina], [hana], [], [farid, omar], [amina]])
]).

example_quizzes([
    quiz(csen403, sat, 2, 2),
    quiz(csen401, sat, 2, 1),
    quiz(math203, mon, 3, 3),
    quiz(dmet502, wed, 4, 2)
]).
