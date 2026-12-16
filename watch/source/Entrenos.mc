import Toybox.Application;
import Toybox.Communications;
import Toybox.Lang;
import Toybox.PersistedContent;
import Toybox.System;
import Toybox.WatchUi;

// Pantalla de entrenos: lista los de la semana (y los que Claude mandó sueltos),
// los descarga del puente como .FIT y abre el entreno nativo de Garmin.
module Entrenos {
    var menu = null;
    var cola = [];          // ids por descargar
    var bajando = null;     // id que se está descargando

    function lista() as Array {
        var d = Datos.resumen();
        var e = d != null ? d["ents"] : null;
        return e instanceof Array ? e : [];
    }

    // Algunos relojes no guardan entrenos descargados por apps
    function puede() as Boolean {
        return (Toybox has :PersistedContent) && (PersistedContent has :getAppWorkouts);
    }

    function abrir() as Void {
        var ents = lista();
        menu = new WatchUi.Menu2({ :title => "Entrenos" });
        if (ents.size() == 0) {
            menu.addItem(new WatchUi.MenuItem("Sin entrenos", "Pide uno a Claude", "nada", {}));
        } else if (!puede()) {
            menu.addItem(new WatchUi.MenuItem("No se pueden bajar", "Este reloj no descarga entrenos", "nada", {}));
            for (var i = 0; i < ents.size(); i++) {
                var e = ents[i] as Dictionary;
                var km = Datos.num(e["k"]);
                menu.addItem(new WatchUi.MenuItem(e["t"] as String, km > 0 ? km + " km" : "Solo para ver", "nada", {}));
            }
        } else {
            menu.addItem(new WatchUi.MenuItem("Descargar todos", "Los de la semana", "*", {}));
            for (var i = 0; i < ents.size(); i++) {
                var e = ents[i] as Dictionary;
                menu.addItem(new WatchUi.MenuItem(e["t"] as String, estado(e), e["id"], {}));
            }
        }
        WatchUi.pushView(menu, new EntrenosDelegate(), WatchUi.SLIDE_UP);
    }

    function estado(e as Dictionary) as String {
        if (e["id"].equals(bajando)) { return "Descargando…"; }
        if (!(e["ok"] == true)) { return "Sin pasos para el reloj"; }
        if (buscarWorkout(e["t"]) != null) { return "Listo · toca para empezar"; }
        var km = Datos.num(e["k"]);
        return (km > 0 ? km + " km · " : "") + "Toca para descargar";
    }

    // El entreno ya guardado en el reloj con ese nombre
    function buscarWorkout(nombre) {
        if (!puede()) { return null; }
        var it = PersistedContent.getAppWorkouts();
        var w = it.next();
        while (w != null) {
            if (nombre.equals(w.getName())) { return w; }
            w = it.next();
        }
        return null;
    }

    function porId(id) as Dictionary? {
        var ents = lista();
        for (var i = 0; i < ents.size(); i++) {
            if (id.equals(ents[i]["id"])) { return ents[i] as Dictionary; }
        }
        return null;
    }

    function elegir(id) as Void {
        if ("nada".equals(id) || !puede()) { return; }
        if ("*".equals(id)) {
            var ents = lista();
            for (var i = 0; i < ents.size(); i++) {
                var e = ents[i] as Dictionary;
                if (e["ok"] == true && buscarWorkout(e["t"]) == null && cola.indexOf(e["id"]) < 0) { cola.add(e["id"]); }
            }
            siguiente();
            return;
        }
        var e = porId(id);
        if (e == null || !(e["ok"] == true)) { return; }
        var w = buscarWorkout(e["t"]);
        if (w != null) {
            System.exitTo(w.toIntent());
            return;
        }
        if (cola.indexOf(id) < 0) { cola.add(id); }
        siguiente();
    }

    function siguiente() as Void {
        if (bajando != null || cola.size() == 0) { return; }
        bajando = cola[0];
        cola = cola.slice(1, null);
        refrescar(bajando, "Descargando…");
        var url = Properties.getValue("url");
        var token = Properties.getValue("token");
        Communications.makeWebRequest(
            url + "/api/fit",
            { "id" => bajando },
            {
                :method => Communications.HTTP_REQUEST_METHOD_GET,
                :headers => { "Authorization" => "Bearer " + token },
                :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_FIT
            },
            new Lang.Method(Entrenos, :alDescargar)
        );
    }

    function alDescargar(code as Number, data as Null or ByteArray or Dictionary or String or PersistedContent.Iterator) as Void {
        var id = bajando;
        bajando = null;
        var e = porId(id);
        if (code == 200) {
            refrescar(id, e != null ? estado(e) : "Listo");
        } else {
            refrescar(id, code == Communications.BLE_CONNECTION_UNAVAILABLE ? "Sin conexión al celular" : "Error " + code + " · reintenta");
        }
        siguiente();
    }

    function refrescar(id, texto as String) as Void {
        if (menu == null) { return; }
        var i = menu.findItemById(id);
        if (i >= 0) {
            menu.getItem(i).setSubLabel(texto);
            WatchUi.requestUpdate();
        }
    }
}

class EntrenosDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        Entrenos.elegir(item.getId());
    }

    function onBack() {
        Entrenos.menu = null;
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}
