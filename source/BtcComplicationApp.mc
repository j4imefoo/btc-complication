import Toybox.Application;
import Toybox.Background;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

(:background)
var btcInBackground = false;

(:background)
class BtcComplicationApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function onStart(state) {
        BtcBackgroundService.register();
    }

    function onStop(state) {
        // Complications are most reliably published from AppBase.onStop().
        // The foreground app and watch face do not run at the same time, and
        // the background process exits through this AppBase lifecycle too.
        BtcComplicationPublisher.publishCachedOrPlaceholder();
    }

    function getInitialView() {
        var view = new BtcComplicationView();
        return [ view, new BtcComplicationDelegate(view) ];
    }

    function getServiceDelegate() {
        $.btcInBackground = true;
        return [ new BtcServiceDelegate() ];
    }

    function onBackgroundData(data) {
        BtcComplicationPublisher.publishCachedOrPlaceholder();
        WatchUi.requestUpdate();
    }
}
