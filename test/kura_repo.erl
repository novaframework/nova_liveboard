-module(kura_repo).

-export([config/1, pool_stats/1]).

config(_Repo) ->
    #{database => ~"app", pool_size => 4}.

pool_stats(_Repo) ->
    case persistent_term:get({?MODULE, pool_stats}) of
        crash -> error(boom);
        Result -> Result
    end.
