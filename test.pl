% test.pl - Test suite for citilog meetup planner

:- use_module(library(lists)).

% Load the main program
:- consult(citilog).

% Test predicates
test_basic_facts :-
    writeln('Testing basic facts...'),
    person(alice),
    person(bob),
    person(carol),
    place(north_cafe),
    time(noon),
    writeln('✓ Basic facts work').

test_willing_to_meet :-
    writeln('Testing willing_to_meet predicate...'),
    willing_to_meet(alice, north_cafe, noon, Reason1),
    format('Alice at north_cafe noon: ~w~n', [Reason1]),
    willing_to_meet(bob, north_cafe, morning, Reason2),
    format('Bob at north_cafe morning: ~w~n', [Reason2]),
    willing_to_meet(carol, south_plaza, evening, Reason3),
    format('Carol at south_plaza evening: ~w~n', [Reason3]),
    writeln('✓ Willing_to_meet works').

test_valid_meeting :-
    writeln('Testing valid meeting scenarios...'),
    (valid_meeting(north_cafe, noon, [alice, bob, carol])
     -> writeln('✓ Found valid meeting at north_cafe, noon')
     ;  writeln('✗ No valid meeting at north_cafe, noon')
    ),
    findall([Place, Time], valid_meeting(Place, Time, [alice, bob, carol]), Solutions),
    length(Solutions, Count),
    format('Found ~w total valid meeting options~n', [Count]).

test_suggestions :-
    writeln('Testing meeting suggestions...'),
    findall([Place, Time], suggest_meeting(Place, Time, [alice, bob, carol]), AllSuggestions),
    (AllSuggestions = []
     -> writeln('No valid meetings found for all three people')
     ;  (length(AllSuggestions, N),
         format('Found ~w valid meeting(s):~n', [N]),
         forall(member([P, T], AllSuggestions),
                format('  - ~w at ~w~n', [P, T]))
        )
    ).

test_distance_calculation :-
    writeln('Testing distance calculations...'),
    distance(north_home, north_cafe, D1),
    format('Distance from north_home to north_cafe: ~w~n', [D1]),
    distance(south_home, east_cafe, D2),
    format('Distance from south_home to east_cafe: ~w~n', [D2]),
    writeln('✓ Distance calculations work').

run_all_tests :-
    writeln('=== CitiLog Test Suite ==='),
    nl,
    test_basic_facts,
    nl,
    test_distance_calculation,
    nl,
    test_willing_to_meet,
    nl,
    test_valid_meeting,
    nl,
    test_suggestions,
    nl,
    writeln('=== All tests completed ===').

% Entry point for running tests
main :-
    run_all_tests,
    halt.
