% - Alice, Bob, and Carol live in different neighborhoods.
% - Each has their own routine, preferences, and travel limits.
% - You try to find a meeting place and time that works for everyone.
% - Internal details are "hidden" behind a fog-of-war abstraction:
%   you only see coarse reasons (ok, busy, too_far, doesnt_know_area, doesnt_like_place).

:- use_module(library(lists)).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Basic domain
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

person(alice).
person(bob).
person(carol).

neighborhood(north).
neighborhood(south).
neighborhood(east).

time(morning).
time(noon).
time(evening).

% Places where people can meet (public locations, not homes)
place(north_cafe).
place(north_park).
place(south_plaza).
place(east_library).
place(east_cafe).

% Each place belongs to a neighborhood
in_neighborhood(north_cafe, north).
in_neighborhood(north_park, north).
in_neighborhood(south_plaza, south).
in_neighborhood(east_library, east).
in_neighborhood(east_cafe, east).

% Place "types" (used for preferences)
place_type(north_cafe, cozy).
place_type(north_park, quiet).
place_type(south_plaza, lively).
place_type(east_library, quiet).
place_type(east_cafe, cozy).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Homes and city graph
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Homes (these are locations in the city graph, not meeting places)
home(alice, north_home).
home(bob,   south_home).
home(carol, east_home).

% Home neighborhoods
home_neighborhood(alice, north).
home_neighborhood(bob,   south).
home_neighborhood(carol, east).

% Undirected roads between locations (homes and places)
road(north_home, north_cafe).
road(north_cafe, north_park).
road(north_park, south_plaza).
road(south_plaza, east_library).
road(east_library, east_cafe).
road(east_cafe, east_home).
road(south_home, south_plaza).

% Make roads explicitly undirected via connected/2
connected(A, B) :- road(A, B).
connected(A, B) :- road(B, A).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Personal constraints (hidden details)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Busy times
busy(alice, evening).
busy(bob,   morning).
busy(carol, noon).

% Preferences for place types
likes_type(alice, quiet).
likes_type(bob,   lively).
likes_type(carol, cozy).

% Explicit dislikes (optional)
dislikes(carol, south_plaza).

% Travel limits (in number of edges from home to place)
max_distance(alice, 2).
max_distance(bob,   3).
max_distance(carol, 2).

% Some people are averse to crossing town (feels uncomfortable out of neighborhood)
cross_town_averse(carol).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Distance calculation on the city graph
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% distance(+Start, +End, -D)
% D is the minimal number of edges between Start and End.
distance(A, B, D) :-
    setof(L, path_length(A, B, [A], L), Lengths),
    min_list(Lengths, D).

% path_length(+Current, +Goal, +Visited, -Length)
path_length(A, A, _Visited, 0).
path_length(A, B, Visited, L) :-
    A \= B,
    connected(A, Next),
    \+ member(Next, Visited),
    path_length(Next, B, [Next|Visited], L1),
    L is L1 + 1.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Hidden derived predicates (not shown directly to the "player")
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

is_busy(Person, Time) :-
    busy(Person, Time).

not_too_far(Person, Place) :-
    home(Person, Home),
    distance(Home, Place, D),
    max_distance(Person, Max),
    D =< Max.

dislikes_place(Person, Place) :-
    dislikes(Person, Place).

feels_comfortable(Person, Place) :-
    in_neighborhood(Place, N),
    home_neighborhood(Person, N), !.
feels_comfortable(Person, Place) :-
    in_neighborhood(Place, N),
    home_neighborhood(Person, HomeN),
    HomeN \= N,
    \+ cross_town_averse(Person),
    % Person is not averse to crossing town, so still comfortable enough.
    !.

matches_preferences(Person, Place) :-
    place_type(Place, Type),
    likes_type(Person, Type).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Public "fog-of-war" API
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% willing_to_meet(+Person, +Place, +Time, -Reason)
%
% Reason is one of:
%   ok
%   busy
%   too_far
%   doesnt_know_area
%   doesnt_like_place

willing_to_meet(Person, Place, Time, ok) :-
    person(Person),
    place(Place),
    time(Time),
    \+ is_busy(Person, Time),
    not_too_far(Person, Place),
    feels_comfortable(Person, Place),
    matches_preferences(Person, Place),
    !.

willing_to_meet(Person, _Place, Time, busy) :-
    person(Person),
    time(Time),
    is_busy(Person, Time),
    !.

willing_to_meet(Person, Place, _Time, too_far) :-
    person(Person),
    place(Place),
    \+ not_too_far(Person, Place),
    !.

willing_to_meet(Person, Place, _Time, doesnt_know_area) :-
    person(Person),
    place(Place),
    not_too_far(Person, Place),
    \+ feels_comfortable(Person, Place),
    !.

willing_to_meet(Person, Place, _Time, doesnt_like_place) :-
    person(Person),
    place(Place),
    \+ matches_preferences(Person, Place),
    !.

% Fallback, in case something slips through (should not normally happen)
willing_to_meet(Person, Place, Time, unknown_reason) :-
    person(Person),
    place(Place),
    time(Time).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Meeting validation and suggestion
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% can_attend(+Place, +Time, +Person)
can_attend(Place, Time, Person) :-
    willing_to_meet(Person, Place, Time, ok).

% valid_meeting(+Place, +Time, +People)
% True if all People are happy with the meeting.
valid_meeting(Place, Time, People) :-
    maplist(can_attend(Place, Time), People).

% try_plan(+Place, +Time, +People)
% Prints per-person reasons and whether the plan is valid.
try_plan(Place, Time, People) :-
    place(Place),
    time(Time),
    forall(
        member(P, People),
        (
            willing_to_meet(P, Place, Time, Reason),
            format("~w: ~w~n", [P, Reason])
        )
    ),
    ( valid_meeting(Place, Time, People)
      -> writeln('Plan is valid for everyone.')
      ;  writeln('Plan is NOT valid for everyone.')
    ).

% suggest_meeting(-Place, -Time, +People)
% Enumerate (via backtracking) all meeting options that work for everyone.
suggest_meeting(Place, Time, People) :-
    place(Place),
    time(Time),
    valid_meeting(Place, Time, People).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Optional: local recommendations based on neighborhood expertise
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% local_recommendation(+Person, -Place, -Time, +Others)
% Suggest meeting options in Person's home neighborhood that also work for Others.
local_recommendation(Person, Place, Time, Others) :-
    home_neighborhood(Person, N),
    place(Place),
    in_neighborhood(Place, N),
    time(Time),
    valid_meeting(Place, Time, [Person|Others]).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Simple "entry point" with instructions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

start :-
    writeln('Welcome to the fog-of-war meetup demo.'),
    writeln(''),
    writeln('Example queries:'),
    writeln(''),
    writeln('  1) Check if a specific plan works:'),
    writeln('     ?- try_plan(north_cafe, noon, [alice,bob,carol]).'),
    writeln(''),
    writeln('  2) Ask Prolog to suggest plans that work for everyone:'),
    writeln('     ?- suggest_meeting(Place, Time, [alice,bob,carol]).'),
    writeln('     (Use ; to see more solutions.)'),
    writeln(''),
    writeln('  3) Ask why a single person would or would not attend:'),
    writeln('     ?- willing_to_meet(alice, north_cafe, evening, Reason).'),
    writeln(''),
    writeln('  4) Ask for a local recommendation from someone in their neighborhood:'),
    writeln('     ?- local_recommendation(alice, Place, Time, [bob,carol]).'),
    writeln(''),
    writeln('Load this file in your Prolog system and try the queries above.').
