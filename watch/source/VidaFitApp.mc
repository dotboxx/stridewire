import Toybox.Application;
import Toybox.Background;
import Toybox.System;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

// App principal. Pide el resumen del día al puente de Vercel cada 15 minutos
// en segundo plano y lo guarda en Storage para que lo lean el glance y la vista.
(:background)
class VidaFitApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
    }

    function onStop(state as Dictionary?) as Void {
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        registrarFondo();
        Fetch.pedir(method(:alRecibir));
        return [new MainView(), new MainDelegate()];
    }

    (:glance)
    function getGlanceView() as [WatchUi.GlanceView] or [WatchUi.GlanceView, WatchUi.GlanceViewDelegate] or Null {
        registrarFondo();
        return [new VidaFitGlance()];
    }

    function getServiceDelegate() as [System.ServiceDelegate] {
        return [new VidaFitService()];
    }

    // Lo que devuelve el servicio en segundo plano
    function onBackgroundData(data as Application.PersistableType) as Void {
        guardar(data);
        WatchUi.requestUpdate();
    }

    function alRecibir(code as Number, data as Dictionary or String or Null) as Void {
        guardar(code == 200 ? data : code);
        WatchUi.requestUpdate();
    }

    function onSettingsChanged() as Void {
        Fetch.pedir(method(:alRecibir));
    }

    (:glance)
    function registrarFondo() as Void {
        if (Background.getTemporalEventRegisteredTime() == null) {
            Background.registerForTemporalEvent(new Time.Duration(15 * 60));
        }
    }

    function guardar(data) as Void {
        if (data instanceof Dictionary) {
            Storage.setValue("d", data);
            Storage.setValue("err", null);
        } else if (data instanceof Number) {
            Storage.setValue("err", data);
        }
    }
}
