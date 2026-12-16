import Toybox.Background;
import Toybox.Lang;
import Toybox.System;

// Corre en segundo plano cada 15 minutos.
(:background)
class VidaFitService extends System.ServiceDelegate {

    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
        Fetch.pedir(method(:alRecibir));
    }

    function alRecibir(code as Number, data as Dictionary or String or Null) as Void {
        Background.exit(code == 200 && data instanceof Dictionary ? data : code);
    }
}
