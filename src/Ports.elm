port module Ports exposing (buzz, keepAwake, share)

{-| The few things only the browser can do: keep the screen on, make a sound,
and open the share sheet. Handled in elm-pkg-js-includes.js.
-}

import Effect.Command as Command exposing (Command, FrontendOnly)
import Json.Encode as Encode


port toPhone : Encode.Value -> Cmd msg


send : List ( String, Encode.Value ) -> Command FrontendOnly toBackend msg
send fields =
    Command.sendToJs "toPhone" toPhone (Encode.object fields)


keepAwake : Bool -> Command FrontendOnly toBackend msg
keepAwake on =
    send [ ( "do", Encode.string "awake" ), ( "on", Encode.bool on ) ]


buzz : Command FrontendOnly toBackend msg
buzz =
    send [ ( "do", Encode.string "buzz" ) ]


share : String -> Command FrontendOnly toBackend msg
share url =
    send [ ( "do", Encode.string "share" ), ( "url", Encode.string url ) ]
