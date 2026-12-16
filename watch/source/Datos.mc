import Toybox.Application;
import Toybox.Communications;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Lectura del resumen guardado.
(:glance)
module Datos {

    function resumen() as Dictionary? {
        var d = Storage.getValue("d");
        return d instanceof Dictionary ? d : null;
    }

    // true si el resumen es de hoy
    function esDeHoy(d as Dictionary) as Boolean {
        var i = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var hoy = i.year.format("%04d") + "-" + i.month.format("%02d") + "-" + i.day.format("%02d");
        return hoy.equals(d["f"]);
    }

    function num(v) as Number {
        if (v instanceof Number) { return v; }
        if (v instanceof Float || v instanceof Double || v instanceof Long) { return v.toNumber(); }
        return 0;
    }

    // "hace 5 min", "hace 2 h"
    function hace(d as Dictionary) as String {
        var u = num(d["u"]);
        if (u == 0) { return ""; }
        var s = Time.now().value() - u;
        if (s < 60) { return "ahora"; }
        if (s < 3600) { return "hace " + (s / 60) + " min"; }
        return "hace " + (s / 3600) + " h";
    }

    function error() as String? {
        var e = Storage.getValue("err");
        if (e == null) { return null; }
        if (e == 401) { return "Token incorrecto"; }
        if (e == Communications.BLE_CONNECTION_UNAVAILABLE) { return "Sin conexión al celular"; }
        return "Error " + e;
    }
}
