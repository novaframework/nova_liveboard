-module(nova_liveboard_tests).
-include_lib("eunit/include/eunit.hrl").

prefix_test_() ->
    {foreach, fun() -> ok end, fun(_) -> application:unset_env(nova_liveboard, prefix) end, [
        ?_assertEqual(~"/liveboard", nova_liveboard:prefix()),
        ?_test(prefix_is(~"/dash", "/dash")),
        ?_test(prefix_is(~"/dash", ~"/dash")),
        ?_test(prefix_is(~"/dash", "dash")),
        ?_test(prefix_is(~"/dash", ~"dash"))
    ]}.

prefix_is(Expected, Value) ->
    application:set_env(nova_liveboard, prefix, Value),
    ?assertEqual(Expected, nova_liveboard:prefix()).
