help1(_,[],[]).
help1(X,[ta(Y,Z)|T],[Y|R]):-
X\=Z,
help1(X,T,R).
help1(X,[ta(_,X)|T],Z):-
help1(X,T,Z).

mem(H,[H|_]).
mem(X,[_|T]):-mem(X,T).

help2([],_,[]).
help2([H|T],M,[H|R]):-
\+mem(H,M),
help2(T,M,R).
help2([H|T],M,R):-
mem(H,M),
help2(T,M,R).

help3(_,[],[]).
help3(Y,[H|T],[R|Z]):-
help2(Y,H,F),
permutation(F,R),
help3(Y,T,Z).

free_schedule(_,[],[]).
free_schedule(AllTAs, [day(X,Y)|T], [day(X,R)|Result]):-
help1(X,AllTAs,Available),
help3(Available,Y,R),
free_schedule(AllTAs,T,Result).

helper4(_,[],[]).
helper4(X,[day(X,Y)|_],Y).
helper4(X,[day(Y,_)|T],R):-
X\=Y,
helper4(X,T,R).


helper5(X,X,[H|_],H).
helper5(X,Acc,[_|T],R):-
X\=Acc,
Acc1 is Acc +1,
helper5(X,Acc1,T,R).

helper6(X,List,R):-
helper5(X,1,List,R).

permutation2(List,Result,Y):-
length(List,R),
R>=Y,
helperperm2(List,Result,Y,0).

helperperm2(_,[],Y,Y).
helperperm2(List, [X|Perm],Y,Acc) :-
	Acc <Y,
	Acc1 is Acc+1,
    select(X, List, Rest),
    helperperm2(Rest, Perm,Y,Acc1).

assign_quiz(quiz(_,X,Y,K), FreeSchedule, AssignedTAs) :-
helper4(X, FreeSchedule,Result1),
helper6(Y,Result1,Result2),
permutation2(Result2,AssignedTAs,K).

remove1(_,_,_,[],[]).
remove1(X,Y,R,[H|T],[H|K]):-
H=day(A,_),
X\=A,
remove1(X,Y,R,T,K).
remove1(X,Y,R,[H|T],[day(X,Z)|T]):-
H=day(X,F),
remove2(Y,R,F,Z).

remove2(Y,R,F,Z):-
helper10(Y,R,F,Z,1).


helper10(Y,R,[H|T],[H|Result],Acc):-
Acc<Y,
Acc1 is Acc+1,
helper10(Y,R,T,Result,Acc1).
helper10(Y,R,[H|T],[X|T],Y):-
remove3(R,H,X).

delete1(X,[X|R],R).
delete1(X,[Y|R],[Y|S]) :- delete1(X,R,S).

remove3([],F,F).
remove3([H|T],M,Result):-
delete1(H,M,F),
remove3(T,F,Result).

assign_quizzes([],_,[]).
assign_quizzes([X|T1], FreeSchedule, [proctors(X,R)|Result]):-

assign_quiz(X, FreeSchedule, R),
X=quiz(_,L,Y,_),
remove1(L,Y,R,FreeSchedule,Final),
assign_quizzes(T1, Final, Result).

assign_proctors(AllTAs, Quizzes, TeachingSchedule, ProctoringSchedule):-
free_schedule(AllTAs, TeachingSchedule, FreeSchedule),!,
assign_quizzes(Quizzes, FreeSchedule, ProctoringSchedule) .

first(_,0,[]).
first([H|T],R,[H|Result]):-
R>0,
R1 is R-1,
first(T,R1,Result).

alpha(Result2,K,Result):-
permutation(Result2,Final),
first(Final,K,Result).