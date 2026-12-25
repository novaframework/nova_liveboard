-module(nova_liveboard_action_controller).
-moduledoc """
POST handlers for the Requests page controls (arm / disarm / clear deep trace).

Each mutates `nova_liveboard_tracer` and returns a one-shot Datastar response:
a normal `{status, 200, ...}` reply whose body is SSE-framed patch events.
Nova's built-in `handle_status` sends it, and Datastar applies the patches to
the clicking client immediately. Other open clients converge via the tracer's
own notifications to their Requests stream.
""".

-export([trace_start/1, trace_stop/1, clear/1]).

-define(ARM_COUNT, 10).

-doc "Arm deep tracing for the next 10 requests and return the updated toolbar.".
-spec trace_start(map()) -> {status, 200, map(), binary()}.
trace_start(_Req) ->
    nova_liveboard_tracer:start_trace(?ARM_COUNT),
    oneshot([toolbar_patch()]).

-doc "Disarm deep tracing and return the updated toolbar.".
-spec trace_stop(map()) -> {status, 200, map(), binary()}.
trace_stop(_Req) ->
    nova_liveboard_tracer:stop_trace(),
    oneshot([toolbar_patch()]).

-doc "Empty the stored request list and return patches for the toolbar and the cleared feed.".
-spec clear(map()) -> {status, 200, map(), binary()}.
clear(_Req) ->
    nova_liveboard_tracer:clear(),
    oneshot([toolbar_patch(), feed_cleared_patch()]).

%% ---------------------------------------------------------------------------

oneshot(Frames) ->
    {status, 200, maps:from_list(datastar:sse_headers()), iolist_to_binary(Frames)}.

toolbar_patch() ->
    datastar:patch_elements(
        nova_liveboard_html:requests_toolbar_html(nova_liveboard_tracer:trace_state()),
        #{selector => ~"#req-toolbar", mode => inner}
    ).

feed_cleared_patch() ->
    datastar:patch_elements(
        ~"<p class=\"empty\">cleared - waiting for the next request</p>",
        #{selector => ~"#req-feed", mode => inner}
    ).
