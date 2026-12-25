-module(nova_liveboard_kura_tests).
-include_lib("eunit/include/eunit.hrl").

pool_test_() ->
    {foreach, fun() -> ok end, fun(_) -> persistent_term:erase({kura_repo, pool_stats}) end, [
        ?_test(ready()),
        ?_test(busy()),
        ?_test(state({error, not_supported}, ~"unknown")),
        ?_test(state({error, no_pool}, ~"down")),
        ?_test(state({error, timeout}, ~"unknown")),
        ?_test(state({error, {pool_owned_by, other_repo}}, ~"unknown")),
        ?_test(state(crash, ~"unknown")),
        ?_test(page())
    ]}.

ready() ->
    stats(#{size => 4, idle => 3, in_use => 1, waiting => 0}),
    ?assertEqual(
        #{status => ~"ready", size => 4, available => 3, checked_out => 1, queued => 0},
        nova_liveboard_data:kura_pool_stats(my_repo)
    ).

busy() ->
    stats(#{size => 4, idle => 0, in_use => 4, waiting => 2}),
    ?assertMatch(
        #{status := ~"busy", checked_out := 4, queued := 2},
        nova_liveboard_data:kura_pool_stats(my_repo)
    ).

state(Result, Status) ->
    persistent_term:put({kura_repo, pool_stats}, Result),
    ?assertMatch(#{status := Status}, nova_liveboard_data:kura_pool_stats(my_repo)).

page() ->
    stats(#{size => 4, idle => 3, in_use => 1, waiting => 0}),
    Info = nova_liveboard_data:kura_repo_info(my_repo),
    ?assertMatch(#{pool := #{status := ~"ready"}}, Info),
    Html = iolist_to_binary(nova_liveboard_html:database_html([Info])),
    ?assertNotEqual(nomatch, binary:match(Html, ~"avail 3")),
    ?assertNotEqual(nomatch, binary:match(Html, ~"busy 1")).

stats(Map) ->
    persistent_term:put({kura_repo, pool_stats}, {ok, Map}).
