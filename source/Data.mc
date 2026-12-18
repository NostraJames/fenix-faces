import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.SensorHistory;
import Toybox.System;

// Live readings. Every getter returns null when the watch has no value.
module Data {
    function hr() as Number? {
        var i = Activity.getActivityInfo();
        if (i != null && i.currentHeartRate != null) { return i.currentHeartRate; }
        var s = ActivityMonitor.getHeartRateHistory(1, true).next();
        if (s != null && s.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) { return s.heartRate; }
        return null;
    }
    function steps() as Number? { return ActivityMonitor.getInfo().steps; }
    function stepGoal() as Number { var g = ActivityMonitor.getInfo().stepGoal; return g == null || g == 0 ? 10000 : g; }
    function latest(it) as Number? {
        if (it == null) { return null; }
        var s = it.next();
        return (s != null && s.data != null) ? s.data.toNumber() : null;
    }
    function bodyBattery() as Number? {
        if ((Toybox has :SensorHistory) && (SensorHistory has :getBodyBatteryHistory)) {
            return latest(SensorHistory.getBodyBatteryHistory({:period => 1}));
        }
        return null;
    }
    function stress() as Number? {
        if ((Toybox has :SensorHistory) && (SensorHistory has :getStressHistory)) {
            return latest(SensorHistory.getStressHistory({:period => 1}));
        }
        return null;
    }
    function battery() as Number { return System.getSystemStats().battery.toNumber(); }
    function batteryDays() as Number? {
        var st = System.getSystemStats();
        return (st has :batteryInDays) ? st.batteryInDays.toNumber() : null;
    }
    function str(v) as String { return v == null ? "--" : v.toString(); }
}
