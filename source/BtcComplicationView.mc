import Toybox.Application.Storage;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class BtcComplicationView extends WatchUi.View {
    function initialize() {
        View.initialize();
    }

    function onLayout(dc) {
    }

    function onShow() {
        BtcBackgroundService.register();
        refresh();
    }

    function refresh() {
        Storage.setValue("status", "Updating...");
        WatchUi.requestUpdate();
        BtcPriceClient.fetch(method(:onPrice));
    }

    function onUpdate(dc) {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        var eur = Storage.getValue("btcEurValue");
        var usd = Storage.getValue("btcUsdValue");
        var change = Storage.getValue("btcChangeValue");
        var status = Storage.getValue("status");
        var updated = Storage.getValue("btcUpdatedLabel");
        var source = Storage.getValue("btcSource");

        if (eur == null) { eur = "-- kEUR"; }
        if (usd == null) { usd = "-- kUSD"; }
        if (change == null) { change = "24h --"; }
        else { change = "24h " + BtcComplicationPublisher.sanitizeChangeValue(change); }
        if (status == null) { status = "Updating..."; }
        if (updated == null) { updated = "--:--"; }
        if (source == null) { source = ""; }

        if (BtcPriceClient.isStale()) {
            status = "STALE " + updated + " " + source;
        }

        var cx = dc.getWidth() / 2;
        dc.drawText(cx, 18, Graphics.FONT_MEDIUM, "BTC", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, 58, Graphics.FONT_LARGE, eur, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, 100, Graphics.FONT_LARGE, usd, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, 142, Graphics.FONT_MEDIUM, change, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(cx, 178, Graphics.FONT_SMALL, status, Graphics.TEXT_JUSTIFY_CENTER);
    }

    function onHide() {
    }

    function onPrice(ok) {
        WatchUi.requestUpdate();
    }
}

class BtcComplicationDelegate extends WatchUi.BehaviorDelegate {
    var _view;

    function initialize(view) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        _view.refresh();
        return true;
    }

    function onBack() as Boolean {
        BtcComplicationPublisher.publishCachedOrPlaceholder();
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
