import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Paleta común
(:glance)
module Col {
    const KCAL = 0x4C8DFF;
    const PROT = 0x4C8DFF;
    const CARB = 0xFFB020;
    const GRASA = 0xFF6B6B;
    const MAS = 0xFF4D4D;
    const PISTA = 0x2A2F38;
    const TENUE = 0x8A93A3;
    const MUY_TENUE = 0x5A6270;
}

// Glance: "629 kcal restantes" y una barra fina debajo.
(:glance)
class VidaFitGlance extends WatchUi.GlanceView {

    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth(), h = dc.getHeight();
        if (dc has :setAntiAlias) { dc.setAntiAlias(true); }
        var d = Datos.resumen();

        if (d == null || !Datos.esDeHoy(d)) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(0, h * 0.36, Graphics.FONT_GLANCE, "Vida Fit", Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(Col.TENUE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(0, h * 0.72, Graphics.FONT_XTINY, "Sin datos de hoy", Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
            return;
        }

        var rest = Datos.num(d["rest"]), meta = Datos.num(d["meta"]), com = Datos.num(d["com"]);
        var mas = rest < 0;
        var numero = (mas ? -rest : rest).toString();
        var fNum = Graphics.FONT_GLANCE_NUMBER, fTxt = Graphics.FONT_GLANCE;
        var L = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        var y = (h * 0.24).toNumber();

        // Línea 1: "701 kcal restantes"
        dc.setColor(mas ? Col.MAS : Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, y, fNum, numero, L);
        var x = dc.getTextWidthInPixels(numero, fNum) + 8;
        var sufijo = mas ? "kcal de más" : "kcal restantes";
        if (x + dc.getTextWidthInPixels(sufijo, fTxt) > w) { sufijo = "kcal"; }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, fTxt, sufijo, L);

        // Línea 2: "P 70/160  C 30/200  G 2/10", cada uno con su barrita
        var col = w / 3;
        var yt = (h * 0.62).toNumber(), yb = (h * 0.86).toNumber();
        macro(dc, 0, yt, yb, col - 8, "P", d["p"], Col.PROT);
        macro(dc, col, yt, yb, col - 8, "C", d["c"], Col.CARB);
        macro(dc, col * 2, yt, yb, col - 8, "G", d["g"], Col.GRASA);
    }

    function macro(dc as Graphics.Dc, x as Number, yt as Number, yb as Number, ancho as Number, letra as String, par, color as Number) as Void {
        var v = 0, meta = 0;
        if (par instanceof Array && par.size() == 2) {
            v = Datos.num(par[0]);
            meta = Datos.num(par[1]);
        }
        var L = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        var f = Graphics.FONT_XTINY;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, yt, f, letra, L);
        var lx = x + dc.getTextWidthInPixels(letra, f) + 4;
        var txt = v + "/" + meta;
        if (lx - x + dc.getTextWidthInPixels(txt, f) > ancho) { txt = v.toString(); }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lx, yt, f, txt, L);
        Barra.dibujar(dc, x, yb - 2, ancho, 5, v, meta, color);
    }
}

(:glance)
module Barra {
    function dibujar(dc as Graphics.Dc, x as Number, y as Number, w as Number, alto as Number, v as Number, meta as Number, color as Number) as Void {
        dc.setColor(Col.PISTA, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x, y, w, alto, alto / 2);
        if (meta <= 0 || v <= 0) { return; }
        var f = v.toFloat() / meta;
        dc.setColor(f > 1.05 ? Col.MAS : color, Graphics.COLOR_TRANSPARENT);
        var largo = (w * (f > 1 ? 1 : f)).toNumber();
        if (largo < alto) { largo = alto; }
        dc.fillRoundedRectangle(x, y, largo, alto, alto / 2);
    }
}
