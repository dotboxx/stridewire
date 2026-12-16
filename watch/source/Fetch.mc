import Toybox.Application;
import Toybox.Communications;
import Toybox.Lang;

// Petición al puente: GET <url>/api/reloj con el token del reloj.
(:background)
module Fetch {

    function pedir(callback as Method) as Void {
        var url = Properties.getValue("url");
        var token = Properties.getValue("token");
        if (url == null || token == null || "".equals(url) || "".equals(token)) {
            return;
        }
        Communications.makeWebRequest(
            url + "/api/reloj",
            null,
            {
                :method => Communications.HTTP_REQUEST_METHOD_GET,
                :headers => { "Authorization" => "Bearer " + token },
                :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
            },
            callback
        );
    }
}
