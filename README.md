# CitiLog

A Prolog demonstration of constraint-based meeting planning with hidden information.

## Overview

Three people (Alice, Bob, Carol) live in different neighborhoods and need to find meeting places. Each person has hidden constraints like busy times, travel limits, and preferences that are revealed only through coarse feedback. The system uses fog-of-war constraints where you only see high-level reasons, simulates a city graph with travel distances between neighborhoods, handles personal preferences through hidden likes and dislikes for place types, and performs constraint solving to find meeting times that work for everyone.

## Quick Start

```bash
# Enter Nix development environment
nix develop

# Run the demo
swipl -t start citilog.pl

# Or run interactively
swipl citilog.pl
```

## Example Queries

```prolog
% Check if a specific plan works
?- try_plan(north_cafe, noon, [alice,bob,carol]).

% Find all valid meeting options
?- suggest_meeting(Place, Time, [alice,bob,carol]).

% Check individual availability
?- willing_to_meet(alice, north_cafe, evening, Reason).

% Get local recommendations
?- local_recommendation(alice, Place, Time, [bob,carol]).
```
