import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Two faces, chosen in settings. Layout numbers come from the 454 px mocks (index.html)
// and are scaled to the real screen width by s(). Colours are all MIP 64-colour values.
class FacesView extends WatchUi.WatchFace {
    const GREEN = 0x55FF55; const DKGREEN = 0x005500; const AMBER = 0xFFAA00;
    const LIME = 0xAAFF00; const OLIVE = 0x556B00; const RED = 0xFF5555; const WHITE = 0xFFFFFF;
    const C = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    const L = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
    const R = Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER;
    var _w = 280;

    function initialize() { WatchFace.initialize(); }
    function onLayout(dc as Dc) as Void { _w = dc.getWidth(); }
    function s(n as Number) as Number { return (n * _w / 454.0).toNumber(); }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setAntiAlias(false);
        var style = Application.Properties.getValue("FaceStyle");
        if (style == 1) { tracker(dc); } else { muthur(dc); }
    }

    function t(dc as Dc, x as Number, y as Number, f, col as Number, txt as String, j as Number) as Void {
        dc.setColor(col, Graphics.COLOR_BLACK);
        dc.drawText(s(x), s(y), f, txt, j);
    }
    function timeStr() as String {
        var c = System.getClockTime();
        var h = c.hour;
        if (!System.getDeviceSettings().is24Hour) { h = h % 12; if (h == 0) { h = 12; } }
        return h.format("%02d") + ":" + c.min.format("%02d");
    }
    function dateStr() as String {
        var i = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        return (i.day_of_week + " " + i.day + " " + i.month).toUpper();
    }
    function bar(dc as Dc, x as Number, y as Number, w as Number, pct as Number) as Void {
        dc.setColor(DKGREEN, Graphics.COLOR_BLACK);
        dc.fillRectangle(s(x), s(y), s(w), s(10));
        dc.setColor(GREEN, Graphics.COLOR_BLACK);
        dc.fillRectangle(s(x), s(y), s(w * (pct > 100 ? 100 : pct) / 100), s(10));
    }

    // ---- Face 1: MU-TH-UR terminal ----
    function muthur(dc as Dc) as Void {
        var steps = Data.steps();
        var lit = steps == null ? 0 : (60 * steps / Data.stepGoal());
        var cx = _w / 2;
        for (var i = 0; i < 60; i++) {
            var a = (i * 6 - 90) * Math.PI / 180.0;
            var big = i % 5 == 0;
            var r1 = cx - 2; var r2 = r1 - (big ? 10 : 6) * _w / 280;
            dc.setPenWidth(big ? 3 : 2);
            dc.setColor(i < lit ? GREEN : DKGREEN, Graphics.COLOR_BLACK);
            dc.drawLine(cx + r1 * Math.cos(a), cx + r1 * Math.sin(a), cx + r2 * Math.cos(a), cx + r2 * Math.sin(a));
        }
        dc.setPenWidth(1);
        t(dc, 227, 62, Graphics.FONT_XTINY, AMBER, "WEYLAND-YUTANI", C);
        t(dc, 227, 140, Graphics.FONT_NUMBER_HOT, WHITE, timeStr(), C);
        t(dc, 227, 204, Graphics.FONT_XTINY, AMBER, dateStr(), C);

        var hr = Data.hr(); var bb = Data.bodyBattery(); var st = Data.stress();
        var y = 250;
        t(dc, 84, y, Graphics.FONT_XTINY, DKGREEN, ">", L);
        t(dc, 116, y, Graphics.FONT_XTINY, GREEN, "HR", L);
        t(dc, 372, y, Graphics.FONT_XTINY, WHITE, Data.str(hr) + " BPM", R);
        y += 34;
        t(dc, 84, y, Graphics.FONT_XTINY, DKGREEN, ">", L);
        t(dc, 116, y, Graphics.FONT_XTINY, GREEN, "BODY", L);
        bar(dc, 226, y - 5, 64, bb == null ? 0 : bb);
        t(dc, 372, y, Graphics.FONT_XTINY, GREEN, Data.str(bb), R);
        y += 34;
        t(dc, 84, y, Graphics.FONT_XTINY, DKGREEN, ">", L);
        t(dc, 116, y, Graphics.FONT_XTINY, GREEN, "STEPS", L);
        bar(dc, 226, y - 5, 64, steps == null ? 0 : 100 * steps / Data.stepGoal());
        t(dc, 372, y, Graphics.FONT_XTINY, GREEN, Data.str(steps), R);
        y += 34;
        t(dc, 84, y, Graphics.FONT_XTINY, DKGREEN, ">", L);
        t(dc, 116, y, Graphics.FONT_XTINY, GREEN, "STRESS", L);
        var risk = st != null && st >= 75;
        t(dc, 372, y, Graphics.FONT_XTINY, risk ? RED : AMBER,
          risk ? "CREW AT RISK" : (Data.str(st) + " NOMINAL"), R);
        t(dc, 227, 404, Graphics.FONT_XTINY, 0x55AA55, "MU-TH-UR ONLINE", C);
    }

    // ---- Face 2: motion tracker ----
    function box(dc as Dc, x as Number, y as Number, w as Number, label as String, val as String, sub as String?) as Void {
        dc.setPenWidth(2);
        dc.setColor(LIME, Graphics.COLOR_BLACK);
        dc.drawRectangle(s(x), s(y), s(w), s(sub == null ? 78 : 92));
        t(dc, x + w / 2, y + 14, Graphics.FONT_XTINY, LIME, label, C);
        t(dc, x + w / 2, y + 46, Graphics.FONT_SMALL, WHITE, val, C);
        if (sub != null) { t(dc, x + w / 2, y + 76, Graphics.FONT_XTINY, LIME, sub, C); }
    }
    function tracker(dc as Dc) as Void {
        t(dc, 227, 70, Graphics.FONT_NUMBER_MEDIUM, WHITE, timeStr(), C);
        var cx = s(227); var cy = s(241);
        dc.setPenWidth(2);
        dc.setColor(OLIVE, Graphics.COLOR_BLACK);
        dc.drawCircle(cx, cy, s(93)); dc.drawCircle(cx, cy, s(63)); dc.drawCircle(cx, cy, s(33));
        dc.drawLine(cx, cy - s(125), cx, cy + s(125)); dc.drawLine(cx - s(125), cy, cx + s(125), cy);
        dc.setPenWidth(3);
        dc.setColor(LIME, Graphics.COLOR_BLACK);
        dc.drawCircle(cx, cy, s(125));
        dc.setColor(WHITE, Graphics.COLOR_BLACK);
        dc.fillRectangle(s(299) - 3, s(204) - 3, 6, 6);
        dc.fillRectangle(s(193) - 3, s(263) - 3, 6, 6);
        dc.fillRectangle(s(277) - 3, s(373) - 3, 6, 6);
        dc.setColor(AMBER, Graphics.COLOR_BLACK);   // your pulse
        dc.fillRectangle(cx - 5, cy - 5, 10, 10);

        var steps = Data.steps();
        box(dc, 16, 196, 84, "HR", Data.str(Data.hr()), "BPM");
        box(dc, 354, 196, 84, "STEPS", steps == null ? "--" : (steps / 100 / 10.0).format("%.1f") + "K", "/" + (Data.stepGoal() / 1000) + "K");
        box(dc, 40, 298, 76, "BODY", Data.str(Data.bodyBattery()), null);
        box(dc, 338, 298, 76, "BATT", Data.str(Data.battery()), null);
        var d = Data.batteryDays();
        t(dc, 227, 404, Graphics.FONT_XTINY, LIME, dateStr() + (d == null ? "" : " · " + d + "D"), C);
    }
}
