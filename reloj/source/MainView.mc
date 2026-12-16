import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Pantalla completa: anillo de calorías en el borde, número grande al centro,
// tres columnas de macros y el entreno de hoy.
class MainView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth(), h = dc.getHeight(), cx = w / 2, cy = h / 2;
        if (dc has :setAntiAlias) { dc.setAntiAlias(true); }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var d = Datos.resumen();
        var err = Datos.error();
        var C = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        if (d == null || !Datos.esDeHoy(d)) {
            anillo(dc, cx, cy, 0, 1);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, h * 0.44, Graphics.FONT_MEDIUM, "Vida Fit", C);
            dc.setColor(Col.TENUE, Graphics.COLOR_TRANSPARENT);
            var msg = err != null ? err : (d == null ? "Esperando datos" : "Registra algo hoy");
            dc.drawText(cx, h * 0.56, Graphics.FONT_XTINY, msg, C);
            return;
        }

        var rest = Datos.num(d["rest"]), meta = Datos.num(d["meta"]), com = Datos.num(d["com"]);
        var mas = rest < 0;

        // Anillo de progreso
        anillo(dc, cx, cy, com, meta);

        // Bloque central
        dc.setColor(Col.TENUE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 0.17, Graphics.FONT_XTINY, mas ? "DE MÁS" : "QUEDAN", C);
        dc.setColor(mas ? Col.MAS : Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 0.31, Graphics.FONT_NUMBER_HOT, (mas ? -rest : rest).toString(), C);
        dc.setColor(Col.TENUE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 0.445, Graphics.FONT_XTINY, com + " / " + meta + " kcal", C);

        // Macros en tres columnas
        var sep = (w * 0.235).toNumber();
        var y = (h * 0.575).toNumber();
        macro(dc, cx - sep, y, "PROT", d["p"], Col.PROT);
        macro(dc, cx, y, "CARB", d["c"], Col.CARB);
        macro(dc, cx + sep, y, "GRASA", d["g"], Col.GRASA);

        // Acceso a los entrenos
        var ents = d["ents"];
        var n = ents instanceof Array ? ents.size() : 0;
        dc.setColor(Col.KCAL, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 0.79, Graphics.FONT_XTINY, n > 0 ? "▼ Entrenos (" + n + ")" : "▼ Entrenos", C);

        // Estado
        dc.setColor(err != null ? Col.MAS : Col.MUY_TENUE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 0.89, Graphics.FONT_XTINY, err != null ? err : Datos.hace(d), C);
    }

    // Anillo en el borde: pista oscura y arco de lo consumido desde las 12 en punto.
    function anillo(dc as Graphics.Dc, cx as Number, cy as Number, v as Number, meta as Number) as Void {
        var grosor = 10;
        var r = cx - grosor / 2 - 3;
        dc.setPenWidth(grosor);
        dc.setColor(Col.PISTA, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, r);
        if (meta > 0 && v > 0) {
            var f = v.toFloat() / meta;
            dc.setColor(f > 1.05 ? Col.MAS : Col.KCAL, Graphics.COLOR_TRANSPARENT);
            if (f >= 1) {
                dc.drawCircle(cx, cy, r);
            } else {
                var fin = 90 - (360 * f).toNumber();
                dc.drawArc(cx, cy, r, Graphics.ARC_CLOCKWISE, 90, fin);
            }
        }
        dc.setPenWidth(1);
    }

    // Una columna: etiqueta de color, gramos y una barra corta.
    function macro(dc as Graphics.Dc, x as Number, y as Number, etiqueta as String, par, color as Number) as Void {
        var v = 0, meta = 0;
        if (par instanceof Array && par.size() == 2) {
            v = Datos.num(par[0]);
            meta = Datos.num(par[1]);
        }
        var C = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        var fh = dc.getFontHeight(Graphics.FONT_XTINY);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, Graphics.FONT_XTINY, etiqueta, C);
        var yv = y + fh;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, yv, Graphics.FONT_SMALL, v + "g", C);
        var bw = (dc.getWidth() * 0.16).toNumber();
        var yb = yv + dc.getFontHeight(Graphics.FONT_SMALL) / 2 + 6;
        Barra.dibujar(dc, x - bw / 2, yb, bw, 5, v, meta, color);
    }
}

// START, bajar o deslizar hacia arriba: abrir los entrenos.
class MainDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() as Boolean { Entrenos.abrir(); return true; }
    function onNextPage() as Boolean { Entrenos.abrir(); return true; }
}
